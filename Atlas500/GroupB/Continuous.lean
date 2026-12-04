import Mathlib.Analysis.Calculus.ContDiff.Defs
import GroupB.Gaussian
import Mathlib.Topology.Connected.Basic

namespace Atlas500.B
open scoped BigOperators ENNReal ContDiff
open MeasureTheory
noncomputable section
open Classical
abbrev BallPts (d : ℕ) := {x : Vec d // lengthE x≤1}
def solvedConvex {d} (f : BallPts d → ℝ) (ε : ℝ) : {t : ℕ} → Tree (BallPts d) (ℝ × Vec d) (BallPts d) t → Prop
  | _, .ret x => ∀ y, f x≤f y+ε
  | _, .ask x next => ∀ g : Vec d, (∀ y, f x+dot g (y.val-x.val)≤f y) → solvedConvex f ε (next (f x,g))
def tcs0722 : Prop := ∃ (C a : ℝ), C>0 ∧ a>0 ∧ ∀ d≥1, ∀ ε : ℝ, 0<ε → ε≤1/2 →
  ∃ tree : Tree (BallPts d) (ℝ × Vec d) (BallPts d) ⌊C*(d+1:ℝ)^a*⌈Real.log (2/ε)⌉₊⌋₊,
  ∀ (f : Vec d → ℝ), ConvexOn ℝ {x | lengthE x≤1} f →
    (∀ x y : BallPts d, |f x.val-f y.val|≤distanceE x.val y.val) → solvedConvex (fun x => f x.val) ε tree

def projLine (p v x : Vec 3) := p+(dot (x-p) v/dot v v) • v
def nearestLine {n} (p v : Fin n → Vec 3) (x : Vec 3) := Finset.univ.filter (fun i =>
  ∀ j, distanceE x (projLine (p i) (v i) x)≤distanceE x (projLine (p j) (v j) x))
/-- Local ambient smooth coordinates flatten the stratum onto a coordinate plane. -/
def smoothStratum (s : Set (Vec 3)) (d : Nat) := ∀ x ∈ s,
  ∃ (u v : Set (Vec 3)) (f g : Vec 3 → Vec 3), IsOpen u ∧ IsOpen v ∧ x ∈ u ∧
    Set.MapsTo f u v ∧ Set.MapsTo g v u ∧ Set.LeftInvOn g f u ∧ Set.LeftInvOn f g v ∧
    ContDiffOn ℝ ∞ f u ∧ ContDiffOn ℝ ∞ g v ∧
    ∀ z ∈ u, z ∈ s ↔ ∀ j : Fin 3, d≤j.val → f z j=0
def tcs0417 : Prop := ∀ ε : ℝ, 0<ε → ∃ C : ℝ, C>0 ∧ ∀ n≥2, ∀ p v : Fin n → Vec 3,
  (∀ i, v i≠0) → (Function.Injective (fun i => Set.range (fun t : ℝ => p i+t • v i))) →
  (∀ x, (nearestLine p v x).card≤4) →
  (∀ I : Finset (Fin n), I.Nonempty → I.card≤4 → smoothStratum {x | nearestLine p v x=I} (4-I.card)) →
  ∀ counts : Finset (Fin n) → ℕ,
    (∀ I, ∃ reps : Fin (counts I) → Vec 3, (∀ i, nearestLine p v (reps i)=I) ∧
      ∀ i j, i≠j → reps j ∉ connectedComponentIn {x | nearestLine p v x=I} (reps i)) →
    ((∑ I, counts I):ℝ) ≤ C*(n:ℝ)^(2+ε)

def derivAt2 (f : Vec 2 → ℝ) (g : Vec 2) (x : Vec 2) := ∀ ε : ℝ, ε>0 → ∃ δ : ℝ, δ>0 ∧
  ∀ y, distanceE x y≤δ → |f y-f x-dot g (y-x)| ≤ ε*distanceE x y
def xy (x y : ℝ) (i : Fin 2) := if i.val=0 then x else y
def localMM (f : Vec 2 → ℝ) (z : Vec 2) := ∃ (δ₀ : ℝ) (h : ℝ → ℝ), 0<δ₀ ∧
  (∀ ε : ℝ, 0<ε → ∃ s : ℝ, 0<s ∧ ∀ δ, 0<δ → δ≤s → 0≤h δ ∧ h δ≤ε) ∧
  ∀ δ, 0<δ → δ≤δ₀ → 0≤h δ ∧ ∀ x y, |x-z 0|≤δ → |y-z 1|≤δ →
    f (xy (z 0) y) ≤ f z ∧ ∃ v, |v-z 1|≤h δ ∧ f z ≤ f (xy x v)
def limVec {d} (l : ℕ → Vec d) (z : Vec d) := ∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ n≥N, distanceE (l n) z≤ε
def tcs0673 : Prop := ∃ P : List ROp, ratProg P ∧ noSqrt P ∧
  ∀ (f : Vec 2 → ℝ) (g : Vec 2 → Vec 2) (H : Vec 2 → Entries 2 2 ℝ) (L : ℝ), 0<L →
    (∀ z, derivAt2 f (g z) z ∧ ∀ i, derivAt2 (fun y => g y i) (H z i) z) →
    (∀ i j, Continuous (fun z => H z i j)) → (∀ x y, distanceE (g x) (g y)≤L*distanceE x y) →
    ∃ l : Vec 2 → ℕ → Vec 2, (∀ z, l z 0=z ∧ ∀ n, ∃ t, let points := (List.range (n+1)).map (l z)
      realDet P ([L,(n:ℝ)]++points.flatMap (fun u => List.ofFn u++[f u]++List.ofFn (g u))) t=some (List.ofFn (l z (n+1)))) ∧
    (∀ᵐ z ∂(leb (Fin 2)), ∀ v, limVec (l z) v → localMM f v) ∧
    ∀ v, g v=0 → H v 1 1<0 → 0<H v 0 0-(H v 0 1)^2/H v 1 1 →
      ∃ r : ℝ, r>0 ∧ ∀ z, distanceE z v<r → limVec (l z) v

abbrev ArmAlg (n : ℕ) := ℝ → List (Fin n × ℝ) → Sum (Fin n) (Fin n)
def stopped {n} (A : ArmAlg n) (μ : Vec n) (seed : ℝ) (noise : ℕ → ℝ) :
    ℕ → ℕ → List (Fin n × ℝ) → Option (Fin n)
  | 0, _, h => (A seed h).elim (fun _ => none) some
  | t+1, i, h => (A seed h).elim (fun j => stopped A μ seed noise t (i+1) (h++[(j,μ j+noise i)])) some
def armProb {n} (A : ArmAlg n) (μ : Vec n) (t : ℕ) (event : Option (Fin n) → Prop) :=
  ∫ z, if 0≤z (none : Option (Fin t)) ∧ z none≤1 then
    (∏ j, Real.exp (-(z (some j))^2/2)/Real.sqrt (2*Real.pi))*
    indicator (event (stopped A μ (z none) (fun i => if h : i<t then z (some ⟨i,h⟩) else 0) t 0 [])) else 0 ∂(leb (Option (Fin t)))
def best {n} (μ : Vec n) (i : Fin n) := (∀ j, 0≤μ j ∧ μ j≤1) ∧ ∀ j, j≠i → μ j<μ i
def armAllowed {n} (A : ArmAlg n) (δ : ℝ) := (∀ t : ℕ, Measurable (fun z : ℝ × (Fin t → Fin n × ℝ) => A z.1 (List.ofFn z.2))) ∧
  ∀ μ i, best μ i → ∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ t≥N, armProb A μ t (·=none)≤ε ∧ armProb A μ t (·=some i)≥1-δ-ε
def tcs0687 : Prop := ∃ c C : ℝ, 0<c ∧ c≤C ∧ ∀ n≥2, ∀ (μ : Vec n) (i : Fin n), best μ i →
  ∀ δ : ℝ, 0<δ → δ<1/10 →
  let h := fun j => if j=i then (0:ℝ) else (μ i-μ j)^(-2:ℤ); let H := ∑ j, h j
  let p := fun r : ℕ => (∑ j, if (2:ℝ)^(-(r:ℤ)-1)<μ i-μ j ∧ μ i-μ j≤(2:ℝ)^(-(r:ℤ)) then h j else 0)/H
  let cost := H*(Real.log (1/δ) - ∑' r : ℕ, p r*Real.log (p r))
  let L : ℝ≥0∞ := ⨅ A : {A : ArmAlg n // armAllowed A δ}, (∑ π : Equiv.Perm (Fin n),
    ∑' t : ℕ, ENNReal.ofReal (armProb A.val (μ ∘ π) t (·=none)))/n.factorial
  ENNReal.ofReal (c*cost)≤L ∧ L≤ENNReal.ofReal (C*cost)
end
end Atlas500.B
