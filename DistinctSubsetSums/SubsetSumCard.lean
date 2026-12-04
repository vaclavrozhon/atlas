import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sort
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

open scoped BigOperators

namespace TCS500.DistinctSubsetSums

/-- TCS-7519. A positive length is written `k + 1`, with maximum at `Fin.last k`. -/
def P : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ (k : ℕ) (a : Fin (k + 1) → ℕ),
    StrictMono a → (∀ i, 0 < a i) →
    Function.Injective (fun S : Finset (Fin (k + 1)) => ∑ i ∈ S, a i) →
    c * (2 : ℝ) ^ (k + 1) ≤ (a (Fin.last k) : ℝ)

/-- The target that Epoch's published proof disproves. -/
def EpochBound : Prop :=
  ∃ C > (0 : ℝ), ∀ (N : ℕ) (A : Finset ℕ),
    (A ⊆ Finset.Icc 1 N ∧ Function.Injective (fun S : A.powerset => S.val.sum id)) →
    N ≠ 0 → C * 2 ^ A.card < N

/-- Sort the set and halve the conjectured constant to get the strict bound. -/
theorem epochBound_of_card (h : P) : EpochBound := by
  obtain ⟨c, hc, hseq⟩ := h
  refine ⟨min (c / 2) (1 / 2), lt_min (by linarith) (by norm_num), ?_⟩
  intro N A hA hN
  obtain ⟨hsub, hinj⟩ := hA
  cases hk : A.card with
  | zero =>
    have hN' : (1 : ℝ) ≤ N := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hN
    simp only [pow_zero, mul_one]
    exact (lt_of_le_of_lt (min_le_right _ _) (by norm_num : (1/2 : ℝ) < 1)).trans_le hN'
  | succ k =>
    let e := A.orderEmbOfFin hk
    have he (i) : e i ∈ A := A.orderEmbOfFin_mem hk i
    have hmap (S : Finset (Fin (k + 1))) : S.map e.toEmbedding ∈ A.powerset := by
      apply Finset.mem_powerset.mpr
      intro y hy
      obtain ⟨i, _, rfl⟩ := Finset.mem_map.mp hy
      exact he i
    have hdistinct : Function.Injective (fun S : Finset (Fin (k + 1)) => ∑ i ∈ S, e i) := by
      intro S T hsum
      apply Finset.map_injective e.toEmbedding
      have hsame := hinj (a₁ := ⟨_, hmap S⟩) (a₂ := ⟨_, hmap T⟩) (by
        simpa only [Finset.sum_map, id_eq] using hsum)
      exact congrArg Subtype.val hsame
    have hlast := hseq k e e.strictMono (fun i => (Finset.mem_Icc.mp (hsub (he i))).1) hdistinct
    have htop : (e (Fin.last k) : ℝ) ≤ N := by
      exact_mod_cast (Finset.mem_Icc.mp (hsub (he (Fin.last k)))).2
    have hc' : min (c / 2) (1 / 2) < c := (min_le_left _ _).trans_lt (by linarith)
    exact (mul_lt_mul_of_pos_right hc' (by positivity)).trans_le (hlast.trans htop)

end TCS500.DistinctSubsetSums
