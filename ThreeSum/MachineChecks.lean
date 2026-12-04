import Card

namespace TCS500.ThreeSum.RAM.Checks

private def small : Instance := ⟨[-5], [8], [3]⟩

example : width 2 1 = 7 ∧ width 3 1 = 8 := by decide
example : small.yes := ⟨-5, by decide, 8, by decide, 3, by decide, by decide⟩
example : (initial 7 small).mem 3 = BitVec.ofInt 7 (-5) ∧
    (initial 7 small).mem 6 = 0 := by decide
example : Bin.eval .mul (15 : BitVec 4) 2 = 14 ∧
    Bin.eval .shr (15 : BitVec 4) 4 = 0 ∧ Bin.eval .rem (7 : BitVec 4) 0 = 0 := by decide

/-- With w=1, the zero word takes the short branch (three instructions).
The one word takes an extra jump (four instructions). Both branches accept. -/
def coin : Program := [.random 0, .ifEq 0 1 3, .jump 3, .halt true]

example : cappedMean coin 4 (initial 1 small) = (7/2 : Rat) := by
  simp only [cappedMean, coin, step, initial, small, List.getElem?_cons_zero, List.getElem?_cons_succ]
  decide +kernel
example : correctThrough True coin 4 (initial 1 small) := by
  simp [correctThrough, coin, step, initial]
  intro word
  rcases BitVec.eq_zero_or_eq_one word with rfl | rfl <;> exact rfl

/-- Divergence consumes every available step of any finite observation. -/
theorem loopConsumesFuel {w : Nat} (s : State w) (t : Nat) :
    cappedMean [] t s = (t : Rat) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    simp only [cappedMean, step, List.getElem?_nil]
    rw [ih]
    rw [Rat.natCast_add, Rat.add_comm]
    rfl

end TCS500.ThreeSum.RAM.Checks
