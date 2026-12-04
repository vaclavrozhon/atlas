import AlignedSAT
import Lean.Elab.Command
import Lean.Util.CollectAxioms

open Lean

run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for name in #[``TCS500.SAT.RawETH, ``TCS500.SAT.RawSETH, ``TCS500.SAT.eraseCopies,
      ``TCS500.SAT.normalizeValid, ``TCS500.SAT.alignedETHNo, ``TCS500.SAT.alignedSETHNo,
      ``TCS500.SAT.randomizedRateZero] do
    let axs ← collectAxioms name
    for ax in axs do
      unless allowed.contains ax do throwError "{name} uses {ax}"
    logInfo m!"{name}: {axs}"
