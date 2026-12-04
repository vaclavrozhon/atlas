import Definitions.Def_ParetoEFX296_Approx_Setting

namespace TCS500.EFX

open ParetoEFX296.Approx

/-- Evaluate both bundles from the perspective of i. Only goods with positive
value for i trigger a comparison. An owner function allocates every good once. -/
def PositiveEFX {n m : Nat} (v : Fin n → Fin m → ℝ)
    (owner : Allocation (Fin n) (Fin m)) : Prop :=
  ∀ i j, ∀ g ∈ bundle owner j, 0 < v i g →
    value v i ((bundle owner j).erase g) ≤ value v i (bundle owner i)

/-- The existence question in TCS-0011. -/
def Statement : Prop :=
  ∀ (n m : Nat), 4 ≤ n → ∀ v : Fin n → Fin m → ℝ,
    (∀ i g, 0 ≤ v i g) →
    ∃ owner : Allocation (Fin n) (Fin m), PositiveEFX v owner

end TCS500.EFX
