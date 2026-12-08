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

/-- A deterministic oracle Turing machine has a work tape and a query tape. Both
are semi-infinite binary tapes with blank zero. A tape is represented internally
by its little-endian bit mask, with finite support in the model. Reading, writing
and moving below are arithmetic predicates over the number sort. -/
def powerOfTwo {N} (M : Model N) (i v : N) : Prop :=
  ∃ a, lengthIs M a (M.s i) ∧ atIndex M a M.z (M.s M.z) ∧ atIndex M a i v ∧
    ∀ j, M.lt j i → ∃ x, atIndex M a j x ∧ atIndex M a (M.s j) (M.add x x)

def tapeBit {N} (M : Model N) (tape pos bit : N) : Prop :=
  (bit=M.z ∨ bit=M.s M.z) ∧ ∃ v r q, powerOfTwo M pos v ∧ M.lt r v ∧
    tape=M.add r (M.mul v (M.add (M.add q q) bit))

def writeCell {N} (M : Model N) (tape pos old newBit updated : N) : Prop :=
  (newBit=M.z ∨ newBit=M.s M.z) ∧ ∃ v, powerOfTwo M pos v ∧
    ((old=newBit ∧ tape=updated) ∨ (old=M.z ∧ newBit=M.s M.z ∧ updated=M.add tape v) ∨
     (old=M.s M.z ∧ newBit=M.z ∧ tape=M.add updated v))

def headMove {N} (M : Model N) (pos instruction next : N) : Prop :=
  (instruction=M.z ∧ next=pos) ∨ (instruction=M.s M.z ∧ next=M.s pos) ∨
  (instruction=M.s (M.s M.z) ∧ ((pos=M.z ∧ next=M.z) ∨ pos=M.s next))

def five {N} (M : Model N) (code a b c d e : N) : Prop :=
  ∃ v w x, pair M a v code ∧ pair M b w v ∧ pair M c x w ∧ pair M d e x

def configuration {N} (M : Model N) (trace time pc work wpos query qpos : N) :=
  ∃ c, atIndex M trace time c ∧ five M c pc work wpos query qpos

/-- A sequence indexed by 4⋅state + 2⋅work-bit + query-bit. Each entry pairs
a tag with its payload: halt, write/move/jump, or oracle-branch on the current
query tape. Ill-formed instructions have no transition. This is one fixed
enumeration; no unbounded oracle or external interpretation of a trace is used. -/
def instruction {N} (M : Model N) (prog pc workBit queryBit tag payload : N) :=
  let two := M.s (M.s M.z)
  ∃ ins, atIndex M prog (M.add (M.add (M.mul (M.mul two two) pc) (M.mul two workBit)) queryBit) ins ∧
    pair M tag payload ins

def compute {N} (M : Model N) (e input : N) (O : N → Prop) (output : Option N) : Prop :=
  ∃ trace t, lengthIs M trace (M.s t) ∧ configuration M trace M.z M.z input M.z M.z M.z ∧
  (∃ pc w i q j a b payload, configuration M trace t pc w i q j ∧
    tapeBit M w i a ∧ tapeBit M q j b ∧ instruction M e pc a b M.z payload ∧
    ∀ v, output=some v → w=v) ∧
  ∀ h, M.lt h t → ∃ pc w i q j pc' w' i' q' j' a b tag payload,
    configuration M trace h pc w i q j ∧ configuration M trace (M.s h) pc' w' i' q' j' ∧
    tapeBit M w i a ∧ tapeBit M q j b ∧ instruction M e pc a b tag payload ∧
    ((tag=M.s M.z ∧ ∃ wa wb da db, five M payload pc' wa wb da db ∧
       writeCell M w i a wa w' ∧ writeCell M q j b wb q' ∧ headMove M i da i' ∧ headMove M j db j') ∨
     (tag=M.s (M.s M.z) ∧ w'=w ∧ i'=i ∧ q'=q ∧ j'=j ∧
       ∃ yes no, pair M yes no payload ∧ ((O q ∧ pc'=yes) ∨ (¬O q ∧ pc'=no))))

def halts {N} (M : Model N) (e : N) (O : N → Prop) := compute M e e O none

def omegaJump {N} (M : Model N) := ∀ X ∈ M.sets, ∃ Y ∈ M.sets,
  (∀ e, entry M Y M.z e ↔ e ∈ X) ∧ ∀ j e, entry M Y (M.s j) e ↔ halts M e (entry M Y j)
end RCA

/-- First-order completeness for the two sorts identifies this Henkin
consequence with existence of the card's finite formal derivation. -/
def TCS6649 : Prop := ∀ (N : Type) (M : RCA.Model N), RCA.rca M → RCA.hindman M → RCA.omegaJump M
end Atlas500.GroupC
