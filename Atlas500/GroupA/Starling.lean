import GroupA.Computation
import Mathlib.Logic.Relation

/-! TCS-0913. The word problem for closed terms built only from S and application.
The rule is Barendregt's RTA problem 97: https://www.cs.tau.ac.il/~nachum/rtaloop/problems/97.html. -/
namespace AtlasA.Starling

inductive Term where
  | s
  | app (left right : Term)
  deriving DecidableEq, Repr

open Term

/-- One forward rewrite, including occurrences in either child of an application. -/
inductive Step : Term → Term → Prop where
  | contract (x y z : Term) : Step (app (app (app s x) y) z) (app (app x z) (app y z))
  | left {x y : Term} (h : Step x y) (z : Term) : Step (app x z) (app y z)
  | right (x : Term) {y z : Term} (h : Step y z) : Step (app x y) (app x z)

abbrev Convertible := Relation.EqvGen Step

def Term.code : Term → Bits
  | s => [false]
  | app x y => true :: x.code ++ y.code

/-- Each tree is self-delimiting. A single zero separates the two prefix codes. -/
def pairCode (x y : Term) : Bits := x.code ++ [false] ++ y.code

private def readTag : Bool → Option (List Term) → Option (List Term)
  | false, some ts => some (s :: ts)
  | true, some (x :: y :: ts) => some (app x y :: ts)
  | _, _ => none

/-- Reading right to left leaves one parsed subtree on the stack per complete tree. -/
private theorem read_code (x : Term) (ts : List Term) :
    x.code.foldr readTag (some ts) = some (x :: ts) := by
  induction x generalizing ts with
  | s => rfl
  | app x y ihx ihy => simp [Term.code, List.foldr_append, ihx, ihy, readTag]

def decodePair (w : Bits) : Option (Term × Term) :=
  match w.foldr readTag (some []) with
  | some [x, s, y] => some (x, y)
  | _ => none

theorem decode_pairCode (x y : Term) : decodePair (pairCode x y) = some (x, y) := by
  simp [decodePair, pairCode, List.foldr_append, read_code, readTag]

private theorem readTag_sound {b : Bool} {before after : List Term}
    (h : readTag b (some before) = some after) :
    after.flatMap Term.code = b :: before.flatMap Term.code := by
  cases b with
  | false => cases h; rfl
  | true =>
    cases before with
    | nil => cases h
    | cons x ts =>
      cases ts with
      | nil => cases h
      | cons y ts =>
        cases h
        simp [Term.code, List.append_assoc]

private theorem read_sound {w : Bits} {ts : List Term}
    (h : w.foldr readTag (some []) = some ts) : ts.flatMap Term.code = w := by
  induction w generalizing ts with
  | nil => cases h; rfl
  | cons b bs ih =>
    cases hw : bs.foldr readTag (some []) with
    | none => cases b <;> simp [List.foldr, hw, readTag] at h
    | some stack =>
      have ht : readTag b (some stack) = some ts := by simpa [List.foldr, hw] using h
      rw [readTag_sound ht, ih hw]

theorem decodePair_eq_some_iff {w : Bits} {x y : Term} :
    decodePair w = some (x, y) ↔ w = pairCode x y := by
  constructor
  · intro h
    unfold decodePair at h
    split at h
    next u v stackEq =>
      cases h
      simpa [pairCode, Term.code, List.append_assoc] using (read_sound stackEq).symm
    next => contradiction
  · rintro rfl
    exact decode_pairCode x y

/-- One deterministic, total Turing machine must decide the language. Inputs
without a valid pair encoding lie outside it and receive a negative answer. -/
def TCS0913 : Prop := Recursive fun w => ∃ x y, w = pairCode x y ∧ Convertible x y

private theorem step_preserves_atom {x y : Term} (h : Step x y) : x = s ↔ y = s := by
  cases h <;> simp

theorem convertible_atom_iff (t : Term) : Convertible s t ↔ t = s := by
  constructor
  · intro h
    have preserves {x y : Term} (e : Convertible x y) : x = s ↔ y = s := by
      induction e with
      | rel _ _ h => exact step_preserves_atom h
      | refl => rfl
      | symm _ _ _ ih => exact ih.symm
      | trans _ _ _ _ _ ih₁ ih₂ => exact ih₁.trans ih₂
    exact (preserves h).mp rfl
  · rintro rfl
    exact .refl s

theorem backward_under_application (w x y z : Term) :
    Convertible (app w (app (app x z) (app y z))) (app w (app (app (app s x) y) z)) :=
  .symm _ _ (.rel _ _ (.right w (.contract x y z)))

example : ¬ Convertible s (app s s) := by simp [convertible_atom_iff]


section Confluence
open Relation

/-- Parallel contraction may simultaneously reduce all three arguments of a redex. -/
private inductive Parallel : Term → Term → Prop where
  | atom : Parallel s s
  | app {a b a' b'} : Parallel a a' → Parallel b b' → Parallel (.app a b) (.app a' b')
  | contract {x y z x' y' z'} : Parallel x x' → Parallel y y' → Parallel z z' →
      Parallel (app (app (app s x) y) z) (app (app x' z') (app y' z'))

private def develop : Term → Term
  | s => s
  | app (app (app s x) y) z => app (app (develop x) (develop z)) (app (develop y) (develop z))
  | app x y => app (develop x) (develop y)

private theorem unsaturated {x y u} (h : Parallel (app (app s x) y) u) :
    ∃ x' y', u = app (app s x') y' ∧ Parallel x x' ∧ Parallel y y' := by
  cases h with
  | app hxy hy =>
    cases hxy with
    | app hs hx => cases hs; exact ⟨_, _, rfl, hx, hy⟩

private theorem Parallel.develop_app {f f' z z'} (h : Parallel f f') (hf : Parallel f' (develop f))
    (hz : Parallel z' (develop z)) : Parallel (Term.app f' z') (develop (Term.app f z)) := by
  cases f with
  | s => exact .app hf hz
  | app t y =>
    cases t with
    | s => exact .app hf hz
    | app head x =>
      cases head with
      | app => exact .app hf hz
      | s =>
        obtain ⟨x', y', rfl, _, _⟩ := unsaturated h
        obtain ⟨x'', y'', e, hx, hy⟩ := unsaturated hf
        change Term.app (Term.app s (develop x)) (develop y) = Term.app (Term.app s x'') y'' at e
        cases e
        exact .contract hx hy hz

private theorem Parallel.to_develop {u v} (h : Parallel u v) : Parallel v (develop u) := by
  induction h with
  | atom => exact .atom
  | app hf _ ihf ihz => exact hf.develop_app ihf ihz
  | contract _ _ _ ihx ihy ihz => exact .app (.app ihx ihz) (.app ihy ihz)

private theorem Parallel.rfl (x : Term) : Parallel x x := by
  induction x with
  | s => exact .atom
  | app _ _ h₁ h₂ => exact .app h₁ h₂

private theorem Step.parallel {a b} (h : Step a b) : Parallel a b := by
  induction h with
  | contract x y z => exact .contract (.rfl x) (.rfl y) (.rfl z)
  | left _ z ih => exact .app ih (.rfl z)
  | right x _ ih => exact .app (.rfl x) ih

private theorem applySteps {a b a' b'} (ha : ReflTransGen Step a a') (hb : ReflTransGen Step b b') :
    ReflTransGen Step (app a b) (app a' b') :=
  (ha.lift (fun x => app x b) (fun _ _ h => .left h b)).trans
    (hb.lift (app a') (fun _ _ h => .right a' h))

private theorem Parallel.steps {u v} (h : Parallel u v) : ReflTransGen Step u v := by
  induction h with
  | atom => exact .refl
  | app _ _ ha hb => exact applySteps ha hb
  | contract _ _ _ hx hy hz =>
    exact ((ReflTransGen.single (.contract _ _ _))).trans (applySteps (applySteps hx hz) (applySteps hy hz))

private theorem parallelSteps_iff {a b} : ReflTransGen Parallel a b ↔ ReflTransGen Step a b := by
  constructor
  · intro h
    induction h with
    | refl => exact .refl
    | tail _ ht ih => exact ih.trans ht.steps
  · exact ReflTransGen.mono fun _ _ h => h.parallel

/-- Convertibility holds exactly when the terms have a common finite forward reduct,
even when neither term has a normal form. This implication imposes no bound on the search. -/
theorem convertible_iff_common_reduct {x y : Term} :
    Convertible x y ↔ ∃ z, ReflTransGen Step x z ∧ ReflTransGen Step y z := by
  have common := equivalence_join_reflTransGen (r := Parallel)
    (fun a _ _ hab hac => ⟨develop a, .single hab.to_develop, .single hac.to_develop⟩)
  constructor
  · intro h
    have hp : Join (ReflTransGen Parallel) x y := by
      induction h with
      | rel a b h => exact ⟨b, .single h.parallel, .refl⟩
      | refl a => exact common.refl a
      | symm _ _ _ ih => exact common.symm ih
      | trans _ _ _ _ _ h₁ h₂ => exact common.trans h₁ h₂
    obtain ⟨z, hx, hy⟩ := hp
    exact ⟨z, parallelSteps_iff.mp hx, parallelSteps_iff.mp hy⟩
  · rintro ⟨z, hx, hy⟩
    have convert {a b} (h : ReflTransGen Step a b) : Convertible a b := by
      induction h with
      | refl => exact .refl _
      | tail _ ht ih => exact .trans _ _ _ ih (.rel _ _ ht)
    exact .trans x z y (convert hx) (.symm y z (convert hy))

end Confluence
end AtlasA.Starling
