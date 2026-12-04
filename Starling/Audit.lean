import Davis
import Lean.Util.CollectAxioms
import Lean.Elab.Command

open Lean

run_cmd do
  let allowed := #[``propext, ``Quot.sound]
  for decl in #[``WordProblem.smallJoin_decides,
      ``WordProblem.Family.family_lower, ``WordProblem.Family.not_smallJoin_max_add,
      ``AtlasA.Starling.Davis.hard_pairs, ``AtlasA.Starling.Davis.no_uniform_additive_join_bound] do
    let axioms ← collectAxioms decl
    for ax in axioms do
      unless allowed.contains ax do
        throwError "{decl} depends on unexpected axiom {ax}"
    logInfo m!"{decl}: {axioms}"
