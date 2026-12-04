import Card
import Lax342547Proofs.CliqueMinor

namespace TCS500.Hadwiger

open Lax342547.CliqueMinor Lax342547Proofs.CliqueMinor

/-- Excluding a coloring with t−1 colors is exactly the card's lower bound
on the chromatic number of a finite graph. -/
theorem threshold_iff {n t : Nat} (G : SimpleGraph (Fin n)) (ht : 1 ≤ t) :
    t ≤ G.chromaticNumber.toNat ↔ ¬ G.Colorable (t - 1) := by
  constructor
  · intro h hc
    have hc' : G.chromaticNumber.toNat ≤ t - 1 := ENat.toNat_le_of_le_coe hc.chromaticNumber_le
    omega
  · intro h
    by_contra! hlt
    exact h (G.colorable_chromaticNumber_of_fintype.mono (by omega))

/-- The single branch set may consist of any one vertex. -/
theorem order_one {n : Nat} (hn : 1 ≤ n) (G : SimpleGraph (Fin n)) :
    HasCliqueMinor G 1 := by
  letI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  exact cliqueMinor_one G

/-- Choose t equal to the chromatic number of a graph with h(G) < χ(G). -/
theorem refutes_of_gap {n : Nat} (hn : 1 ≤ n) (G : SimpleGraph (Fin n))
    (gap : hadwigerNumber G < G.chromaticNumber.toNat) : ¬ Statement := by
  intro hadwiger
  have minor := hadwiger n hn G G.chromaticNumber.toNat (by omega) (Nat.le_refl _)
  exact (Nat.not_le_of_lt gap) (cliqueMinor_le_hadwigerNumber minor)

/-- This premise is the type of the archived graph counterexample theorem. -/
theorem fromArchivedCounterexamples
    (h : ∀ lowerBound : ℕ, ∃ m : ℕ, lowerBound ≤ m ∧ 5 ≤ m ∧
      ∃ G : SimpleGraph (Fin m), G.indepNum ≤ 2 ∧ hadwigerNumber G < G.chromaticNumber.toNat) :
    ¬ Statement := by
  obtain ⟨_, _, hn, G, _, gap⟩ := h 5
  exact refutes_of_gap (by omega) G gap

end TCS500.Hadwiger
