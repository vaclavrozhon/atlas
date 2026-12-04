import GroupA.Parallel
import GroupA.Network

namespace AtlasA.MPC
attribute [local instance] Classical.propDecidable
structure Reply where
  saved : Bits
  sends : List (Nat × Nat)
  decision : Option Bool
def Reply.code (r : Reply) := tuple [r.saved,tuple (r.sends.map (fun (dst,w) => pair (bin dst) (bin w))),
  r.decision.toList]
structure Alg where
  M : TM
  evaluate : Bits → (Nat→Bool) → Reply
  correct : ∀ x ω, ∃ t r, M.exec x ω t (initial M)=some r ∧ r.output=(evaluate x ω).code
structure Local where
  saved : Bits
  inbox : List (Nat × Nat)
  decided : Option Bool
def zeroState (mem : Bits) : Local := ⟨mem,[],none⟩
def args (n p h B i : Nat) (s : Local) := tuple [natListCode [n,p,h,B,i],s.saved,
  tuple (s.inbox.map fun (j,x) => pair (bin j) (bin x))]
def tape {p} (ω : Coins (p+1)) (t : Nat) (i : Fin p) (j : Nat) :=
  if j%2=0 then ω 0 (Fin.last p) (j/2) else ω t i.castSucc (j/2)
def replies {p} (A : Alg) (n h B t : Nat) (s : Fin p → Local) (ω : Coins (p+1)) (i : Fin p) :=
  A.evaluate (args n p h B i.val (s i)) (tape ω t i)
def deliver {p} (rs : Fin p → Reply) (i : Fin p) := (List.finRange p).flatMap fun j =>
  (rs j).sends.filterMap fun (k,w) => if k=i.val then some (j.val,w) else none
def localStates {p} (A : Alg) (n h B : Nat) (mem : Fin p → Bits) (ω : Coins (p+1)) : Nat → Fin p → Local
  | 0,i => zeroState (mem i)
  | t+1,i => let prev:=localStates A n h B mem ω t; let rs:=replies A n h B t prev ω
             ⟨(rs i).saved,deliver rs i,(prev i).decided.or (rs i).decision⟩
def withinRound {p} (A : Alg) (n h B cap : Nat) (mem : Fin p → Bits) (ω : Coins (p+1)) (t : Nat) :=
  let s:=localStates A n h B mem ω t; let rs:=replies A n h B t s ω; let w:=B*RAM.clog (n+2)
  ∀ i, let output:=rs i; let x:=args n p h B i.val (s i)
    (∀ e ∈ output.sends, e.1<p ∧ e.2<2^w) ∧ 2*output.sends.length≤cap ∧ 2*(deliver rs i).length≤cap ∧
    ∃ fuel r, A.M.exec x (tape ω t i) fuel (initial A.M)=some r ∧
      r.work*(A.M.symbols.log2+1)+r.output.length+x.length≤cap*w
def cycleType {n} (g : Graph n) := simple g ∧ (∀ i, ((List.finRange n).filter (fun j => g i j)).length=2) ∧
  (connected g ∨ ∀ i, Nat.card {j // reachable g i j}=n/2)
def placement {n p} (g : Graph n) (cap : Nat) (x : Fin p → List (Fin n × Fin n)) :=
  (∀ i, 2*(x i).length≤cap) ∧ ((List.ofFn x).flatten.map fun (i,j) => (min i j,max i j)).Perm (undirectedList g)
def placementBits {n p} (x : Fin p → List (Fin n × Fin n)) (i : Fin p) :=
  (x i).flatMap fun (u,v) => codeNat (u.val+1)++codeNat (v.val+1)
noncomputable def processors (δ : ℚ) (n : Nat) := max 1 ⌈(n:ℝ)^(1-(δ:ℝ))⌉₊
noncomputable def capacity (δ : ℚ) (n K : Nat) := K*⌈(n:ℝ)^(δ:ℝ)⌉₊
def done {p} (hp : 0<p) (A : Alg) (n h B : Nat) (x : Fin p → Bits) (ω : Coins (p+1)) (t : Nat) :=
  let s:=localStates A n h B x ω t
  (s ⟨0,hp⟩).decided.or (replies A n h B t s ω ⟨0,hp⟩).decision
def TCS6505 := ∀ (δ : ℚ) (A : Alg) (K B : Nat → Nat) (T : Nat → Nat → Nat), 0<δ → δ<1 →
  (∀ h ≥ 1, 4≤K h ∧ 2≤B h ∧ ∀ n ≥ 6, Even n →
    let p:=processors δ n; let cap:=capacity δ n (K h); have hp : 0<p := Nat.lt_of_lt_of_le (by decide : 0<1) (Nat.le_max_left ..)
    ∀ (g : Graph n) (init : Fin p → List (Fin n × Fin n)), cycleType g → placement g cap init →
    let x:=placementBits init
    (∀ ω, ∃ t≤T h n, (done hp A n h (B h) x ω t).isSome ∧ ∀ j≤t, withinRound A n h (B h) cap x ω j) ∧
    probable (T h n) (fun ω => done hp A n h (B h) x ω (T h n)=some (decide (connected g))) (1-1/(n:ℚ)^h)) →
  ∀ h ≥ 1, ∃ (c : ℝ) (N : Nat), 0<c ∧ ∀ n ≥ max N 6, Even n → c*Real.logb 2 n≤T h n
end AtlasA.MPC
