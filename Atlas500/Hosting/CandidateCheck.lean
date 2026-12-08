import Lean

/-! Read-only reflection for an answer admitted before its proof. The renderer
appends one command referencing names from an already compiled staging project. -/
namespace TCS500.Hosting
open Lean Meta Elab Command
set_option pp.fullNames true

private def dependencies (start : Name) (forbidden : Array Name) :
    MetaM Unit := do
  let mut visited : Std.HashSet Name := {}
  let mut todo := #[start]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    unless visited.contains n do
      visited := visited.insert n
      if forbidden.contains n then throwError "The candidate depends on the reserved benchmark declaration {n}"
      let info ← getConstInfo n
      if info.isUnsafe || info.isPartial then
        throwError "The candidate depends on an unsafe or partial declaration {n}"
      for dep in info.getUsedConstantsAsSet do
        unless visited.contains dep do todo := todo.push dep

def inspect (target : Name) (args reserved : Array Name) (listModules := true) : CommandElabM Unit := do
  liftTermElabM do
    let env ← getEnv
    let rawType := (← getConstInfo target).type
    forallTelescope rawType fun binders _ => do
      let mut signature : Array (String × String) := #[]
      for binder in binders do
        let info ← binder.fvarId!.getDecl
        signature := signature.push (info.userName.toString, (← ppExpr info.type).pretty 2048)
      IO.println ("TCS500-SIGNATURE " ++ (toJson signature).compress)
    let some origin := env.getModuleIdxFor? target | throwError "Unimported checker {target}"
    IO.println ("TCS500-ORIGIN " ++ (toJson (env.header.moduleNames[origin.toNat]!).toString).compress)
    let mut ty := rawType
    let mut axioms : Array (String × Array String) := #[]
    let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
    for name in args do
      let .forallE _ dom body _ ← whnf ty | throwError "The target has fewer answer binders than the submission"
      let value ← mkConstWithFreshMVarLevels name
      let argType ← inferType value
      unless ← isDefEq argType dom do
        throwError "Answer {name} has type {argType}, expected {dom}"
      let info ← getConstInfo name
      unless info.isDefinition || name == ``Bool.true || name == ``Bool.false do
        throwError "Supply a defined candidate, found {name}"
      let deps ← collectAxioms name
      for ax in deps do
        unless allowed.contains ax do throwError "Answer {name} depends on unapproved axiom {ax}"
      dependencies name (reserved.push target)
      axioms := axioms.push (name.toString, (deps.map Name.toString).qsort (· < ·))
      ty := body.instantiate1 value
    unless ← isDefEq ty (.sort .zero) do throwError "The submitted arguments do not leave a closed proposition"
    IO.println ("TCS500-CHECK " ++ (toJson axioms).compress)
    -- Pin the local models and separately installed answer modules, including
    -- helpers imported transitively. Core and Mathlib come from the pinned checkout.
    if listModules then
      for mod in env.header.moduleNames do
        let p ← findOLean mod
        IO.println ("TCS500-MODULE " ++ (toJson (mod.toString,p.toString)).compress)
def inspectProof (target proofName : Name) (args : Array Name) : CommandElabM Unit := do
  liftTermElabM do
    let info ← getConstInfo proofName
    unless info.isTheorem do throwError "Expected a theorem at {proofName}"
    let proposition := mkAppN (← mkConstWithFreshMVarLevels target) (← args.mapM fun n => do let v ← mkConstWithFreshMVarLevels n; pure v)
    unless ← isDefEq info.type proposition do
      throwError "Expected a proof of the positive instantiated goal {proposition}, found {info.type}"
    let deps ← collectAxioms proofName
    for ax in deps do
      unless #[``propext, ``Classical.choice, ``Quot.sound].contains ax do
        throwError "Proof {proofName} depends on unapproved axiom {ax}"
    IO.println ("TCS500-PROOF " ++ (toJson ((deps.map Name.toString).qsort (· < ·))).compress)
end TCS500.Hosting
