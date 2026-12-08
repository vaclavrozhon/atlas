import GroupA.MPC

/-! Word-addressed MPC. A local invocation has exactly cap writable words,
including its retained state, input/inbox and outgoing queue. The shared tape
is one persistent read-only bit string. Its index can occupy multiple resident
words. Each private draw uses an independent fresh fair bit. -/
namespace AtlasA.MPCWords
open Classical
noncomputable section
inductive Instr where
  | literal (dst k : Nat) | param (dst field : Nat) | copy (dst src : Nat)
  | load (dst address : Nat) | store (address src : Nat)
  | arithmetic (op : RAM.Bin) (dst a b : Nat) | invert (dst a : Nat)
  | jump (target : Nat) | lt (a b target : Nat)
  | paramChunk (dst field chunk : Nat) | header (dst addr : Nat)
  | wideLoad (dst base count : Nat) | wideStore (base count src : Nat)
  | privateBit (dst : Nat) | publicBit (dst base length : Nat)
  | send (recipient base length : Nat)
  | yieldRound (savedCount : Nat) (verdict : Option Bool)
abbrev Message (w : Nat) := Nat × List (BitVec w)
def frame {w} (a : Nat) (bs : List (BitVec w)) := BitVec.ofNat w a :: bs
structure CPU (w : Nat) where
  pc : Nat
  mem : Nat → BitVec w
  isHeader : Nat → Bool
  queue : List (Message w)
  used : Nat
structure Reply (w : Nat) where
  saved : List (BitVec w)
  queue : List (Message w)
  verdict : Option Bool
inductive Step (w : Nat) where | next (s : CPU w) | finish (r : Reply w)
def advance {w} (P : List Instr) (params : List Nat) (p cap : Nat) (pub : Nat → Bool) (bit : Bool) (s : CPU w) : Option (Step w) := do
  let pc:=s.pc+1; let available:=cap-s.used
  let atCell := fun j => if j<available then some (s.mem j) else none
  let addr := fun j => (atCell j).map BitVec.toNat
  let put := fun j v => if j<available then some (Step.next {s with pc,mem:=Function.update s.mem j v,isHeader:=Function.update s.isHeader j false}) else none
  let slice := fun a l => if a+l≤available then some ((List.range l).map fun j=>s.mem (a+j)) else none
  let wide := fun i j => do
    let data ← slice (← addr i) (← addr j)
    pure (data.foldl (fun z b=>z*2^w+b.toNat) 0)
  match ← P[s.pc]? with
  | .literal d k => put d (BitVec.ofNat w k)
  | .param d i => put d (BitVec.ofNat w (params.getD i 0))
  | .paramChunk d f j => put d (BitVec.ofNat w ((params.getD f 0) / 2^(w*(←addr j))))
  | .header d j => let i ← addr j; guard (i<available); put d (BitVec.ofNat w (s.isHeader i).toNat)
  | .wideLoad d i j => put d (←atCell (←wide i j))
  | .wideStore i j k => put (←wide i j) (←atCell k)
  | .copy d i => put d (← atCell i)
  | .load d i => put d (← atCell (← addr i))
  | .store i j => put (← addr i) (← atCell j)
  | .invert d i => put d (~~~(← atCell i))
  | .arithmetic op d i j =>
    let x ← atCell i; let y ← atCell j
    match op with | .quot | .rem => if y=0 then none else put d (op.eval x y) | _ => put d (op.eval x y)
  | .jump j => some (.next {s with pc:=j})
  | .lt i j l => some (.next {s with pc:=if (← atCell i).ult (← atCell j) then l else pc})
  | .privateBit d => put d (BitVec.ofNat w bit.toNat)
  | .publicBit d i j =>
    let position ← wide i j
    put d (BitVec.ofNat w (pub position).toNat)
  | .send i j k =>
    let dst ← addr i; let a ← addr j; let len ← addr k
    let data ← slice a len
    let cost:=1+len
    if 1≤dst ∧ dst≤p ∧ cost≤available then some (.next {s with pc,queue:=s.queue++[(dst-1,data)],used:=s.used+cost}) else none
  | .yieldRound k verdict =>
    let len ← addr k
    some (.finish ⟨←slice 0 len,s.queue,verdict⟩)
def cpuRun {w} (P : List Instr) (params : List Nat) (p cap : Nat) (pub priv : Nat → Bool) :
    Nat → Nat → CPU w → Option (Reply w)
  | 0,_,_ => none
  | fuel+1,j,s => do match ←advance P params p cap pub (priv j) s with
                       | .next z => cpuRun P params p cap pub priv fuel (j+1) z
                       | .finish r => some r
structure Local (w : Nat) where
  cells : List (BitVec w)
  headers : List Bool
  savedLength : Nat
  verdict : Option Bool
def invoke {w} (P : List Instr) (pars : List Nat) (p cap : Nat) (pub priv : Nat → Bool) (s : Local w) : Option (Reply w) := by
  classical
  let go:=fun fuel => cpuRun P (pars++[s.savedLength,s.cells.length]) p cap pub priv fuel 0 ⟨0,fun j=>s.cells.getD j 0,fun j=>s.headers.getD j false,[],0⟩
  exact if s.cells.length>cap then none else if h : ∃ fuel, (go fuel).isSome then go (Nat.find h) else none
def next {w p} (P : List Instr) (n h B cap t : Nat) (ω : Coins (p+1)) (s : Fin p → Local w) :
    Option (Fin p → Local w) := by
  classical
  let result:=fun i : Fin p => invoke P [n,p,h,B,i.val+1] p cap (ω 0 (Fin.last p)) (ω t i.castSucc) (s i)
  if all : ∀ i, (result i).isSome then
    let rep:=fun i => (result i).get (all i)
    let incoming:=fun i : Fin p => (List.finRange p).flatMap fun j=> (rep j).queue.flatMap fun (k,data) =>
      if k=i.val then frame (j.val+1) data else []
    let headers:=fun i : Fin p => (List.finRange p).flatMap fun j=>(rep j).queue.flatMap fun (k,data) =>
      if k=i.val then true::List.replicate data.length false else []
    let load:= fun i : Fin p => (rep i).saved++incoming i
    exact if ∀ i : Fin p, (load i).length≤cap then some (fun i=>
      ⟨load i,List.replicate (rep i).saved.length false ++ headers i,(rep i).saved.length,(s i).verdict.or (rep i).verdict⟩) else none
  else exact none
def run {w p} (P : List Instr) (n h B cap : Nat) (ω : Coins (p+1)) (x : Fin p → List (BitVec w)) :
    Nat → Option (Fin p → Local w)
  | 0 => some fun i=>⟨x i,[],(x i).length,none⟩
  | t+1 => (run P n h B cap ω x t).bind (next P n h B cap t ω)
def answer {w p} (P : List Instr) (n h B cap : Nat) (hp : 0<p) (x : Fin p → List (BitVec w)) (ω : Coins (p+1)) (t : Nat) :=
  (run P n h B cap ω x t).bind fun s=>(s ⟨0,hp⟩).verdict

/-- Word width can vary with the requested confidence, but its choice must
come from one finite computable rule, not an arbitrary advice sequence. -/
def uniformWidth (B : Nat → Nat) := ∃ F, Computed F ∧ ∀ h ≥ 1, F (bin h)=bin (B h)
def TCS6505 := ∀ (δ : ℚ) (P : List Instr) (K B : Nat → Nat) (T : Nat → Nat → Nat), 0<δ → δ<1 → uniformWidth B →
  (∀ h ≥ 1, 4≤K h ∧ 2≤B h ∧ ∀ n ≥ 6, Even n →
    let p:=MPC.processors δ n; let cap:=MPC.capacity δ n (K h); let w:=B h*RAM.clog (n+2)
    have hp : 0<p := Nat.lt_of_lt_of_le (by decide : 0<1) (Nat.le_max_left ..)
    ∀ (g : Graph n) (init : Fin p → List (Fin n × Fin n)), MPC.cycleType g → MPC.placement g cap init →
    let x:=fun i : Fin p => (init i).flatMap fun (u,v)=>[BitVec.ofNat w (u.val+1),BitVec.ofNat w (v.val+1)]
    let out:=answer P n h (B h) cap hp x
    (∀ ω, ∃ j≤T h n, (out ω j).isSome) ∧
    probable (T h n) (fun ω=>∃ j≤T h n, out ω j=some (decide (connected g))) (1-1/(n:ℚ)^h)) →
  ∀ h ≥ 1, ∃ (c : ℝ) (N : Nat), 0<c ∧ ∀ n ≥ max N 6, Even n → c*Real.logb 2 n≤T h n
end
end AtlasA.MPCWords
