import GroupC.BoundedArithmetic

namespace Atlas500.GroupC
namespace PV
/-! Finite syntax for Jeřábek's presentation. Symbol and term arities are
intrinsic; in particular, a bounded-recursion symbol is its construction tree.
Models are arbitrary first-order structures and can have nonstandard numbers. -/
mutual
  inductive Sym : ℕ → Type where
    | zero : Sym 0 | succ : Sym 1 | add : Sym 2 | mul : Sym 2
    | len : Sym 1 | shift : Sym 2 | smash : Sym 2
    | named {n} (t : Term n) : Sym n
    | recB {n} (g : Sym n) (h₀ h₁ : Sym (n+2)) (b : Sym (n+1)) : Sym (n+1)
  inductive Term : ℕ → Type where
    | var {n} (i : Fin n) : Term n
    | app {n k} (f : Sym k) (args : Args n k) : Term n
  inductive Args : ℕ → ℕ → Type where
    | nil {n} : Args n 0
    | cons {n k} (t : Term n) (ts : Args n k) : Args n (k+1)
end
def primitive {n} : Sym n → Bool
  | .named _ | .recB .. => false
  | _ => true
mutual
  def Term.base {n} : Term n → Bool
    | .var _ => true | .app s v => primitive s && v.base
  def Args.base {n k} : Args n k → Bool
    | .nil => true | .cons h t => h.base && t.base
end
structure Model (A : Type) where
  interp : {k : ℕ} → Sym k → (Fin k → A) → A
  le : A → A → Prop
mutual
  def Term.eval {A n} (M : Model A) (v : Fin n → A) : Term n → A
    | .var i => v i | .app s a => M.interp s (a.eval M v)
  def Args.eval {A n k} (M : Model A) (v : Fin n → A) : Args n k → Fin k → A
    | .nil => Fin.elim0 | .cons t ts => Fin.cons (t.eval M v) (ts.eval M v)
end
def Model.z {A} (M : Model A) := M.interp .zero Fin.elim0
def Model.s {A} (M : Model A) (x : A) := M.interp .succ (fun _ => x)
def Model.l {A} (M : Model A) (x : A) := M.interp .len (fun _ => x)
def Model.op {A} (M : Model A) (f : Sym 2) (x y : A) := M.interp f (Fin.cons x (fun _ => y))
inductive Form : ℕ → Type where
  | atom {n} (le : Bool) (u v : Term n) : Form n
  | neg {n} (f : Form n) : Form n
  | conj {n} (f g : Form n) : Form n
  | sharpEx {n} (b : Term n) (f : Form (n+1)) : Form n
def Form.base {n} : Form n → Bool
  | .atom _ u v => u.base && v.base | .neg f => f.base | .conj f g => f.base && g.base
  | .sharpEx b f => b.base && f.base
def Form.qfree {n} : Form n → Bool
  | .atom .. => true | .neg f => f.qfree | .conj f g => f.qfree && g.qfree | .sharpEx .. => false
def Form.holds {A n} (M : Model A) (v : Fin n → A) : Form n → Prop
  | .atom b u t => if b then M.le (u.eval M v) (t.eval M v) else u.eval M v=t.eval M v
  | .neg f => ¬f.holds M v | .conj f g => f.holds M v ∧ g.holds M v
  | .sharpEx b f => ∃ y, M.le y (M.l (b.eval M v)) ∧ f.holds M (Fin.cons y v)
def lt {A} (M : Model A) (x y : A) := M.le x y ∧ x≠y

def theory {A} (M : Model A) : Prop :=
  let z := M.z; let o := M.s z; let two := M.s o; let add := M.op .add; let mul := M.op .mul
  let shift := M.op .shift; let sm := M.op .smash; let half x := shift x o; let dbl x := mul two x
  (∀ x y, add x z=x ∧ add x (M.s y)=M.s (add x y) ∧ mul x z=z ∧ mul x (M.s y)=add (mul x y) x ∧
    M.le z x ∧ (M.le (M.s y) x ↔ lt M y x) ∧ shift x z=x ∧
    (shift x y=dbl (shift x (M.s y)) ∨ shift x y=M.s (dbl (shift x (M.s y)))) ∧
    M.l z=z ∧ (x≠z → M.l x=M.s (M.l (half x))) ∧ sm z o=o ∧
    (x≠z → sm x o=dbl (sm (half x) o) ∧ sm y x=mul (sm y o) (sm y (half x)))) ∧
  (∀ n (f : Form (n+1)) (v : Fin n → A), f.base=true → f.holds M (Fin.cons z v) →
    (∀ x, f.holds M (Fin.cons x v) → f.holds M (Fin.cons (M.s x) v)) → ∀ x, f.holds M (Fin.cons x v)) ∧
  (∀ n (t : Term n) (v : Fin n → A), M.interp (.named t) v=t.eval M v) ∧
  (∀ n (g : Sym n) (h₀ h₁ : Sym (n+2)) (b : Sym (n+1)) (v : Fin n → A) (y : A),
    let R (u : A) := M.interp (.recB g h₀ h₁ b) (Fin.snoc v u)
    let bound (u : A) := M.interp b (Fin.snoc v u)
    let step (h : Sym (n+2)) := M.interp h (Fin.snoc (Fin.snoc v y) (R y))
    M.le (R y) (bound y) ∧ (M.le (M.interp g v) (bound z) → R z=M.interp g v) ∧
    (y≠z → M.le (step h₀) (bound (dbl y)) → R (dbl y)=step h₀) ∧
    (M.le (step h₁) (bound (M.s (dbl y))) → R (M.s (dbl y))=step h₁)) ∧
  (∀ n (f : Form (n+1)) (v : Fin n → A), f.qfree=true → f.holds M (Fin.cons z v) →
    (∀ x, f.holds M (Fin.cons (half x) v) → f.holds M (Fin.cons x v)) → ∀ x, f.holds M (Fin.cons x v))

/-- This formula is evaluated using the model's interpreted arithmetic at every
step, including all field indices and the numeric truth-table witness. -/
def sat {A} (M : Model A) (F a : A) : Prop :=
  let z := M.z; let o := M.s z; let two := M.s o; let three := M.s two
  let l := M.l F; let add := M.op .add; let mul := M.op .mul; let sh := M.op .shift; let top := M.op .smash o F
  let le := M.le; let less := lt M; let small x := le x l
  let bit x i := sh x i=add (mul two (sh x (M.s i))) o
  ∃ w d m e v, small w ∧ small d ∧ small m ∧ small e ∧ less v top ∧ le two w ∧ le o m ∧
    add w d=l ∧ l=add (add w two) (mul (add o (mul three m)) w) ∧
    (∀ i, small i → less i w → bit F i) ∧ ¬bit F w ∧
    let P := sh top d
    let field (j r : A) := less r P ∧ sh F (add (add w o) (mul j w)) =
      add (mul P (sh F (add (add w o) (mul (add j o) w)))) r
    let recd (i t u v' : A) := field (add o (mul three i)) t ∧
      field (add two (mul three i)) u ∧ field (add three (mul three i)) v'
    let slot (j s i : A) := less j m ∧ ∃ t u v', small t ∧ small u ∧ small v' ∧ recd j t u v' ∧
      ((s=z ∧ (t=o ∨ t=two ∨ t=three) ∧ u=i) ∨ (s=o ∧ (t=two ∨ t=three) ∧ v'=i))
    field z m ∧ (∀ i, small i → less i m → ∃ t u v', small t ∧ small u ∧ small v' ∧ recd i t u v' ∧
      ((t=z ∧ less u m ∧ v'=z) ∨ (t=o ∧ less u i ∧ v'=z) ∨
       ((t=two ∨ t=three) ∧ less u i ∧ less v' i))) ∧
    (∀ i, small i → less i m → (less (M.s i) m → ∃ j s, small j ∧ small s ∧ slot j s i ∧
      ∀ k t, small k → small t → slot k t i → k=j ∧ t=s) ∧
      (M.s i=m → ∀ j s, small j → small s → ¬slot j s i)) ∧
    add e m=l ∧ less a (sh top e) ∧
    (∀ i t u v', small i → less i m → small t → small u → small v' → recd i t u v' →
      (t=z → (bit v i ↔ bit a u)) ∧ (t=o → (bit v i ↔ ¬bit v u)) ∧
      (t=two → (bit v i ↔ bit v u ∧ bit v v')) ∧ (t=three → (bit v i ↔ bit v u ∨ bit v v'))) ∧
    ∃ r, small r ∧ M.s r=m ∧ bit v r
end PV

/-- By classical first-order completeness, nonprovability for a fixed symbol is
equivalent to a model of the whole axiom scheme falsifying the search assertion. -/
def TCS1098 : Prop := ∀ g : PV.Sym 1, ∃ (A : Type) (M : PV.Model A), PV.theory M ∧
  ∃ F a, PV.sat M F a ∧ ¬PV.sat M F (M.interp g (fun _ => F))
end Atlas500.GroupC
