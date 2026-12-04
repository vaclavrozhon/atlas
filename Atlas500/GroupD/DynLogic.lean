import GroupD.Interactive
namespace TCS500.Full.D
noncomputable section
open scoped Classical
inductive DynamicFormula (σ τ : Sig) : Nat → Type where
  | eq {n} (i j : Fin n) : DynamicFormula σ τ n
  | lt {n} (i j : Fin n) : DynamicFormula σ τ n
  | add {n} (i j k : Fin n) : DynamicFormula σ τ n
  | mul {n} (i j k : Fin n) : DynamicFormula σ τ n
  | inp {n} (a : Atom σ (Fin n)) : DynamicFormula σ τ n
  | aux {n} (a : Atom τ (Fin n)) : DynamicFormula σ τ n
  | neg {n} (f : DynamicFormula σ τ n) : DynamicFormula σ τ n
  | both {n} (f g : DynamicFormula σ τ n) : DynamicFormula σ τ n
  | existsVar {n} (f : DynamicFormula σ τ (n+1)) : DynamicFormula σ τ n
def DynamicFormula.eval {σ τ n} (I : Rel σ (Fin n)) (A : Rel τ (Fin n)) :
    {l : Nat} → DynamicFormula σ τ l → (Fin l → Fin n) → Prop
  | _,.eq i j,v => v i=v j
  | _,.lt i j,v => v i<v j
  | _,.add i j k,v => (v i).val+(v j).val=(v k).val
  | _,.mul i j k,v => (v i).val*(v j).val=(v k).val
  | _,.inp a,v => holds I v a | _,.aux a,v => holds A v a
  | _,.neg f,v => ¬f.eval I A v | _,.both f g,v => f.eval I A v ∧ g.eval I A v
  | _,.existsVar f,v => ∃ x, f.eval I A (Fin.cases x v)
abbrev Update (σ : Sig) (n : Nat) := (i : Fin σ.length) × (Bool × Tuple σ i (Fin n))
def replaceTuple {σ n} (I : Rel σ (Fin n)) (e : Update σ n) : Rel σ (Fin n) := fun i t =>
  if h : e.1=i then (if h ▸ e.2.2=t then e.2.1=true else I i t) else I i t
structure FOProgram (σ : Sig) where
  extra : Sig
  init : (i : Fin (0::extra).length) → DynamicFormula σ (0::extra) ((0::extra).get i)
  update : (i : Fin σ.length) → Bool → (j : Fin (0::extra).length) →
    DynamicFormula σ (0::extra) (σ.get i+(0::extra).get j)
def FOProgram.exec {σ n} (p : FOProgram σ) (ops : List (Update σ n)) :=
  let initAux : Rel (0::p.extra) (Fin n) := fun j t => (p.init j).eval (fun _ _ => False) (fun _ _ => False) t
  ops.foldl (fun (s : Rel σ (Fin n) × Rel (0::p.extra) (Fin n)) e =>
      (replaceTuple s.1 e, fun j t => (p.update e.1 e.2.1 j).eval s.1 s.2 (Fin.addCases e.2.2 t)))
    ((fun _ _ => False),initAux)
def dynFO := ∃ (σ : Sig) (P : (n : Nat) → Rel σ (Fin n) → Prop) (L : Lang), inP L ∧
  (∀ (X : Instance σ), 0<X.n → (L X.bits ↔ P X.n X.interp)) ∧
  (∀ n (I : Rel σ (Fin n)) (e : Equiv.Perm (Fin n)), P n I ↔ P n (fun i t => I i (e ∘ t))) ∧
  ¬∃ p : FOProgram σ, ∀ n ≥ 1, ∀ ops : List (Update σ n),
    let s := p.exec ops
    s.2 ⟨0,by simp⟩ Fin.elim0 ↔ P n s.1
end
end TCS500.Full.D
