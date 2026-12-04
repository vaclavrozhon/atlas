import GroupC.BoundedArithmetic

namespace Atlas500.GroupC
namespace RCA
/-! An extensional Henkin model identifies its set sort with a family of subsets
of its number sort. All arithmetic, sequence lengths, program counters and
computation traces below are interpreted inside that number sort. -/
structure Model (N : Type) where
  z : N
  s : N → N
  add : N → N → N
  mul : N → N → N
  sets : Set (Set N)
def Model.lt {N} (M : Model N) (x y : N) := ∃ t, M.add x (M.s t)=y
def Model.le {N} (M : Model N) (x y : N) := M.lt x y ∨ x=y
def robinson {N} (M : Model N) : Prop := M.sets.Nonempty ∧ ∀ x y,
  M.s x≠M.z ∧ (M.s x=M.s y → x=y) ∧ (x≠M.z → ∃ t, x=M.s t) ∧
  M.add x M.z=x ∧ M.add x (M.s y)=M.s (M.add x y) ∧
  M.mul x M.z=M.z ∧ M.mul x (M.s y)=M.add (M.mul x y) x
inductive Tm where
  | var (i : ℕ) | z | s (a : Tm) | add (a b : Tm) | mul (a b : Tm)
def Tm.val {N} (M : Model N) (v : ℕ → N) : Tm → N
  | .var i => v i | .z => M.z | .s a => M.s (a.val M v)
  | .add a b => M.add (a.val M v) (b.val M v) | .mul a b => M.mul (a.val M v) (b.val M v)
inductive Fm where
  | eq (s t : Tm) | mem (t : Tm) (i : ℕ) | eqSet (i j : ℕ) | neg (a : Fm)
  | conj (a b : Fm) | quant (ex : Bool) (bound : Option Tm) (body : Fm)
def bounded : Fm → Bool
  | .neg a => bounded a | .conj a b => bounded a && bounded b
  | .quant _ (some _) a => bounded a | .quant _ none _ => false | _ => true
inductive Class (ex : Bool) : Fm → Prop
  | base {f} : bounded f=true → Class ex f
  | block {f} : Class ex f → Class ex (.quant ex none f)
def Fm.holds {N} (M : Model N) (S : ℕ → Set N) (v : ℕ → N) : Fm → Prop
  | .eq a b => a.val M v=b.val M v | .mem a i => a.val M v ∈ S i | .eqSet i j => S i=S j
  | .neg a => ¬a.holds M S v | .conj a b => a.holds M S v ∧ b.holds M S v
  | .quant ex b a =>
    let guard x := ∀ t, b=some t → M.le x (t.val M v)
    if ex then ∃ x, guard x ∧ a.holds M S (BA.push x v) else ∀ x, guard x → a.holds M S (BA.push x v)
def rca {N} (M : Model N) : Prop := robinson M ∧ ∀ (S : ℕ → Set N), (∀ i, S i ∈ M.sets) →
  ∀ (v : ℕ → N) (f : Fm), Class true f →
    let F x := f.holds M S (BA.push x v)
    (F M.z → (∀ x, F x → F (M.s x)) → ∀ x, F x) ∧
    (∀ g, Class false g → (∀ x, F x ↔ Fm.holds M S (BA.push x v) g) →
       ∃ Z ∈ M.sets, ∀ x, x ∈ Z ↔ F x)

def pair {N} (M : Model N) (a b p : N) :=
  ∃ u, M.mul (M.s (M.s M.z)) u=M.mul (M.add a b) (M.s (M.add a b)) ∧ p=M.add u b
/-- Gödel's beta representation with the length explicitly paired into the code. -/
def shape {N} (M : Model N) (seq len b c : N) := ∃ v, pair M len v seq ∧ pair M b c v
def lengthIs {N} (M : Model N) (seq len : N) := ∃ b c, shape M seq len b c
def atIndex {N} (M : Model N) (seq i x : N) := ∃ len b c, shape M seq len b c ∧ M.lt i len ∧
  let divisor := M.s (M.mul (M.s i) c)
  M.lt x divisor ∧ ∃ q, b=M.add (M.mul q divisor) x
def entry {N} (M : Model N) (G : Set N) (x y : N) := ∃ p ∈ G, pair M x y p
def finiteSum {N} (M : Model N) (seq r total : N) := ∃ sums, lengthIs M sums (M.s r) ∧
  atIndex M sums M.z M.z ∧ atIndex M sums r total ∧
  ∀ i, M.lt i r → ∃ a b, atIndex M sums i a ∧ atIndex M seq i b ∧ atIndex M sums (M.s i) (M.add a b)
def hindman {N} (M : Model N) : Prop := ∀ k, M.lt M.z k → ∀ G ∈ M.sets,
  (∀ b ∈ G, ∃ x y, M.lt M.z x ∧ M.lt y k ∧ pair M x y b) →
  (∀ x, M.lt M.z x → ∃ y, M.lt y k ∧ entry M G x y ∧ ∀ z, entry M G x z → z=y) →
  ∃ H ∈ M.sets, ∃ color, M.lt color k ∧ (∀ x ∈ H, M.lt M.z x) ∧
  (∀ b, ∃ h ∈ H, M.lt b h) ∧ ∀ seq r, lengthIs M seq r → M.lt M.z r →
    (∀ i, M.lt i r → ∃ h ∈ H, atIndex M seq i h) →
    (∀ i, M.lt (M.s i) r → ∃ a b, atIndex M seq i a ∧ atIndex M seq (M.s i) b ∧ M.lt a b) →
    ∀ total, finiteSum M seq r total → entry M G total color

/-- Oracle register machines form a fixed effective enumeration. An instruction
is (tag, register, zero/yes destination, nonzero/no destination). Tags 0,1,2,3
mean halt, increment/fall through, decrement with zero test, and membership
test. The code pairs a register count with a program sequence. -/
def config {N} (M : Model N) (trace j pc regs k : N) := ∃ conf, atIndex M trace j conf ∧
  pair M pc regs conf ∧ lengthIs M regs k
def instruction {N} (M : Model N) (prog pc tag i u v : N) := ∃ cmd rest dest, atIndex M prog pc cmd ∧
  pair M tag rest cmd ∧ pair M i dest rest ∧ pair M u v dest
def compute {N} (M : Model N) (e input : N) (O : N → Prop) (output : Option N) : Prop :=
  ∃ k prog trace t regs, pair M k prog e ∧ M.lt M.z k ∧ lengthIs M trace (M.s t) ∧
  config M trace M.z M.z regs k ∧ atIndex M regs M.z input ∧
  (∀ i, M.lt M.z i → M.lt i k → atIndex M regs i M.z) ∧
  (∃ pc endRegs i u v, config M trace t pc endRegs k ∧ instruction M prog pc M.z i u v ∧
    ∀ y, output=some y → atIndex M endRegs M.z y) ∧
  ∀ h, M.lt h t → ∃ pc next before after tag i u v x y,
    config M trace h pc before k ∧ config M trace (M.s h) next after k ∧
    instruction M prog pc tag i u v ∧ M.lt i k ∧ atIndex M before i x ∧ atIndex M after i y ∧
    (∀ j, M.lt j k → j≠i → ∃ a, atIndex M before j a ∧ atIndex M after j a) ∧
    ((tag=M.s M.z ∧ y=M.s x ∧ next=M.s pc) ∨
     (tag=M.s (M.s M.z) ∧ ((x=M.z ∧ y=M.z ∧ next=u) ∨ (x=M.s y ∧ next=v))) ∨
     (tag=M.s (M.s (M.s M.z)) ∧ x=y ∧ ((O x ∧ next=u) ∨ (¬O x ∧ next=v))))
def halts {N} (M : Model N) (e : N) (O : N → Prop) := compute M e e O none
def omegaJump {N} (M : Model N) := ∀ X ∈ M.sets, ∃ Y ∈ M.sets,
  (∀ e, entry M Y M.z e ↔ e ∈ X) ∧ ∀ j e, entry M Y (M.s j) e ↔ halts M e (entry M Y j)
end RCA

/-- First-order completeness for the two sorts identifies this Henkin
consequence with existence of the card's finite formal derivation. -/
def TCS6649 : Prop := ∀ (N : Type) (M : RCA.Model N), RCA.rca M → RCA.hindman M → RCA.omegaJump M
end Atlas500.GroupC
