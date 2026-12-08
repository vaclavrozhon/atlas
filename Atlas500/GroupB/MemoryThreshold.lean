import GroupB.Oracles

namespace Atlas500.B

/-- TCS-0724. With O(d log d) retained bits and adversarial choices of
subgradients, can a deterministic first-order method improve the query
exponent for attaining additive error 1/d by a fixed positive amount? -/
def tcs0724SubquadraticQueries : Prop :=
  ∃ δ memoryConstant queryConstant : ℝ,
    0 < δ ∧ 0 < memoryConstant ∧ 0 < queryConstant ∧
    ∃ firstDimension : ℕ, 2 ≤ firstDimension ∧ ∀ d ≥ firstDimension,
      ∃ retainedBits queries : ℕ,
        (retainedBits : ℝ) ≤ memoryConstant * d * Real.log d ∧
        (queries : ℝ) ≤ queryConstant * (d : ℝ) ^ ((2 : ℝ) - δ) ∧
        @attainableMemoryError d retainedBits queries (1 / (d : ℝ))

end Atlas500.B
