import Frankl.Basic
import Lean.Util.CollectAxioms

namespace TCS500.Frankl

universe u

/-- The conclusion of TCS-7514 on the specified finite ground set. -/
def HasWitness {α : Type*} [DecidableEq α] (U : Finset α) (F : Finset (Finset α)) : Prop :=
  ∃ x ∈ U, F.card ≤ 2 * (F.filter (fun A => x ∈ A)).card

/-- Frankl's unrestricted union-closed sets conjecture, TCS-7514. -/
def P : Prop :=
  ∀ {α : Type u} [DecidableEq α] (U : Finset α) (F : Finset (Finset α)),
    (∀ A ∈ F, A ⊆ U) → (∃ A ∈ F, A.Nonempty) →
    (∀ A ∈ F, ∀ B ∈ F, A ∪ B ∈ F) → HasWitness U F

private theorem witness_of_member {α : Type*} [DecidableEq α] {U : Finset α}
    {F : Finset (Finset α)} (hsub : ∀ A ∈ F, A ⊆ U)
    {x : α} (hx : _root_.Frankl.IsFranklElement x F) : HasWitness U F := by
  obtain ⟨A, hA, hxA⟩ := _root_.Frankl.mem_familyUnion.mp hx.1
  exact ⟨x, hsub A hA hxA, hx.2⟩

/-- Equivalence with the reference project, whose ground set is the union of the family. -/
theorem card_iff_reference : P.{0} ↔ _root_.Frankl.FranklConjecture := by
  constructor
  · intro h α _ F hclosed hnonempty
    obtain ⟨x, hx, hfreq⟩ := h (_root_.Frankl.familyUnion F) F
      (fun _ hA => _root_.Frankl.subset_familyUnion_of_mem hA) hnonempty hclosed
    exact ⟨x, hx, hfreq⟩
  · intro h α _ U F hsub hnonempty hclosed
    obtain ⟨x, hx⟩ := h F hclosed hnonempty
    exact witness_of_member hsub hx

/-- The full half-frequency conclusion when the family has a member of size one or two.
    Other members and the finite ground set may be arbitrarily large. -/
theorem of_small_member {α : Type*} [DecidableEq α] {U : Finset α}
    {F : Finset (Finset α)} (hsub : ∀ A ∈ F, A ⊆ U)
    (hclosed : _root_.Frankl.IsUnionClosed F)
    (hsmall : ∃ A ∈ F, 0 < A.card ∧ A.card ≤ 2) : HasWitness U F := by
  obtain ⟨A, hA, hpos, hle⟩ := hsmall
  have hc : A.card = 1 ∨ A.card = 2 := by omega
  rcases hc with h1 | h2
  · obtain ⟨x, rfl⟩ := Finset.card_eq_one.mp h1
    exact witness_of_member hsub (_root_.Frankl.isFranklElement_of_singleton_mem hclosed hA)
  · obtain ⟨x, y, hxy, rfl⟩ := Finset.card_eq_two.mp h2
    rcases _root_.Frankl.isFranklElement_left_or_right_of_pair_mem hclosed hxy hA with hx | hy
    · exact witness_of_member hsub hx
    · exact witness_of_member hsub hy

/-- The remaining families may still contain the empty set. Every nonempty member
    has at least three elements. -/
def LargeMembersCase : Prop :=
  ∀ {α : Type u} [DecidableEq α] (U : Finset α) (F : Finset (Finset α)),
    (∀ A ∈ F, A ⊆ U) → _root_.Frankl.HasNonemptyMember F →
    _root_.Frankl.IsUnionClosed F → (∀ A ∈ F, A.Nonempty → 3 ≤ A.card) → HasWitness U F

theorem card_iff_large_members : P.{u} ↔ LargeMembersCase.{u} := by
  constructor
  · intro h α _ U F hsub hnonempty hclosed _
    exact h U F hsub hnonempty hclosed
  · intro h α _ U F hsub hnonempty hclosed
    by_cases hsmall : ∃ A ∈ F, 0 < A.card ∧ A.card ≤ 2
    · exact of_small_member hsub hclosed hsmall
    · apply h U F hsub hnonempty hclosed
      intro A hA hne
      have hpos := Finset.card_pos.mpr hne
      have hnot : ¬ A.card ≤ 2 := fun hle => hsmall ⟨A, hA, hpos, hle⟩
      omega

end TCS500.Frankl

open Lean

run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for decl in #[``TCS500.Frankl.card_iff_reference, ``TCS500.Frankl.of_small_member,
      ``TCS500.Frankl.card_iff_large_members] do
    for ax in ← collectAxioms decl do
      unless allowed.contains ax do
        throwError "{decl} depends on unexpected axiom {ax}"

#print axioms TCS500.Frankl.card_iff_reference
#print axioms TCS500.Frankl.of_small_member
#print axioms TCS500.Frankl.card_iff_large_members
