import GroupD.Databases
import GroupD.Information
namespace TCS500.Full.D
open scoped BigOperators Classical
noncomputable section
def jointEntropy {n d} (p : (Fin n → Fin d) → ℝ) (S : Finset (Fin n)) :=
  ∑ z : (S → Fin d),
    let mass := ∑ x, if (fun i : S => x i.val) = z then p x else 0;
    -(mass * lg mass)
def almostEntropic {n} (h : Finset (Fin n) → ℝ) := ∀ ε : ℝ, 0<ε → ∃ (d : Nat) (p : (Fin n → Fin d) → ℝ),
  0<d ∧ law p ∧ ∀ S, |h S-jointEntropy p S|<ε
abbrev DegreeConstraint (n : Nat) := Finset (Fin n) × Finset (Fin n) × ℚ
def entropicBound := ∃ M : Machine, ∀ n : Nat, 1≤n → ∀ cs : List (DegreeConstraint n),
  (∀ a ∈ cs, a.1⊆a.2.1 ∧ 0≤a.2.2) → ∀ m : Nat,
  let mask := fun (S : Finset (Fin n)) => List.ofFn (fun i => decide (i ∈ S))
  let x := unary n ++ unary cs.length ++ cs.flatMap (fun (a,b,q) => mask a ++ mask b ++ ratCode q) ++ unary m
  let values := {v : ℝ | ∃ h, almostEntropic h ∧ v=h Finset.univ ∧ ∀ a ∈ cs, h a.2.1-h a.1≤(a.2.2:ℝ)}
  ∃ t out, detRun M x t=some (true,out) ∧
    (if BddAbove values then ∃ q : ℚ, out=true::ratCode q ∧ |(q:ℝ)-sSup values|≤(1/2:ℝ)^m else out=[false])

structure TGD (σ : Sig) where
  u : Nat
  e : Nat
  premise : List (Atom σ (Fin u))
  conclusion : List (Atom σ (Fin u ⊕ Fin e))
  guardedVars : used premise
  nonempty : premise≠[] ∧ conclusion≠[]
def TGD.eval {σ U} (r : TGD σ) (db : Rel σ U) := ∀ a : Fin r.u → U, (∀ z ∈ r.premise, holds db a z) →
  ∃ b : Fin r.e → U, ∀ z ∈ r.conclusion, holds db (Sum.elim a b) z
structure OpenQuery (σ : Sig) (u : Nat) where
  e : Nat
  body : List (Atom σ (Fin u ⊕ Fin e))
  ne : body≠[]
  safe : ∀ i : Fin u, ∃ a ∈ body, ∃ j, a.arguments j=Sum.inl i
def OpenQuery.eval {σ u U} (q : OpenQuery σ u) (db : Rel σ U) (a : Fin u → U) :=
  ∃ b : Fin q.e → U, ∀ z ∈ q.body, holds db (Sum.elim a b) z
def active {σ} (I : Instance σ) := ∀ v : Fin I.n, ∃ i t, I.interp i t ∧ ∃ j, t j=v
def entailsQ {σ u} (rs : List (TGD σ)) (I : Instance σ) (q : OpenQuery σ u) (a : Fin u → Fin I.n) (finiteOnly : Bool) :=
  ∀ (U : Type) (db : Rel σ U) (embed : Fin I.n → U), Nonempty U → (finiteOnly=true → Finite U) →
  Function.Injective embed → preserves I.interp db embed → (∀ r ∈ rs, r.eval db) → q.eval db (embed ∘ a)
def bddFC := ∀ σ : Sig, ∀ rs : List (TGD σ),
  (∀ u (q : OpenQuery σ u), ∃ qs : List (OpenQuery σ u), ∀ I : Instance σ, active I → ∀ a,
    entailsQ rs I q a false ↔ ∃ p ∈ qs, p.eval I.interp a) →
  ∀ I : Instance σ, active I → ∀ q : OpenQuery σ 0, ∀ a, entailsQ rs I q a false ↔ entailsQ rs I q a true
end
end TCS500.Full.D
