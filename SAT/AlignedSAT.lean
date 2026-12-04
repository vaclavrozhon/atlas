import BenchmarkSAT

namespace TCS500.SAT
open Sat3 (CNF Satisfiable)

/-- The proposed proof-compatible cards retain deterministic bit computation. -/
def AlignedETH : Prop := 0 < SatFree.s 3
def AlignedSETH : Prop := SatFree.sInfty = 1

theorem alignedETHNo (h : SatFree.AllZero) : ¬ AlignedETH := by
  unfold AlignedETH
  rw [h.1 3 (by decide)]
  exact lt_irrefl _

theorem alignedSETHNo (h : SatFree.AllZero) : ¬ AlignedSETH := h.2.2.2

/-- The same fixed-width rate vanishes when a third of the random strings may fail. -/
theorem randomizedRateZero (h : SatFree.AllZeroRandomized) (q : Nat) (hq : 3 ≤ q) :
    SatFree.sRand (1/3 : ℝ) q = 0 := h _ (by positivity) q hq

/-- The preprocessor preserves satisfiability, including empty and repeated clauses.
The cost of running it on a multitape bit machine is a separate question. -/
theorem eraseCopies {n : Nat} (f : CNF n) : Satisfiable f.dedup ↔ Satisfiable f := by
  simp only [Sat3.Satisfiable, List.mem_dedup]

theorem normalizeValid {q n : Nat} (f : CNF n) (valid : RawValid q f) :
    SatK.IsKCNF q f.dedup ∧ RawValid q f.dedup := by
  obtain ⟨hw, ho⟩ := valid
  have hw' : ∀ c ∈ f.dedup, c.length ≤ q := by simpa only [List.mem_dedup] using hw
  refine ⟨⟨hw', List.nodup_dedup f⟩, hw', ?_⟩
  simpa only [List.mem_dedup] using ho

example : natCode 0 = [true,false,true] ∧ natCode 1 = [true,true,false,true,false] := by decide
example : literalCode (n := 1) (0, true) = false :: natCode 1 ∧
    literalCode (n := 1) (0, false) = true :: natCode 1 := by decide
example : encode ([] : CNF 0) ≠ encode ([[]] : CNF 0) := by decide
example : Satisfiable ([] : CNF 0) ∧ ¬ Satisfiable ([[]] : CNF 0) := by
  simp [Sat3.Satisfiable]

end TCS500.SAT
