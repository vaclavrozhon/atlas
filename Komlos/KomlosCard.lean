import Mathlib.Data.Matrix.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

open scoped BigOperators

namespace TCS500.Komlos

/-- TCS-7314. One positive constant and one signing for all rows of each matrix. -/
def P : Prop :=
  ∃ C : ℝ, 0 < C ∧
    ∀ (m n : ℕ), 0 < m → 0 < n →
    ∀ A : Matrix (Fin m) (Fin n) ℝ, (∀ j, ∑ i, A i j ^ 2 ≤ 1) →
    ∃ x : Fin n → ℝ, (∀ j, x j = 1 ∨ x j = -1) ∧
      ∀ i, |∑ j, A i j * x j| ≤ C

/-- The hypothesis is the type of Guo, Fang and Lu's coordinate theorem
    `Komlos.komlos`. The unconditional proof in KomlosProof applies it. -/
theorem ofGuoFangLu
    (h : ∀ (m n : ℕ) (v : Fin n → Fin m → ℝ), (∀ j, ∑ i, v j i ^ 2 ≤ 1) →
      ∃ ε : Fin n → ℝ, (∀ j, ε j = 1 ∨ ε j = -1) ∧
        ∀ i, |∑ j, ε j * v j i| < 3 * Real.sqrt (2 * Real.pi)) : P := by
  refine ⟨3 * Real.sqrt (2 * Real.pi), ?_, ?_⟩
  · exact mul_pos (by norm_num) (Real.sqrt_pos.2 (mul_pos (by norm_num) Real.pi_pos))
  · intro m n _hm _hn A hA
    obtain ⟨x, hx, hrows⟩ := h m n (fun j i => A i j) hA
    refine ⟨x, hx, fun i => ?_⟩
    simpa only [mul_comm] using (hrows i).le

end TCS500.Komlos
