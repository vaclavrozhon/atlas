import Card
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.NormNum

namespace TCS500.EFX

open ParetoEFX296.Approx

/-- The existing platform predicate at factor 1 suffices for the TCS500
definition. Its distinct-agent condition omits the trivial self-comparison. -/
theorem ofAllGoods {n m : Nat} {v : Fin n → Fin m → ℝ}
    (hv : ∀ i g, 0 ≤ v i g) {owner : Allocation (Fin n) (Fin m)}
    (h : IsAlphaEFX v 1 owner) : PositiveEFX v owner := by
  intro i j g hg _
  by_cases same : i = j
  · subst j
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.erase_subset _ _)
      (fun h _ _ => hv i h)
  · simpa using h i j same g hg

/-- Assigning distinct owners to all goods works for any nonnegative real table. -/
theorem ofInjectiveOwner {n m : Nat} (v : Fin n → Fin m → ℝ)
    (hv : ∀ i g, 0 ≤ v i g) (owner : Fin m → Fin n) (hinj : Function.Injective owner) :
    PositiveEFX v owner := by
  intro i j g hg _
  have howner : owner g = j := (Finset.mem_filter.mp hg).2
  have erased : (bundle owner j).erase g = ∅ := by
    apply Finset.eq_empty_iff_forall_notMem.mpr
    intro a ha
    obtain ⟨hne, ha⟩ := Finset.mem_erase.mp ha
    exact hne (hinj ((Finset.mem_filter.mp ha).2.trans howner.symm))
  rw [erased]
  simpa [value] using Finset.sum_nonneg (s := bundle owner i) (fun g _ => hv i g)

theorem exists_of_goods_le_agents {n m : Nat} (hmn : m ≤ n)
    (v : Fin n → Fin m → ℝ) (hv : ∀ i g, 0 ≤ v i g) :
    ∃ owner : Fin m → Fin n, PositiveEFX v owner := by
  exact ⟨fun g => g.castLE hmn, ofInjectiveOwner v hv _ (fun _ _ h => Fin.ext (congrArg (fun q : Fin n => q.val) h))⟩

/-- Every good goes to agent 0. All agents value good 0 at one and good 1 at zero. -/
private def exampleOwner : Fin 2 → Fin 4 := fun _ => 0
private def exampleValue : Fin 4 → Fin 2 → ℝ := fun _ g => if g = 0 then 1 else 0

theorem positiveGoodConventionDiffers :
    PositiveEFX exampleValue exampleOwner ∧ ¬ IsAlphaEFX exampleValue 1 exampleOwner := by
  constructor
  · intro i j g hg hpos
    have hj : j = 0 := (Finset.mem_filter.mp hg).2.symm
    subst j
    have hgzero : g = 0 := by
      by_contra hne
      simp [exampleValue, hne] at hpos
    subst g
    have left : value exampleValue i ((bundle exampleOwner 0).erase 0) = 0 := by
      simp [value, exampleValue, bundle, exampleOwner, Finset.sum_ite_eq']
    rw [left]
    apply Finset.sum_nonneg
    intro g _
    unfold exampleValue
    split <;> norm_num
  · intro h
    have inequality := h (1 : Fin 4) 0 (by decide) (1 : Fin 2) (by simp [bundle, exampleOwner])
    norm_num [value, bundle, exampleOwner, exampleValue, Finset.sum_ite_eq'] at inequality

end TCS500.EFX
