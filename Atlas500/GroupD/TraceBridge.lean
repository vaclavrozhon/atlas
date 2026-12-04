import GroupD.Codes
import Mathlib.Topology.Instances.ENNReal.Lemmas
import Mathlib.Tactic.NormNum

/-! The reference definitions below are extracted from OpenAI's ComparatorChallenges/TraceReconstruction.lean
at adc7f1241b42e322a6451854ab7e4b4c146bf78a (Apache 2.0, see LICENSE-OpenAI).
The local namespace avoids collisions with platform imports. Imports were narrowed and unused definitions omitted. -/
namespace TCS500.Reference

open scoped ENNReal
noncomputable section

namespace TraceReconstruction

abbrev Word (n : ℕ) := Fin n → Bool
abbrev Mask (n : ℕ) := Fin n → Bool
abbrev Trace := List Bool

/-- `true` retains the bit. The observer gets only the resulting list. -/
def traceOfMask {n : ℕ} (x : Word n) (a : Mask n) : Trace :=
  ((List.finRange n).filter fun i => a i).map x

/-- The deletion-mask probability, with deletion probability `q`. -/
def maskWeight {n : ℕ} (q : ℝ) (a : Mask n) : ℝ :=
  ∏ i, if a i then 1 - q else q

/-- The estimator may depend arbitrarily on n, q and every complete sample.
    Its value is its conditional probability of reporting the given input. -/
def IsEstimator {n m : ℕ} (A : (Fin m → Trace) → Word n → ℝ) : Prop :=
  (∀ z x, 0 ≤ A z x) ∧ (∀ z, ∑ x : Word n, A z x = 1)

/-- Independent masks generate independent complete traces; no retained
    positions, boundaries or other latent variables are revealed to A. -/
def reconstructionSuccess {n m : ℕ} (q : ℝ)
    (A : (Fin m → Trace) → Word n → ℝ) (x : Word n) : ℝ :=
  ∑ a : Fin m → Mask n,
    (∏ j, maskWeight q (a j)) * A (fun j => traceOfMask x (a j)) x

def SufficientBudget (n : ℕ) (q s : ℝ) (m : ℕ) : Prop :=
  ∃ A : (Fin m → Trace) → Word n → ℝ,
    IsEstimator A ∧ ∀ x, s ≤ reconstructionSuccess q A x

/-- Natural fixed sample budget; infimum of the empty set is infinity. -/
noncomputable def sampleComplexity (n : ℕ) (q s : ℝ) : ℝ≥0∞ :=
  sInf {t | ∃ m : ℕ, SufficientBudget n q s m ∧ t = (m : ℝ≥0∞)}

end TraceReconstruction
end
end TCS500.Reference

namespace TCS500.Full.D
open Filter TCS500.Reference.TraceReconstruction
open scoped Topology ENNReal

/-- The hypothesis is the exported type of OAI.TraceReconstruction.superpolynomial_sample_complexity.
At deletion probability one half, even the fixed success level two thirds contradicts our card. -/
theorem traceNoOfSuperpolynomial
    (hosted : ∀ (q : ℝ), q ∈ Set.Ioo 0 1 → ∀ (s : ℝ), s ∈ Set.Ioc 0 1 →
      ∀ (C : ℝ), 0 < C → Tendsto
        (fun n : ℕ => sampleComplexity n q s / ENNReal.ofReal ((n : ℝ) ^ C)) atTop (𝓝 ⊤)) :
    ¬ traceSamples := by
  intro poly
  obtain ⟨K, a, ha, hs⟩ := poly (1/2) (by norm_num) (by norm_num)
  have divergence := hosted (1/2) (by constructor <;> norm_num)
    (2/3) (by constructor <;> norm_num) a (by exact_mod_cast ha)
  obtain ⟨n, hn, hlarge⟩ := ((eventually_ge_atTop 2).and
    (ENNReal.tendsto_nhds_top_iff_nat.mp divergence K)).exists
  obtain ⟨m, hm, dec, hlaw, hdec⟩ := hs n hn
  have budget : SufficientBudget n (1/2) (2/3) m :=
    ⟨dec, ⟨fun z => (hlaw z).1, fun z => (hlaw z).2⟩, hdec⟩
  have upper : sampleComplexity n (1/2) (2/3) ≤ (m : ℝ≥0∞) :=
    sInf_le ⟨m, budget, rfl⟩
  have npos : n ≠ 0 := by omega
  have denom : ENNReal.ofReal ((n : ℝ) ^ (a : ℝ)) = (n : ℝ≥0∞)^a := by
    rw [Real.rpow_natCast, ENNReal.ofReal_pow (by positivity)]
    simp
  change (K : ℝ≥0∞) < sampleComplexity n (1/2) (2/3) / ENNReal.ofReal ((n : ℝ) ^ (a : ℝ)) at hlarge
  rw [denom] at hlarge
  apply (not_lt_of_ge _ hlarge)
  apply (ENNReal.div_le_iff (by simp [npos]) (by finiteness)).2
  exact upper.trans (by exact_mod_cast hm)

end TCS500.Full.D
