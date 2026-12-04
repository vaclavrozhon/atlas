import Mathlib
import Lax342547.CliqueMinor

namespace TCS500.Hadwiger

open Lax342547.CliqueMinor

/-- Ordinary clique minors in any nonempty finite simple graph (TCS-6651). -/
def Statement : Prop :=
  ∀ (n : Nat), 1 ≤ n → ∀ (G : SimpleGraph (Fin n)) (t : Nat), 1 ≤ t →
    t ≤ G.chromaticNumber.toNat → HasCliqueMinor G t

end TCS500.Hadwiger
