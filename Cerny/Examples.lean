import Cerny.Statement

namespace TCS500.Cerny.Examples

/-- In every one-state automaton, the empty word meets the zero bound. -/
theorem singleState {Symbol : Type} (step : Fin 1 → Symbol → Fin 1) :
    ResetWithin step 0 := by
  refine ⟨[], Nat.le_refl 0, 0, ?_⟩
  intro q
  exact Subsingleton.elim q 0

/-- The first letter rotates three states. The second sends state 2 to 0. -/
def threeState (q : Fin 3) (letter : Fin 2) : Fin 3 :=
  if letter = 0 then q + 1 else if q = 2 then 0 else q

theorem threeStateResetsInFour : ResetWithin threeState 4 := by
  refine ⟨[1, 0, 0, 1], by decide, 0, ?_⟩
  decide

/-- The four-letter witness meets the Černý bound exactly on this example. -/
theorem threeStateCannotResetInThree : ¬ ResetWithin threeState 3 := by
  have allZero : ¬ IsResetWord threeState [] := by unfold IsResetWord; decide
  have allOne : ∀ a, ¬ IsResetWord threeState [a] := by unfold IsResetWord; decide
  have allTwo : ∀ a b, ¬ IsResetWord threeState [a, b] := by unfold IsResetWord; decide
  have allThree : ∀ a b c, ¬ IsResetWord threeState [a, b, c] := by unfold IsResetWord; decide
  rintro ⟨word, lengthBound, reset⟩
  cases word with
  | nil => exact allZero reset
  | cons a tail =>
    cases tail with
    | nil => exact allOne a reset
    | cons b tail =>
      cases tail with
      | nil => exact allTwo a b reset
      | cons c tail =>
        cases tail with
        | nil => exact allThree a b c reset
        | cons d tail => simp at lengthBound

end TCS500.Cerny.Examples
