import AlignedSAT
import FromPrinted.FreeCode
import Lean.Elab.Command
import Lean.Util.CollectAxioms

namespace TCS500.SAT

theorem refuteAlignedETH : ¬ AlignedETH := alignedETHNo FromPrinted.FreeCode.allZero

theorem refuteAlignedSETH : ¬ AlignedSETH := alignedSETHNo FromPrinted.FreeCode.allZero

theorem randomizedZero (q : Nat) (hq : 3 ≤ q) : SatFree.sRand (1/3 : ℝ) q = 0 :=
  randomizedRateZero FromPrinted.FreeCode.allZeroRandomized q hq

end TCS500.SAT

open Lean in
run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for name in #[``TCS500.SAT.refuteAlignedETH, ``TCS500.SAT.refuteAlignedSETH,
      ``TCS500.SAT.randomizedZero] do
    let axs ← collectAxioms name
    for ax in axs do
      unless allowed.contains ax do throwError "{name} uses {ax}"
    logInfo m!"{name}: {axs}"
