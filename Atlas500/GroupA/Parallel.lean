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
def start (w : Nat) (input : List Nat) : Shared w := ⟨fun i=>if i.val=0 then some (beginProc i 0) else none,
  fun i=>BitVec.ofNat w (input.getD i.val 0),fun _=>false,0⟩
/-- A conventional input-sized initial processor pool is optional. Its bootstrap
starts from processor zero. At a binary-tree level each ready processor can
issue two individual child activations; all workers start the flow program at
a barrier. The fixed budget includes arithmetic, bounds checks and waiting.
The IDs produced at a level are exactly those characterized by `layer_step`. -/
inductive Boot where | serial | inputSized
def ready (count level i : Nat) := i<count ∧ i+1<2^(level+1)
theorem layer_step {count level i : Nat} (hi : i<count) :
    ready count (level+1) i ↔ i=0 ∨ ready count level ((i-1)/2) := by
  unfold ready
  rw [show 2^(level+1+1)=2^(level+1)*2 by exact pow_succ 2 (level+1)]
  have hp : 0<2^(level+1) := Nat.two_pow_pos _
  omega
theorem all_ready {count i : Nat} (hi : i<count) : ready count count.log2 i := by
  refine ⟨hi,?_⟩
  have hc : count≠0 := by omega
  have top : count < 2^(count.log2+1) := by
    by_contra! q
    have := (Nat.le_log2 hc).2 q
    omega
  omega
def Boot.count (boot : Boot) (n m : Nat) := match boot with | .serial => 1 | .inputSized => n+m
def Boot.depth (boot : Boot) (n m : Nat) := match boot with
  | .serial => 0 | .inputSized => 20*((n+m).log2+1)+4
def launch (boot : Boot) (w n m : Nat) (input : List Nat) : Shared w :=
  let q:=boot.count n m
  {start w input with
    procs:=fun i=>if i.val<q then some (beginProc i 0) else none
    work:=q*(1+boot.depth n m)}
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
def TCS7349 := ∀ a ≥ 1, ∃ (P : List Instr) (boot : Boot) (B C : Nat) (h : Nat → Nat), a+3≤B ∧ 1≤C ∧
  (∀ m ≥ 2, 1≤h m) ∧ (∀ δ : ℝ, 0<δ → ∃ N : Nat, ∀ m ≥ N, (h m:ℝ)≤(m:ℝ)^δ) ∧
  ∀ (n : Nat) (es : List (Arc n)) (s t : Fin n), 2≤n → s≠t →
    (es.map fun e=>(e.1,e.2.1)).Nodup → (∀ e ∈ es, e.1≠e.2.1 ∧ e.2.2≤n^a) →
    let w:=B*RAM.clog (n+2); let N:=n+es.length; let depth:=C*h N
    let x:=[n,es.length,s.val,t.val] ++ es.flatMap fun (u,v,k)=>[u.val,v.val,k]
    let setup:=boot.depth n es.length
    let finish:=fun (coins : Fin depth → Fin (2^w) → Fin (2^w)) => run P (launch boot w n es.length x)
      (fun j => if hj:j<depth then coins ⟨j,hj⟩ else fun _=>0) (depth-setup)
    let ok:=fun r : Shared w => ∃ f, flow es s t f ∧ (∀ g, flow es s t g → netFlow es g s≤netFlow es f s) ∧
      ∀ i : Fin es.length, ∃ j : Fin (2^w), j.val=x.length+i.val ∧ r.written j=true ∧ (r.mem j).toNat=f i
    setup≤depth ∧ boot.count n es.length≤2^w ∧ (∀ coins, let r:=finish coins; (∀ j, r.procs j=none) ∧ r.work≤C*N*h N) ∧
    3*Nat.card {c // ok (finish c)}≥2*Nat.card (Fin depth → Fin (2^w) → Fin (2^w))
end AtlasA.PRAM
