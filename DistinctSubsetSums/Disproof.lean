import EpochDisproof
import SubsetSumCard
import Lean.Util.CollectAxioms

namespace TCS500.DistinctSubsetSums

/-- A conjectured sequence bound would contradict the published set-theoretic disproof. -/
theorem disproof : ¬ P := fun h => Erdos1.erdos_1.disproof (epochBound_of_card h)

/-- A counterexample exists at every requested scale. -/
theorem counterexamples (c : ℝ) (hc : 0 < c) :
    ∃ (k : ℕ) (a : Fin (k + 1) → ℕ), StrictMono a ∧ (∀ i, 0 < a i) ∧
      Function.Injective (fun S : Finset (Fin (k + 1)) => ∑ i ∈ S, a i) ∧
      (a (Fin.last k) : ℝ) < c * (2 : ℝ) ^ (k + 1) := by
  classical
  have h := disproof
  unfold P at h
  push Not at h
  exact h c hc

end TCS500.DistinctSubsetSums

open Lean

run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for decl in #[``Erdos1.erdos_1.disproof, ``TCS500.DistinctSubsetSums.disproof,
      ``TCS500.DistinctSubsetSums.counterexamples] do
    for ax in ← collectAxioms decl do
      unless allowed.contains ax do
        throwError "{decl} depends on unexpected axiom {ax}"

#print axioms TCS500.DistinctSubsetSums.disproof
#print axioms TCS500.DistinctSubsetSums.counterexamples
