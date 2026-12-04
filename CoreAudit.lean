import Cerny.Examples
import MachineChecks
import WidthBridge
import ChargedStream
import Lean.Util.CollectAxioms
import Lean.Elab.Command

open Lean

/-! A clean build also compiles the finite machine examples in MachineChecks. -/
run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for decl in #[``TCS500.Cerny.Statement,
      ``TCS500.Cerny.Examples.singleState, ``TCS500.Cerny.Examples.threeStateResetsInFour,
      ``TCS500.Cerny.Examples.threeStateCannotResetInThree, ``TCS500.ThreeSum.RAM.Statement,
      ``TCS500.ThreeSum.padded_correct, ``TCS500.ThreeSum.run_upstream,
      ``TCS500.ThreeSum.RAM.Checks.loopConsumesFuel, ``TCS500.ThreeSum.RAM.run_from_native_width,
      ``TCS500.ThreeSum.Adopted.published_type, ``TCS500.ThreeSum.Adopted.ofPublished,
      ``TCS500.ThreeSum.Adopted.encodedOfPublished, ``TCS500.ThreeSum.ChargedStream.probe_from,
      ``TCS500.ThreeSum.ChargedStream.encode_spec,
      ``TCS500.ThreeSum.ChargedStream.countWord_correct, ``TCS500.ThreeSum.ChargedStream.ofPublished] do
    let axioms ← collectAxioms decl
    for ax in axioms do
      unless allowed.contains ax do
        throwError "{decl} depends on unexpected axiom {ax}"
    logInfo m!"{decl}: {axioms}"
