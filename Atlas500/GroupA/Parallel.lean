import GroupA.RAM

namespace AtlasA.PRAM
inductive Instr where
  | lit (d v : Nat) | copy (d v : Nat) | invert (d v : Nat) | binary (op : RAM.Bin) (d a b : Nat)
  | read (dst addr : Nat) | write (addr src : Nat) | jump (target : Nat) | lt (a b target : Nat)
  | coin (dst : Nat) | spawn (idReg target : Nat) | stop
abbrev Proc (w : Nat) := Nat × (Nat → BitVec w)
structure Shared (w : Nat) where
  procs : Fin (2^w) → Option (Proc w)
  mem : Fin (2^w) → BitVec w
  written : Fin (2^w) → Bool
  work : Nat
structure Effect (w : Nat) where
  localState : Option (Proc w)
  put : Option (Fin (2^w) × BitVec w)
  wake : Option (Fin (2^w) × Nat)
def action {w} (p : List Instr) (m : Fin (2^w) → BitVec w) (s : Option (Proc w)) (coin : BitVec w) : Effect w :=
  match s with
  | none => ⟨none,none,none⟩
  | some (pc,r) =>
    let localStep:=fun next regs => (⟨some (next,regs),none,none⟩ : Effect w)
    let set:=fun d v => localStep (pc+1) (Function.update r d v)
    match p[pc]? with
    | none => localStep pc r | some .stop => ⟨none,none,none⟩
    | some (.lit d v) => set d (BitVec.ofNat w v) | some (.copy d v) => set d (r v)
    | some (.invert d v) => set d (~~~(r v))
    | some (.binary op d a b) => match op with
      | .quot | .rem => if r b=0 then localStep pc r else set d (op.eval (r a) (r b))
      | _ => set d (op.eval (r a) (r b))
    | some (.read d a) => set d (m (r a).toFin)
    | some (.write a v) => ⟨some (pc+1,r),some ((r a).toFin,r v),none⟩
    | some (.jump l) => localStep l r | some (.lt a b l) => localStep (if (r a).ult (r b) then l else pc+1) r
    | some (.coin d) => set d coin
    | some (.spawn i l) => ⟨some (pc+1,r),none,some ((r i).toFin,l)⟩
def beginProc {w} (i : Fin (2^w)) (label : Nat) : Proc w := (label,fun j => if j=0 then BitVec.ofNat w i.val else 0)
/-- Only processor 0 is active. Every subsequent activation must be the effect
of an actual spawn instruction; round charges the issuing processor. -/
def start (w : Nat) (input : List Nat) : Shared w := ⟨fun i=>if i.val=0 then some (beginProc i 0) else none,
  fun i=>BitVec.ofNat w (input.getD i.val 0),fun _=>false,1⟩
def round {w} (p : List Instr) (s : Shared w) (coin : Fin (2^w) → Fin (2^w)) : Shared w :=
  let ids:=List.finRange (2^w)
  let act:=fun i => action p s.mem (s.procs i) (BitVec.ofNat w (coin i).val)
  let writer:=fun i => ids.findSome? fun j => (act j).put.bind fun (k,v) => if k=i then some v else none
  let wake:=fun i => ids.findSome? fun j => (act j).wake.bind fun (k,l) => if k=i then some (beginProc i l) else none
  ⟨fun i => if (s.procs i).isSome then (act i).localState else wake i,
   fun i => (writer i).getD (s.mem i),fun i => (writer i).isSome || s.written i,
   s.work+ids.countP (fun i => (s.procs i).isSome)⟩
def run {w} (p : List Instr) (s : Shared w) (coins : Nat → Fin (2^w) → Fin (2^w)) : Nat → Shared w
  | 0 => s | t+1 => round p (run p s coins t) (coins t)
abbrev Arc (n : Nat) := Fin n × Fin n × Nat
def netFlow {n} (es : List (Arc n)) (f : Fin es.length → Nat) (v : Fin n) : Int :=
  (∑ i : Fin es.length, if es[i].1=v then (f i:Int) else 0) -
  (∑ i : Fin es.length, if es[i].2.1=v then (f i:Int) else 0)
def flow {n} (es : List (Arc n)) (s t : Fin n) (f : Fin es.length → Nat) :=
  (∀ i, f i≤es[i].2.2) ∧ ∀ v, v≠s → v≠t → netFlow es f v=0
def TCS7349 := ∀ a ≥ 1, ∃ (P : List Instr) (B C : Nat) (h : Nat → Nat), a+3≤B ∧ 1≤C ∧
  (∀ m ≥ 2, 1≤h m) ∧ (∀ δ : ℝ, 0<δ → ∃ N : Nat, ∀ m ≥ N, (h m:ℝ)≤(m:ℝ)^δ) ∧
  ∀ (n : Nat) (es : List (Arc n)) (s t : Fin n), 2≤n → s≠t →
    (es.map fun e=>(e.1,e.2.1)).Nodup → (∀ e ∈ es, e.1≠e.2.1 ∧ e.2.2≤n^a) →
    let w:=B*RAM.clog (n+2); let N:=n+es.length; let depth:=C*h N
    let x:=[n,es.length,s.val+1,t.val+1] ++ es.flatMap fun (u,v,k)=>[u.val+1,v.val+1,k]
    let finish:=fun (coins : Fin depth → Fin (2^w) → Fin (2^w)) => run P (start w x)
      (fun j => if hj:j<depth then coins ⟨j,hj⟩ else fun _=>0) depth
    let ok:=fun r : Shared w => ∃ f, flow es s t f ∧ (∀ g, flow es s t g → netFlow es g s≤netFlow es f s) ∧
      ∀ i : Fin es.length, ∃ j : Fin (2^w), j.val=x.length+i.val ∧ r.written j=true ∧ (r.mem j).toNat=f i
    (∀ coins, let r:=finish coins; (∀ j, r.procs j=none) ∧ r.work≤C*N*h N) ∧
    3*Nat.card {c // ok (finish c)}≥2*Nat.card (Fin depth → Fin (2^w) → Fin (2^w))
end AtlasA.PRAM
