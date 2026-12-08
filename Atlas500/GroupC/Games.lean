import Mathlib.MeasureTheory.Constructions.BorelSpace.Real
import Mathlib.MeasureTheory.MeasurableSpace.Constructions
import GroupC.Online
import GroupC.Chains
namespace Atlas500.GroupC
noncomputable section
inductive Blackboard (k n : ℕ) where
  | stop (answer : Bool)
  | send (i : Fin k) (f : ({j : Fin k // j ≠ i} → Cube n) → Bool)
      (no yes : Blackboard k n)
def Blackboard.run {k n} (x : Fin k → Cube n) : Blackboard k n → Bool
  | .stop b => b
  | .send _ f a b => if f (fun j => x j.val) then b.run x else a.run x
def Blackboard.depth {k n} : Blackboard k n → ℕ
  | .stop _ => 0
  | .send _ _ a b => 1+max a.depth b.depth
def nof (k n : ℕ) := sInf {d : ℕ | ∃ (m : ℕ) (P : Fin m → Blackboard k n) (μ : Fin m → ℝ),
  law μ ∧ (∀ i, (P i).depth ≤ d) ∧ ∀ x : Fin k → Cube n,
    (2/3:ℝ) ≤ ∑ i, if ((P i).run x = true ↔ ∀ j, ∃ l, x l j=false) then μ i else 0}
def TCS6710 (answer : ℕ → ℝ) : Prop := ∀ k, 2 ≤ k →
  |answer k - sInf {e : ℝ | 0 ≤ e ∧ ∃ (K : ℝ) (N : ℕ), 0 < K ∧
    ∀ n ≥ max N 1, nof k n ≤ K*(n:ℝ)^e}| ≤ 1/100

def matroid {n} (I : Subsets n → Prop) := I ∅ ∧ (∀ A B, A ⊆ B → I B → I A) ∧
  ∀ A B, I A → I B → A.card < B.card → ∃ i ∈ B, i ∉ A ∧ I (insert i A)
def secretary {n} (I : Subsets n → Prop)
    (p : List (Fin n × ℝ × Bool) → Fin n → ℝ → ℝ) (w : Fin n → ℝ) :
    List (Fin n × ℝ × Bool) → Subsets n → List (Fin n) → ℝ
  | _,_,[] => 0
  | h,S,e::xs => by
    classical
    let x := w e; let v := if I (insert e S) then p h e x else 0
    exact v*(x + secretary I p w ((e,x,true)::h) (insert e S) xs) +
      (1-v)*secretary I p w ((e,x,false)::h) S xs
def TCS7316 : Prop := ∃ C : ℝ, 1 ≤ C ∧ ∀ n (I : Subsets n → Prop), matroid I →
  ∃ p : List (Fin n × ℝ × Bool) → Fin n → ℝ → ℝ, (∀ h i x, 0 ≤ p h i x ∧ p h i x ≤ 1) ∧
    (∀ k (ids : Fin k → Fin n) (choices : Fin k → Bool) i,
      Measurable (fun z : (Fin k → ℝ) × ℝ =>
        p (List.ofFn (fun j => (ids j,z.1 j,choices j))) i z.2)) ∧
    ∀ w : Fin n → ℝ, (∀ i, 0 ≤ w i) → ∀ S, I S →
      (∑ i ∈ S, w i) ≤ C*permAvg (fun π => secretary I p w [] ∅ (List.ofFn π))

def body {d} (S : Set (Fin d → ℝ)) := S.Nonempty ∧ IsCompact S ∧
  ∀ x ∈ S, ∀ y ∈ S, ∀ a : ℝ, 0 ≤ a → a ≤ 1 → (fun i => a*x i + (1-a)*y i) ∈ S
def motion {d} (x y : Fin d → ℝ) := Real.sqrt (∑ i, (x i-y i)^2)
def route {d} (x : Fin d → ℝ) : List (Fin d → ℝ) → ℝ
  | [] => 0
  | y::ys => motion x y + route y ys
def TCS6576 : Prop := ∃ C : ℝ, 0 < C ∧ ∀ d : ℕ, 1 ≤ d →
  ∃ A : List (Set (Fin d → ℝ)) → (Fin d → ℝ), ∀ T (K : Fin T → Set (Fin d → ℝ)),
    (∀ i, body (K i)) → let x (i : Fin T) := A ((List.ofFn K).take (i.val+1))
    (∀ i, x i ∈ K i) ∧ ∀ y : Fin T → (Fin d → ℝ), (∀ i, y i ∈ K i) →
    route (fun _ => 0) (List.ofFn x) ≤ C*Real.sqrt d*route (fun _ => 0) (List.ofFn y)

def cal {m} (p : Fin m → ℝ) (A : List (Fin m × Bool) → Fin m → ℝ)
    (B : List (Fin m × Bool) → ℝ) : ℕ → List (Fin m × Bool) → ℝ
  | 0,h => ∑ i, |((h.filter (fun e => e.1=i)).map (fun e => (e.2.toNat:ℝ)-p i)).sum|
  | t+1,h => ∑ i, A h i *(B h * cal p A B t ((i,true)::h) + (1-B h)*cal p A B t ((i,false)::h))
def calCost (T : ℕ) := sInf {r : ℝ | ∃ (m : ℕ) (p : Fin m ↪ ℝ) (A : List (Fin m × Bool) → Fin m → ℝ),
  0 < m ∧ (∀ i, 0 ≤ p i ∧ p i ≤ 1) ∧ (∀ h, law (A h)) ∧
  r=sSup {s : ℝ | ∃ B, (∀ h, 0 ≤ B h ∧ B h ≤ 1) ∧ s=cal p A B T []}}
def TCS7319 (a : ℝ) : Prop := a = sInf {r : ℝ | ∀ ε : ℝ, 0 < ε → ∃ N : ℕ,
  ∀ T ≥ max 2 N, Real.log (1+calCost T)/Real.log T ≤ r+ε}

/-- Absolute accuracy for a submitted value of the sequential binary calibration exponent. -/
def calibrationExponent (a : ℝ) : Prop :=
  ∃ e : ℝ, TCS7319 e ∧ |a - e| ≤ 1 / 100

theorem calibrationExponent_iff {a e : ℝ} (h : TCS7319 e) :
    calibrationExponent a ↔ |a - e| ≤ 1 / 100 := by
  constructor
  · rintro ⟨v, hv, bound⟩
    have eq : v = e := hv.trans h.symm
    exact eq ▸ bound
  · exact fun bound => ⟨e, h, bound⟩

def insertGap (h : ℕ) : ℕ → List ℕ → ℕ → List ℕ × ℕ
  | 0,L,_ => (L,0)
  | t+1,L,j =>
    if j < h then (L,0) else
      let a := L.getD (j-h) 0; let b := L.getD j 0
      if b < a then let z := insertGap h t ((L.set (j-h) b).set j a) (j-h); (z.1,1+z.2)
      else (L,1)
def shellPass (h : ℕ) (init : List ℕ × ℕ) := (List.range init.1.length).foldl
  (fun (z : List ℕ × ℕ) j => let p := insertGap h (j+1) z.1 j; (p.1,z.2+p.2)) init
def TCS7388 : Prop := ∃ C : ℝ, 0 < C ∧ ∀ n : ℕ, 2 ≤ n → ∃ gaps : List ℕ, gaps.getLast?=some 1 ∧
  (∀ h ∈ gaps, 1 ≤ h ∧ h < n) ∧ permAvg (fun π : Equiv.Perm (Fin n) =>
    ((gaps.foldl (fun z h => shellPass h z) ((List.ofFn fun i => (π i).val),0)).2:ℝ)) ≤ C*n*Real.log n

abbrev Directions (n : ℕ) := Fin n → Fin 4
def disp (a : Fin 4) : ℤ × ℤ := match a.val with
  | 0 => (1,0) | 1 => (0,1) | 2 => (-1,0) | _ => (0,-1)
def walkPos {n} (x : Directions n) (k : ℕ) : ℤ × ℤ :=
  ((List.ofFn fun i => disp (x i)).take k).foldl (·+·) 0
def selfAvoid {n} (x : Directions n) := Function.Injective (fun k : Fin (n+1) => walkPos x k.val)
def sym (h : Fin 5) (p : ℤ × ℤ) : ℤ × ℤ := match h.val with
  | 0 => (p.2,-p.1) | 1 => (-p.1,-p.2) | 2 => (-p.2,p.1) | 3 => (p.1,-p.2) | _ => (-p.1,p.2)
def pivotStep {n} (x y : Directions n) : ℝ := by
  classical
  let prop (k : Fin (n+1)) (h : Fin 5) (z : Directions n) := selfAvoid z ∧
    ∀ i, disp (z i) = if i.val < k.val then disp (x i) else sym h (disp (x i))
  exact (∑ k : Fin (n+1), ∑ h : Fin 5,
    if (∃ z, prop k h z) then (if prop k h y then 1 else 0) else (if x=y then 1 else 0))/(5*(n+1):ℕ)
def TCS6857 : Prop := ∃ C a : ℕ, 1 ≤ a ∧ ∀ n : ℕ, 1 ≤ n → ∃ t ≤ (C+1)*n^a,
  mixed (pivotStep (n:=n)) selfAvoid t (1/4)
end
end Atlas500.GroupC
