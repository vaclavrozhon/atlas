import FranklCard
import Frankl.HostedDefinitions
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Tactic.NormNum

namespace TCS500.Frankl

universe u

/-- The signature of the public Prove2Me theorem `TenChallenges.challenge_09`.
    The predicates and rational-valued density are imported from the published definitions. -/
def Hosted : Prop :=
  ∀ {U : Type u} [DecidableEq U] (F : Finset (Finset U)),
    IsUnionClosed F → Nondegenerate F → ∃ x, density F x ≥ (1 / 2 : ℚ)

private theorem nondegenerate_iff {α : Type*} [DecidableEq α] (F : Finset (Finset α)) :
    Nondegenerate F ↔ ∃ A ∈ F, A.Nonempty := by
  constructor
  · rintro ⟨hF, hF'⟩
    by_contra! h
    exact hF' (Finset.eq_singleton_iff_nonempty_unique_mem.mpr
      ⟨Finset.nonempty_iff_ne_empty.mpr hF, h⟩)
  · rintro ⟨A, hA, hA'⟩
    constructor
    · exact Finset.nonempty_iff_ne_empty.mp ⟨A, hA⟩
    · intro h
      rw [h, Finset.mem_singleton] at hA
      exact hA'.ne_empty hA

private theorem density_iff {α : Type*} [DecidableEq α] {F : Finset (Finset α)}
    (hF : F.Nonempty) (x : α) :
    density F x ≥ (1 / 2 : ℚ) ↔ F.card ≤ 2 * (F.filter (fun A => x ∈ A)).card := by
  have hpos : 0 < F.card := Finset.card_pos.mpr hF
  have hpos' : (0 : ℚ) < F.card := by exact_mod_cast hpos
  change (1 / 2 : ℚ) ≤ density F x ↔ _
  rw [density, max_eq_right hpos, div_le_div_iff₀ (by norm_num : (0 : ℚ) < 2) hpos', one_mul, mul_comm]
  unfold occurrences
  exact_mod_cast Iff.rfl

/-- Equivalence with the platform's full half-density question, in every universe. -/
theorem card_iff_hosted : P.{u} ↔ Hosted.{u} := by
  constructor
  · intro h α _ F hclosed hnondeg
    have hnon := (nondegenerate_iff F).mp hnondeg
    obtain ⟨x, _, hfreq⟩ := h (_root_.Frankl.familyUnion F) F
      (fun _ hA => _root_.Frankl.subset_familyUnion_of_mem hA) hnon
      (fun _ hA _ hB => hclosed hA hB)
    exact ⟨x, (density_iff (Finset.nonempty_iff_ne_empty.mpr hnondeg.1) x).mpr hfreq⟩
  · intro h α _ U F hsub hnon hclosed
    have hF : F.Nonempty := hnon.imp (fun _ hA => hA.1)
    obtain ⟨x, hx⟩ := h F (fun _ _ hS hT => hclosed _ hS _ hT) ((nondegenerate_iff F).mpr hnon)
    have hfreq := (density_iff hF x).mp hx
    have hpos := Finset.card_pos.mpr hF
    have hcount : 0 < (F.filter (fun A => x ∈ A)).card := by omega
    obtain ⟨B, hB⟩ := Finset.card_pos.mp hcount
    obtain ⟨hBF, hxB⟩ := Finset.mem_filter.mp hB
    exact ⟨x, hsub B hBF hxB, hfreq⟩

end TCS500.Frankl

#print axioms TCS500.Frankl.card_iff_hosted

open Lean in
run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for ax in ← collectAxioms ``TCS500.Frankl.card_iff_hosted do
    unless allowed.contains ax do
      throwError "card_iff_hosted depends on unexpected axiom {ax}"
