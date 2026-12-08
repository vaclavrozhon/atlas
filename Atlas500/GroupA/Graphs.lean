import GroupA.Logic
import Mathlib.Tactic.Linarith

namespace AtlasA
attribute [local instance] Classical.propDecidable
def arcList {n} (g : Graph n) := (List.finRange n).flatMap fun i =>
  (List.finRange n).filterMap fun j => if g i j then some (i,j) else none
def undirectedList {n} (g : Graph n) := (arcList g).filter fun (i,j) => i<j
def plane {n} (g : Graph n) := ∃ p : Fin n → ℝ × ℝ, Function.Injective p ∧
  let onSeg := fun (u v : Fin n) (x : ℝ × ℝ) => ∃ t : ℝ, 0<t ∧ t<1 ∧
    x.1=(1-t)*(p u).1+t*(p v).1 ∧ x.2=(1-t)*(p u).2+t*(p v).2
  (∀ e ∈ undirectedList g, ∀ v, ¬onSeg e.1 e.2 (p v)) ∧
  ∀ e ∈ undirectedList g, ∀ f ∈ undirectedList g, e≠f → ¬ ∃ x, onSeg e.1 e.2 x ∧ onSeg f.1 f.2 x
def TCS5969 := ∃ L, P L ∧ ∀ (n : Nat) (g : Graph n), simple g → plane g →
  (L (graphCode g) ↔ ∃ col : Fin n → Fin n → Fin 3, (∀ i j, col i j=col j i) ∧
    ∀ i j k, g i j=true → g i k=true → j≠k → col i j≠col i k)
noncomputable def spannerExponent (c : ℝ) := sInf {a : ℝ | 0≤a ∧ ∃ (K : ℝ) (N : Nat), 0<K ∧ ∀ n ≥ max 1 N,
    ∀ g : Graph n, simple g → ∃ h : Graph n, simple h ∧ subgraph h g ∧ (edges h : ℝ) ≤ c*n ∧
    ∀ i j, reachable g i j → reachable h i j ∧
      ((distance h i j - distance g i j + 1 : Nat) : ℝ) ≤ K * (n : ℝ)^a}
def TCS6785 (answer : ℝ → ℝ) := ∀ c : ℝ, 1≤c → |answer c-spannerExponent c|≤1/100

/-- Certified endpoints with width at most 0.02 give a midpoint within 0.01. -/
theorem midpoint_error {L U x : ℝ} (lower : L≤x) (upper : x≤U) (width : U-L≤1/50) :
    |(L+U)/2-x|≤1/100 := by
  rw [abs_le]
  constructor <;> linarith
theorem spanner_of_bounds (L U : ℝ → ℝ)
    (certificate : ∀ c ≥ 1, L c≤spannerExponent c ∧ spannerExponent c≤U c ∧ U c-L c≤1/50) :
    TCS6785 (fun c => (L c+U c)/2) := by
  intro c hc
  obtain ⟨l,u,w⟩ := certificate c hc
  exact midpoint_error l u w

abbrev Capacity (n : Nat) := Fin n → Fin n → ℝ
def capacity {n} (c : Capacity n) := (∀ i j, 0≤c i j ∧ c i j=c j i) ∧ ∀ i, c i i=0
/-- Antisymmetric commodity flow; the sum of its absolute values charges shared undirected capacity. -/
def routable {k n} (c : Capacity n) (T : Fin k → Fin n) (d : Capacity k) :=
  ∃ F : Fin k → Fin k → Fin n → Fin n → ℝ,
    (∀ s t i j, F s t i j = -(F s t j i)) ∧
    (∀ s t, s<t → ∀ i, ∑ j, F s t i j = if i=T s then d s t else if i=T t then -d s t else 0) ∧
    ∀ i j, (∑ s, ∑ t, if s<t then |F s t i j| else 0) ≤ c i j
def TCS7380 := ∀ k ≥ 2, ∀ ε : ℝ, 0<ε → ε<1 → ∃ B : Nat,
  ∀ (n : Nat) (c : Capacity n) (T : Fin k → Fin n), capacity c → Function.Injective T →
  ∃ (m : Nat) (b : Capacity m) (U : Fin k → Fin m), m≤B ∧ capacity b ∧ Function.Injective U ∧
    ∀ d : Capacity k, capacity d →
      (routable c T d → routable b U d) ∧ (routable b U d → routable c T (fun i j => d i j/(1+ε)))

def hist {n} (p : Nat → Fin n) (i : Nat) := (List.range (i+1)).map p
def gameWin {n} (g : Graph n) (maxOwn : Fin n → Bool) (s : Fin n) (goal : (Nat → Fin n) → Prop) :=
  ∃ σ : List (Fin n) → Fin n, (∀ h i, h.getLast?=some i → maxOwn i=true → g i (σ h)=true) ∧
  ∀ p : Nat → Fin n, p 0=s → (∀ t, g (p t) (p (t+1))=true) →
    (∀ t, maxOwn (p t)=true → p (t+1)=σ (hist p t)) → goal p
def TCS4245 := P fun x => ∃ (n : Nat) (g : Graph n) (s : Fin n) (own : Fin n → Bool) (p : Fin n → Nat),
  x=unaryNat n ++ matrix g ++ List.ofFn own ++ (List.ofFn fun i => ucode (p i)).flatten ++ ucode (s.val+1) ∧
  (∀ i, ∃ j, g i j=true) ∧ gameWin g (fun i => !(own i)) s fun play =>
    let infinitely := fun d => ∀ t : Nat, ∃ j ≥ t, p (play j)=d
    ∃ d, infinitely d ∧ d%2=0 ∧ ∀ e, infinitely e → d≤e
def TCS6568 := P fun x => ∃ (n : Nat) (g : Graph n) (s : Fin n) (own : Fin n → Bool) (w : Fin n → Fin n → Int),
  x=codeNat n ++ codeNat (arcList g).length ++ codeNat (s.val+1) ++ List.ofFn own ++
    ((arcList g).flatMap fun (i,j) => codeNat (i.val+1) ++ codeNat (j.val+1) ++ codeNat (Int.toNat
      (if w i j≥0 then 2*w i j else -2*w i j-1))) ∧
  (∀ i, ∃ j, g i j=true) ∧ gameWin g own s fun play =>
    0 ≤ sSup {b : ℝ | ∃ N : Nat, b=sInf {a : ℝ | ∃ t ≥ N+1,
      a=(∑ i ∈ Finset.range t, (w (play i) (play (i+1)) : ℝ))/t}}

abbrev Prob := Set.Icc (0 : ℝ) 1
structure SGame (n : Nat) where
  kind : Fin n → Fin 5
  next : Fin n → Bool → Fin n
  zero : Fin n
  one : Fin n
  valid : (∀ i, kind i=3 ↔ i=zero) ∧ (∀ i, kind i=4 ↔ i=one)
abbrev Policy (n : Nat) := List (Fin n × Bool) → Fin n → Prob
noncomputable def SGame.hit {n} (g : SGame n) (maxP minP : Policy n) : Nat → List (Fin n × Bool) → Fin n → ℝ
  | 0,_,i => if i=g.one then 1 else 0
  | t+1,h,i => if i=g.one then 1 else if i=g.zero then 0 else
    let p : ℝ := if g.kind i=0 then maxP h i else if g.kind i=1 then minP h i else 1/2
    (1-p)*g.hit maxP minP t ((i,false)::h) (g.next i false) + p*g.hit maxP minP t ((i,true)::h) (g.next i true)
def TCS6567 := P fun x => ∃ (n : Nat) (g : SGame n) (s : Fin n) (r : RawQ), 0<r.2 ∧ 0≤r.1 ∧ r.1≤r.2 ∧
  x=codeNat n ++ codeNat s.val ++ rawQCode r ++ (List.ofFn fun i =>
    codeNat (g.kind i).val ++ codeNat (g.next i false).val ++ codeNat (g.next i true).val).flatten ∧
  rawQVal r < sSup {a : ℝ | ∃ σ, a=sInf {b : ℝ | ∃ τ, b=sSup (Set.range fun T => g.hit σ τ T [] s)}}

structure Discounted (a n : Nat) where
  start : Fin n
  moves : List (Fin n × Fin a × Fin n × ℚ)
  total : ∀ i j, ∃ t z, (i,j,t,z) ∈ moves
def Discounted.code {a n} (M : Discounted a n) := codeNat a ++ codeNat n ++ codeNat M.start.val ++
  tuple (M.moves.map fun (i,j,t,z) => codeNat i.val ++ codeNat j.val ++ codeNat t.val ++ ratCode z)
noncomputable def Discounted.value {a n} (M : Discounted a n) (discount : ℚ) (w : Nat → Fin a) :=
  sSup {v : ℝ | ∃ (p : Nat → Fin n) (z : Nat → ℚ), p 0=M.start ∧
    (∀ i, (p i,w i,p (i+1),z i) ∈ M.moves) ∧ v=∑' i : Nat, (discount : ℝ)^i*(z i : ℝ)}
def TCS5904 := Recursive fun x => ∃ (a n m : Nat) (A : Discounted a n) (B : Discounted a m) (l : ℚ),
  0<a ∧ 0<l ∧ l<1 ∧ x=ratCode l ++ pair A.code B.code ∧ ∀ w, A.value l w=B.value l w

def pathFeasible {n k} (g : Graph n) (S T : Fin k → Fin n) (paths : Fin k → List (Fin n)) :=
  (∀ i, (paths i).head?=some (S i) ∧ (paths i).getLast?=some (T i) ∧ (paths i).Nodup ∧
    (paths i).IsChain (fun a b => g a b=true)) ∧ ∀ i j, i≠j → (paths i).Disjoint (paths j)
def pathCost {n k} (paths : Fin k → List (Fin n)) := (List.ofFn fun i => (paths i).length-1).sum
def correctPaths {n k} (g : Graph n) (S T : Fin k → Fin n) (y : Bits) :=
  (y=[false] ∧ ¬ ∃ ps, pathFeasible g S T ps) ∨ ∃ ps, pathFeasible g S T ps ∧
    y=true::tuple (List.ofFn fun i => wordCode (ps i)) ∧ ∀ ps', pathFeasible g S T ps' → pathCost ps≤pathCost ps'
noncomputable def success (M : TM) (x : Bits) (budget : Nat) (ok : Bits → Prop) :=
  (allBits budget).countP (fun coins => decide (∃ r, M.exec x (fun i => coins.getD i false) budget (initial M)=some r ∧ ok r.output))
noncomputable def successB (M : TM) (x : Bits) (budget : Nat) (ok : Bits → Prop) :=
  (∀ ω, ∃ r, M.exec x ω budget (initial M)=some r) ∧ 3*success M x budget ok ≥ 2*2^budget
def TCS3263 := ∀ k ≥ 3, ∃ (M : TM) (c d : Nat), ∀ (n : Nat) (g : Graph n) (S T : Fin k → Fin n),
  simple g → connected g → (List.ofFn S ++ List.ofFn T).Nodup →
  successB M (graphCode g ++ (List.ofFn fun i => codeNat (S i).val ++ codeNat (T i).val).flatten) (poly c d n) (correctPaths g S T)

end AtlasA
