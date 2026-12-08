import GroupB.Computability
import Lean.Elab.Command

/-! Recover the twelve transitions from a submitted BB(6) witness by definitional
equality. This check uses no code generator or evaluator supplied by the candidate. -/
namespace Atlas500.B.BBWitnessCheck
open Lean Meta Elab Command

def tableDigit (w : BBWitness) (i : Nat) : Nat :=
  let state : Fin 6 := ⟨i / 2 % 6, Nat.mod_lt _ (by decide)⟩
  let t := w.table state (i % 2 != 0)
  4 * (t.2.2.elim 6 Fin.val) + 2 * t.1.toNat + t.2.1.toNat

elab "#check_bb6_table " tbl:term : command => liftTermElabM do
  let w ← Term.elabTermEnsuringType tbl (mkConst ``BBWitness)
  Term.synthesizeSyntheticMVarsNoPostponing
  let w ← instantiateMVars w
  if w.hasMVar || w.hasFVar then throwError "The BB(6) witness must be a closed term."
  let mut rows : Array String := #[]
  for i in [:12] do
    let expr := mkApp2 (mkConst ``tableDigit) w (mkNatLit i)
    let mut found : Option Nat := none
    for j in [:28] do
      if ← withTransparency .all (isDefEq expr (mkNatLit j)) then
        found := some j
        break
    let some j := found | throwError "Transition {i} of the BB(6) table does not reduce to concrete values."
    let next := if j / 4 = 6 then "null" else toString (j / 4)
    rows := rows.push ("[" ++ toString (j / 2 % 2 == 1) ++ "," ++ toString (j % 2 == 1) ++ "," ++ next ++ "]")
  logInfo ("TCS500-BB6 [" ++ String.intercalate "," rows.toList ++ "]")
end Atlas500.B.BBWitnessCheck
