import Pilot

/-! A proposed one-list version of TCS-0557 on the Big O Speedrun word RAM.
Each instruction, including preprocessing and halting, counts toward the bound. -/
namespace TCS500.ThreeSum.Adopted

/-- Does deterministic integer 3SUM on the published machine admit one
positive saving independent of the polynomial-universe exponent? -/
def Statement : Prop :=
  ∃ ε : Rat, 0 < ε ∧ ε < 1 ∧ EndStatement.ThreeSum.SolvedInTime (2 - ε)

/-- The exact type of the proved Prove2Me theorem. The source machine starts
with the unmodified input array and its length. -/
abbrev PublishedBound : Prop := EndStatement.ThreeSum.SolvedInTime 1.9992

theorem published_type : PublishedBound = EndStatement.Theorem_22_3SUM := rfl

theorem ofPublished (proof : PublishedBound) : Statement := by
  refine ⟨1 / 1250, by decide +kernel, by decide +kernel, ?_⟩
  rw [show (2 - 1 / 1250 : Rat) = 1.9992 by decide +kernel]
  exact proof

/-- A separate corollary for the representation in which the padded, tagged
three-list array is already in memory. Cost starts at the first instruction. -/
def EncodedThreeListBound : Prop :=
  ∀ B : Nat, ∃ (P : List EndStatement.Instr) (b K : Nat) (T : Nat → Nat),
    ∀ (n : Nat) (x : Instance), 2 ≤ n → x.lengthBound n → x.magnitudeBound (n ^ B) →
      let xs := padded n x
      let N := xs.length
      T N ^ 1250 ≤ K * n ^ 2499 ∧
        ∀ W ≥ b * (Nat.log2 N + 1), ∃ verdict memory,
          EndStatement.exec P (T N) 0 (EndStatement.loadWords W ((N : Int) :: xs)) =
            some (verdict, memory) ∧ (verdict = true ↔ x.yes)

theorem encodedOfPublished (proof : PublishedBound) : EncodedThreeListBound := by
  intro B
  simpa only [show (1.9992 : Rat).den = 1250 by decide +kernel,
    show (1.9992 : Rat).num.toNat = 2499 by decide +kernel] using run_upstream proof B

end TCS500.ThreeSum.Adopted
