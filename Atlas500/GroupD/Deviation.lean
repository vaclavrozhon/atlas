import Mathlib.Probability.Independence.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
open MeasureTheory ProbabilityTheory
open scoped BigOperators
namespace TCS500.Full.D
noncomputable def feige : Prop := ∀ n : Nat, 0 < n → ∀ (Ω : Type) [MeasurableSpace Ω]
  (μ : Measure Ω) [IsProbabilityMeasure μ] (X : Fin n → Ω → ℝ),
  (∀ i, Measurable (X i) ∧ Integrable (X i) μ ∧ (∀ᵐ ω ∂μ, 0 ≤ X i ω) ∧ (∫ ω, X i ω ∂μ) ≤ 1) →
  iIndepFun X μ → Real.exp (-1) ≤ μ.real {ω | (∑ i, X i ω) < (∑ i, ∫ z, X i z ∂μ) + 1}
end TCS500.Full.D
