import GroupC.FirstOrderProof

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

namespace Proof
open FirstOrderProof
abbrev T := FirstOrderProof.Term Sym
abbrev F := Build Sym
open Build
local infix:50 " ≐ " => Build.eq
local infix:50 " ≼ " => Build.le
local infixr:40 " ⋏ " => Build.conj
local infixr:35 " ⋎ " => Build.disj
local infixr:32 " ⟶ " => Build.imp
local infix:30 " ⟷ " => Build.iff

def z : T := .app .zero Fin.elim0
def S (x : T) : T := .app .succ (fun _ => x)
def len (x : T) : T := .app .len (fun _ => x)
def op (f : Sym 2) (x y : T) : T := .app f (Fin.cons x (fun _ => y))
def one := S z
def two := S one
def three := S two
def half (x : T) := op .shift x one
def dbl (x : T) := op .mul two x
def lt (x y : T) := (x ≼ y) ⋏ neg (x ≐ y)
local infixl:65 " +ᵖ " => op Sym.add
local infixl:70 " *ᵖ " => op Sym.mul
local infixl:75 " ⋙ " => op Sym.shift
local infixl:75 " ♯ " => op Sym.smash

mutual
  def fromTerm {n} (env : Fin n → T) : PV.Term n → T
    | .var v => env v
    | .app f args => .app f (fromArgs env args)
  def fromArgs {n k} (env : Fin n → T) : PV.Args n k → Fin k → T
    | .nil => Fin.elim0
    | .cons a as => Fin.cons (fromTerm env a) (fromArgs env as)
end

def fromForm {n} (f : PV.Form n) (env : Fin n → T) : F :=
  match f with
  | .atom order s t => if order then fromTerm env s ≼ fromTerm env t else fromTerm env s ≐ fromTerm env t
  | .neg f => neg (fromForm f env)
  | .conj p q => fromForm p env ⋏ fromForm q env
  | .sharpEx t f => ex (fun y => (y ≼ len (fromTerm env t)) ⋏ fromForm f (Fin.cons y env))

def basic : F := all fun x => all fun y => andList [
  x +ᵖ z ≐ x, x +ᵖ S y ≐ S (x +ᵖ y), x *ᵖ z ≐ z, x *ᵖ S y ≐ (x *ᵖ y) +ᵖ x,
  z ≼ x, (S y ≼ x) ⟷ lt y x, x ⋙ z ≐ x,
  (x ⋙ y ≐ dbl (x ⋙ S y)) ⋎ (x ⋙ y ≐ S (dbl (x ⋙ S y))),
  len z ≐ z, neg (x ≐ z) ⟶ (len x ≐ S (len (half x))), z ♯ one ≐ one,
  neg (x ≐ z) ⟶ ((x ♯ one ≐ dbl (half x ♯ one)) ⋏ (y ♯ x ≐ (y ♯ one) *ᵖ (y ♯ half x))) ]

def induction {n} (p : PV.Form (n+1)) (binary : Bool) : F :=
  allArgs n fun xs =>
    let atX := fun x => fromForm p (Fin.cons x xs)
    (atX z ⋏ (all fun x => if binary then atX (half x) ⟶ atX x else atX x ⟶ atX (S x))) ⟶ all atX

def naming {n} (t : PV.Term n) : F := allArgs n fun xs => FirstOrderProof.Term.app (.named t) xs ≐ fromTerm xs t

def recursion {n} (g : Sym n) (h₀ h₁ : Sym (n+2)) (b : Sym (n+1)) : F :=
  allArgs n fun xs => all fun y =>
    let r := fun u => FirstOrderProof.Term.app (.recB g h₀ h₁ b) (Fin.snoc xs u)
    let bound := fun u => FirstOrderProof.Term.app b (Fin.snoc xs u)
    let step := fun h => FirstOrderProof.Term.app h (Fin.snoc (Fin.snoc xs y) (r y))
    andList [ r y ≼ bound y, ((FirstOrderProof.Term.app g xs) ≼ bound z) ⟶ (r z ≐ .app g xs),
      (neg (y ≐ z) ⋏ (step h₀ ≼ bound (dbl y))) ⟶ (r (dbl y) ≐ step h₀),
      (step h₁ ≼ bound (S (dbl y))) ⟶ (r (S (dbl y)) ≐ step h₁) ]

inductive Axiom : FirstOrderProof.Formula Sym → Prop
  | arithmetic : Axiom (basic 0)
  | sharpInd {n} (p : PV.Form (n+1)) : p.base=true → Axiom (induction p false 0)
  | name {n} (t : PV.Term n) : Axiom (naming t 0)
  | recB {n} (g : Sym n) (h₀ h₁ : Sym (n+2)) (b : Sym (n+1)) : Axiom (recursion g h₀ h₁ b 0)
  | polyInd {n} (p : PV.Form (n+1)) : p.qfree=true → Axiom (induction p true 0)

/-- The input-format check and Boolean evaluation form an object-language formula.
All field variables have the published sharp bound len(F); the numeric truth table
has its own bound. Arithmetic here builds terms, including on nonstandard inputs. -/
def sat (input a : T) : F :=
  let l := len input
  let top := one ♯ input
  let bit := fun x i => (x ⋙ i) ≐ (dbl (x ⋙ S i) +ᵖ one)
  let someSmall := fun (p : T → F) => ex (fun v => (v ≼ l) ⋏ p v)
  let allSmall := fun (p : T → F) => all (fun v => (v ≼ l) ⟶ p v)
  someSmall fun w => someSmall fun d => someSmall fun m => someSmall fun e => ex fun v =>
    let P := top ⋙ d
    let high := fun j => input ⋙ (w +ᵖ one +ᵖ (j *ᵖ w))
    let field := fun j r => lt r P ⋏ (high j ≐ (P *ᵖ high (j +ᵖ one)) +ᵖ r)
    let record := fun i tag u v' => field (one +ᵖ (three *ᵖ i)) tag ⋏ field (two +ᵖ (three *ᵖ i)) u ⋏
      field (three +ᵖ (three *ᵖ i)) v'
    let slot := fun j s i => lt j m ⋏ (someSmall fun t => someSmall fun u => someSmall fun v' =>
      record j t u v' ⋏ (((s ≐ z) ⋏ ((t ≐ one) ⋎ (t ≐ two) ⋎ (t ≐ three)) ⋏ (u ≐ i)) ⋎
                         ((s ≐ one) ⋏ ((t ≐ two) ⋎ (t ≐ three)) ⋏ (v' ≐ i))))
    andList [ lt v top, two ≼ w, one ≼ m, w +ᵖ d ≐ l, l ≐ (w +ᵖ two) +ᵖ ((one +ᵖ (three *ᵖ m)) *ᵖ w),
      allSmall (fun i => lt i w ⟶ bit input i), neg (bit input w), field z m,
      allSmall (fun i => lt i m ⟶ someSmall fun t => someSmall fun u => someSmall fun v' =>
        record i t u v' ⋏ (((t ≐ z) ⋏ lt u m ⋏ (v' ≐ z)) ⋎ ((t ≐ one) ⋏ lt u i ⋏ (v' ≐ z)) ⋎
          (((t ≐ two) ⋎ (t ≐ three)) ⋏ lt u i ⋏ lt v' i))),
      allSmall (fun i => lt i m ⟶
        ((lt (S i) m ⟶ someSmall fun j => someSmall fun s => slot j s i ⋏
          allSmall fun k => allSmall fun t => slot k t i ⟶ ((k ≐ j) ⋏ (t ≐ s))) ⋏
         ((S i ≐ m) ⟶ allSmall fun j => allSmall fun s => neg (slot j s i)))),
      e +ᵖ m ≐ l, lt a (top ⋙ e),
      allSmall (fun i => lt i m ⟶ allSmall fun t => allSmall fun u => allSmall fun v' =>
        record i t u v' ⟶ andList [
          (t ≐ z) ⟶ (bit v i ⟷ bit a u), (t ≐ one) ⟶ (bit v i ⟷ neg (bit v u)),
          (t ≐ two) ⟶ (bit v i ⟷ (bit v u ⋏ bit v v')), (t ≐ three) ⟶ (bit v i ⟷ (bit v u ⋎ bit v v')) ]),
      someSmall (fun r => (S r ≐ m) ⋏ bit v r) ]

def search (g : Sym 1) : FirstOrderProof.Formula Sym := (all fun input => all fun a =>
  sat input a ⟶ sat input (.app g (fun _ => input))) 0
end Proof
end PV

def TCS1098 : Prop := ∀ g : PV.Sym 1, ¬ FirstOrderProof.Derives PV.Proof.Axiom [] (PV.Proof.search g)
end Atlas500.GroupC
