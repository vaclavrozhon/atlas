import GroupB.Optimization
import Mathlib.Analysis.Convex.Hull

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def noThree {n} (p : Fin n → Vec 2) : Prop := ∀ i j k, i ≠ j → j ≠ k → i ≠ k →
  (p j 0-p i 0)*(p k 1-p i 1) ≠ (p j 1-p i 1)*(p k 0-p i 0)
def kset {n} (p : Fin n → Vec 2) (s : Finset (Fin n)) : Prop := ∃ z : Vec 2, z ≠ 0 ∧ ∃ t : ℝ,
  (∀ i ∈ s, dot z (p i) < t) ∧ (∀ i, i ∉ s → t < dot z (p i))
def tcs0318 (guess : ℝ) : Prop := |guess - sInf {a : ℝ | 0 ≤ a ∧ ∃ C : ℝ, 0 < C ∧
  ∀ (n k : ℕ), n ≥ 2 → 1 ≤ k → 2*k ≤ n → ∀ p : Fin n → Vec 2,
  Function.Injective p → noThree p → (((Finset.univ.filter (fun s : Finset (Fin n) => s.card = k ∧ kset p s)).card : ℕ) : ℝ) ≤ C*n*((k+1:ℕ):ℝ)^a}| ≤ 1/100

def tcs6526 (guess : ℕ → ℝ) : Prop := ∀ d ≥ 2, |guess d - sInf {a : ℝ | 0 ≤ a ∧ ∃ C e₀ : ℝ,
  0 < C ∧ 0 < e₀ ∧ e₀ ≤ 1/2 ∧ ∀ e : ℝ, 0 < e → e ≤ e₀ → ∀ P : Finset (Vec d), P.Nonempty →
  ∃ N : Finset (Vec d), (N.card:ℝ) ≤ C*e^(-a) ∧ ∀ Q ∈ P.powerset, e*P.card ≤ Q.card →
    ∃ x ∈ N, x ∈ convexHull ℝ (Q : Set (Vec d))}| ≤ 1/100

abbrev L2seq := {x : ℕ → ℝ // Summable (fun i => (x i)^2)}
def dist2s (x y : L2seq) := Real.sqrt (∑' i, (x.val i-y.val i)^2)
def tcs6524 : Prop := ∀ K : ℕ, K ≥ 2 → ∃ N : ℕ, N ≥ 1 ∧ ∃ D : ℝ, D ≥ 1 ∧ ∀ X : Set L2seq,
  (∀ x ∈ X, ∀ r : ℝ, 0 < r → ∃ centers : Finset L2seq, (centers : Set L2seq) ⊆ X ∧ centers.card ≤ K ∧
    ∀ y ∈ X, dist2s x y ≤ r → ∃ z ∈ centers, dist2s z y ≤ r/2) →
  ∃ f : X → Vec N, ∀ x y : X, dist2s x y ≤ distanceE (f x) (f y) ∧ distanceE (f x) (f y) ≤ D*dist2s x y

inductive Edit : Word → Word → Prop where
  | insert (a b : Word) (x : Bool) : Edit (a++b) (a++x::b)
  | erase (a b : Word) (x : Bool) : Edit (a++x::b) (a++b)
  | sub (a b : Word) (x y : Bool) : Edit (a++x::b) (a++y::b)
inductive Steps {α : Type} (edge : α → α → Prop) : ℕ → α → α → Prop where
  | refl (a) : Steps edge 0 a a
  | cons {a b c t} : edge a b → Steps edge t b c → Steps edge (t+1) a c

def editDistance (x y : Word) := sInf {t : ℕ | Steps Edit t x y}
def l₁ {m} (x y : Vec m) := ∑ i, |x i-y i|
def tcs7297 : Prop := ∃ c : ℝ, c > 0 ∧ ∃ N : ℕ, N ≥ 2 ∧ ∀ n ≥ N, ∀ m ≥ 1,
  ∀ f : Cube n → Vec m, ∀ a D : ℝ, 0 < a → 1 ≤ D →
  (∀ x y, let d := editDistance (List.ofFn x) (List.ofFn y)
    a*d ≤ l₁ (f x) (f y) ∧ l₁ (f x) (f y) ≤ D*a*d) → (2:ℝ)^(c*Real.sqrt (logtwo n)) ≤ D

def gridDist {n} (i j : Fin n × Fin n) := Real.sqrt (((i.1.val:ℝ)-j.1.val)^2+((i.2.val:ℝ)-j.2.val)^2)
abbrev GridProb (n : ℕ) := {p : Fin n × Fin n → ℝ // (∀ i, 0 ≤ p i) ∧ ∑ i, p i = 1}
def earth {n} (p q : GridProb n) := sInf {z : ℝ | ∃ T : (Fin n × Fin n) → (Fin n × Fin n) → ℝ,
  (∀ i j, 0 ≤ T i j) ∧ (∀ i, ∑ j, T i j = p.val i) ∧ (∀ j, ∑ i, T i j = q.val j) ∧ z = ∑ i, ∑ j, T i j * gridDist i j}
abbrev L1seq := {x : ℕ → ℝ // Summable (fun i => |x i|)}
def tcs6529 : Prop := ∃ c : ℝ, c > 0 ∧ ∃ N : ℕ, N ≥ 2 ∧ ∀ n ≥ N, ∀ f : GridProb n → L1seq,
  ∀ a D : ℝ, 0 < a → D ≥ 1 → (∀ p q, let d := ∑' i, |(f p).val i-(f q).val i|
    a*earth p q ≤ d ∧ d ≤ D*a*earth p q) → c*logtwo n ≤ D

def seg {d} (a b x : Vec d) : Prop := ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ x = (1-t) • a + t • b
def drawing {n} (adj : Fin n → Fin n → Prop) (p : Fin n → Vec 2) : Prop := Function.Injective p ∧
  (∀ i j k, adj i j → seg (p i) (p j) (p k) → k=i ∨ k=j) ∧
  ∀ i j k l, adj i j → adj k l → ¬((i=k ∧ j=l) ∨ (i=l ∧ j=k)) → ∀ z,
    seg (p i) (p j) z → seg (p k) (p l) z → ∃ h, (h=i ∨ h=j) ∧ (h=k ∨ h=l) ∧ z=p h
/-- Fáry's straight-line characterization of planarity for finite simple graphs. -/
def tcs0377 : Prop := ∃ C : ℝ, C > 0 ∧ ∀ n : ℕ, n ≥ 1 → ∃ U : Finset (Vec 2), (U.card:ℝ) ≤ C*n ∧
  ∀ E : Fin n → Fin n → Prop, Symmetric E → (∀ i, ¬ E i i) → (∃ p, drawing E p) →
    ∃ p, drawing E p ∧ ∀ i, p i ∈ U

def tcs6573 : Prop := ∃ C : ℝ, C > 0 ∧ ∃ k : ℕ, k ≥ 1 ∧ ∀ d : ℕ, d ≥ 1 → ∀ (n : ℕ) (a : Fin n → Vec d) (b : Fin n → ℝ),
  let P := {x : Vec d | ∀ i, dot (a i) x ≤ b i}
  (interior P).Nonempty → (∀ z : Vec d, (∀ i, dot (a i) z = 0) → z = 0) →
  let vertex := fun x => x ∈ P ∧ ∀ y ∈ P, ∀ z ∈ P, x+x = y+z → x = y
  let edge := fun x y => x ≠ y ∧ vertex x ∧ vertex y ∧ ∃ h : Vec d, ∃ r : ℝ,
    (∀ z ∈ P, dot h z ≤ r) ∧ ∀ z : Vec d, (z ∈ P ∧ dot h z = r) ↔ seg x y z
  ∀ x y, vertex x → vertex y → ∃ t : ℕ, (t : ℝ) ≤ C*(n+d)^k ∧ Steps edge t x y

end
end Atlas500.B
