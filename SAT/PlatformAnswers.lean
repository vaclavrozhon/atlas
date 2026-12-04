import Definitions.Def_KSatFreeCodeStatement
import Theorems.Thm_SatFree_allZero

/-! Two positive proof targets for the negative answers in the adopted SAT model.
Prove2Me checks one target at a time. Each proof uses the accepted SatFree.allZero. -/
namespace TCS500.SAT.Platform

theorem ethAnswer : ¬ (0 < SatFree.s 3) := by
  rw [SatFree.allZero.1 3 (by decide)]
  exact lt_irrefl _

theorem sethAnswer : ¬ SatFree.SETH :=
  SatFree.allZero.2.2.2

end TCS500.SAT.Platform
