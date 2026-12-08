import GroupC.BoundedArithmetic

namespace Atlas500.GroupC.FirstOrderProof

/-- Finite first-order syntax. A function symbol fixes the arity of its argument list. -/
inductive Term (Sig : ℕ → Type) where
  | var (v : ℕ)
  | app {n : ℕ} (f : Sig n) (args : Fin n → Term Sig)

inductive Formula (Sig : ℕ → Type) where
  | eq (s t : Term Sig)
  | le (s t : Term Sig)
  | bot
  | imp (p q : Formula Sig)
  | all (v : ℕ) (p : Formula Sig)

namespace Term
variable {Sig : ℕ → Type}
def occurs (x : ℕ) : Term Sig → Prop
  | .var y => x=y
  | .app _ args => ∃ i, occurs x (args i)
def sub (x : ℕ) (t : Term Sig) : Term Sig → Term Sig
  | .var y => if x=y then t else .var y
  | .app f args => .app f (fun i => sub x t (args i))
end Term

namespace Formula
variable {Sig : ℕ → Type}
def free (x : ℕ) : Formula Sig → Prop
  | .eq a b | .le a b => a.occurs x ∨ b.occurs x
  | .bot => False
  | .imp a b => free x a ∨ free x b
  | .all y p => x≠y ∧ free x p

/-- Substitution is used only with the accompanying capture check. Bound variables
can always be renamed using a fresh natural-number variable. -/
def freeFor (x : ℕ) (t : Term Sig) : Formula Sig → Prop
  | .eq .. | .le .. | .bot => True
  | .imp a b => freeFor x t a ∧ freeFor x t b
  | .all y p => x≠y → (free x p → ¬t.occurs y) ∧ freeFor x t p
def sub (x : ℕ) (t : Term Sig) : Formula Sig → Formula Sig
  | .eq a b => .eq (a.sub x t) (b.sub x t)
  | .le a b => .le (a.sub x t) (b.sub x t)
  | .bot => .bot
  | .imp a b => .imp (sub x t a) (sub x t b)
  | .all y p => .all y (if x=y then p else sub x t p)
end Formula

/-- Classical natural deduction with equality. There is no rule for arbitrary true
sentences, arithmetic validity, or infinitary inference. Theory axioms are closed. -/
inductive Derives {Sig : ℕ → Type} (axiomOf : Formula Sig → Prop) :
    List (Formula Sig) → Formula Sig → Prop
  | ax {Γ p} : axiomOf p → Derives axiomOf Γ p
  | hyp {Γ p} : p ∈ Γ → Derives axiomOf Γ p
  | impI {Γ p q} : Derives axiomOf (p::Γ) q → Derives axiomOf Γ (.imp p q)
  | impE {Γ p q} : Derives axiomOf Γ (.imp p q) → Derives axiomOf Γ p → Derives axiomOf Γ q
  | classical {Γ p} : Derives axiomOf Γ (.imp (.imp p .bot) .bot) → Derives axiomOf Γ p
  | allI {Γ x p} : (∀ q ∈ Γ, ¬q.free x) → Derives axiomOf Γ p → Derives axiomOf Γ (.all x p)
  | allE {Γ x p} (t : Term Sig) : p.freeFor x t → Derives axiomOf Γ (.all x p) →
      Derives axiomOf Γ (p.sub x t)
  | refl {Γ} (t : Term Sig) : Derives axiomOf Γ (.eq t t)
  | eqE {Γ x s t} (p : Formula Sig) : p.freeFor x s → p.freeFor x t →
      Derives axiomOf Γ (.eq s t) → Derives axiomOf Γ (p.sub x s) → Derives axiomOf Γ (p.sub x t)

/-- Binders allocate a fresh variable index. These functions build finite syntax,
then discard the index supply; they are not additional proof rules. -/
abbrev Build (Sig : ℕ → Type) := ℕ → Formula Sig
namespace Build
variable {Sig : ℕ → Type}
def eq (a b : Term Sig) : Build Sig := fun _ => .eq a b
def le (a b : Term Sig) : Build Sig := fun _ => .le a b
def neg (p : Build Sig) : Build Sig := fun n => .imp (p n) .bot
def imp (p q : Build Sig) : Build Sig := fun n => .imp (p n) (q n)
def conj (p q : Build Sig) : Build Sig := neg (imp p (neg q))
def disj (p q : Build Sig) : Build Sig := imp (neg p) q
def iff (p q : Build Sig) : Build Sig := conj (imp p q) (imp q p)
def all (f : Term Sig → Build Sig) : Build Sig := fun n => .all n (f (.var n) (n+1))
def ex (f : Term Sig → Build Sig) : Build Sig := neg (all fun x => neg (f x))
def allArgs : (n : ℕ) → ((Fin n → Term Sig) → Build Sig) → Build Sig
  | 0, f => f Fin.elim0
  | n+1, f => all (fun x => allArgs n (fun xs => f (Fin.cons x xs)))
def andList (fs : List (Build Sig)) : Build Sig := fs.foldr conj (fun _ => .imp .bot .bot)
end Build
end Atlas500.GroupC.FirstOrderProof
