import GroupC.Chains
namespace Atlas500.GroupC
noncomputable section

abbrev Site (L : ℕ) := Fin L × Fin L × Fin L
abbrev Spin (L : ℕ) := Site L → Bool
def gap (x y : ℕ) := (x-y)+(y-x)
def close3 {L} (x y : Site L) := gap x.1.val y.1.val + gap x.2.1.val y.2.1.val + gap x.2.2.val y.2.2.val = 1
def spinEnergy {L} (plus : Bool) (s : Spin L) : ℝ := by
  classical exact (∑ x, ∑ y, if close3 x y then sign (s x)*sign (s y) else 0)/2 +
    if plus then (∑ x, (6-(Finset.univ.filter (close3 x)).card : ℕ)*sign (s x)) else 0
def isingProb {L} (β : ℝ) (plus : Bool) (s : Spin L) :=
  Real.exp (β*spinEnergy plus s)/(∑ x : Spin L, Real.exp (β*spinEnergy plus x))
def mag (β : ℝ) (R : ℕ) : ℝ :=
  let i : Fin (2*R+1) := ⟨R,by omega⟩
  ∑ s, isingProb β true s * sign (s (i,i,i))
def isingCritical := sInf {β : ℝ | 0 ≤ β ∧ 0 < sInf {m : ℝ | ∃ R : ℕ, 1 ≤ R ∧ mag β R=m}}
def isingStep {L} (β : ℝ) (s t : Spin L) : ℝ :=
  (∑ i : Site L, ∑ b : Bool, if Function.update s i b=t then
    isingProb β false t / (∑ b' : Bool, isingProb β false (Function.update s i b')) else 0) / L^3
def TCS6668 : Prop := ∃ a b : ℕ, ∀ L ≥ 1, ∃ t ≤ (a+1)*(L+1)^(b+1),
  ∀ s : Spin L, (∑ x, |markovPower (isingStep isingCritical) t s x - isingProb isingCritical false x|)/2 ≤ 1/4

abbrev Lattice := ℤ × ℤ
def adjacent2 (x y : Lattice) := (x.1-y.1).natAbs+(x.2-y.2).natAbs=1
def independent2 (A : Finset Lattice) := ∀ u ∈ A, ∀ v ∈ A, ¬adjacent2 u v
/-- Atom probabilities on every finite coordinate set, supported on independent occupancies.
Countability plus consistent finite marginals determines the Borel law on the product. -/
structure CylinderLaw where
  mass : Finset Lattice → Finset Lattice → ℝ
  nonnegative : ∀ D A, 0 ≤ mass D A
  invalid : ∀ D A, ¬(A ⊆ D ∧ independent2 A) → mass D A=0
  one : mass ∅ ∅=1
  consistent : ∀ D E, D ⊆ E → ∀ A ∈ D.powerset,
    mass D A = ∑ B ∈ E.powerset.filter (fun B => B ∩ D=A), mass E B
def nearBoundary (D E : Finset Lattice) := ∀ u ∈ D, ∀ v, adjacent2 u v → v ∉ D → v ∈ E
def specifications (activity : ℝ) (μ : CylinderLaw) : Prop := by
  classical
  exact ∀ D E : Finset Lattice, Disjoint D E → nearBoundary D E → ∀ B ∈ E.powerset,
    ∀ A ∈ D.powerset,
    let weight (Z : Finset Lattice) := if independent2 (Z∪B) then activity^Z.card else 0
    μ.mass (D∪E) (A∪B) * (∑ Z ∈ D.powerset, weight Z) = μ.mass E B * weight A
def TCS7485 : Prop := ∃ c : ℝ, 0 < c ∧
  (∀ activity : ℝ, 0 < activity → activity < c → ∃! μ : CylinderLaw, specifications activity μ) ∧
  ∀ activity : ℝ, c < activity → ∃ μ ν : CylinderLaw, specifications activity μ ∧ specifications activity ν ∧ μ ≠ ν

end
end Atlas500.GroupC
