import KomlosProof
import Lean.Util.CollectAxioms

open Lean

run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for decl in #[``Komlos.komlos, ``TCS500.Komlos.solution] do
    let axioms ← collectAxioms decl
    for ax in axioms do
      unless allowed.contains ax do
        throwError "{decl} depends on unexpected axiom {ax}"

#print axioms Komlos.komlos
#print axioms TCS500.Komlos.solution
