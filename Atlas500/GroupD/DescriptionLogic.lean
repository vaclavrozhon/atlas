import GroupD.BitMachine
namespace TCS500.Full.D
namespace DL
noncomputable section
open scoped Classical
inductive Role where | pos (i : Nat) | inv (i : Nat) | all deriving DecidableEq
def Role.rev : Role → Role | .pos i => .inv i | .inv i => .pos i | .all => .all
def Role.bits : Role → Bits | .pos i => [false]++code i | .inv i => [true,false]++code i | .all => [true,true]
abbrev Hierarchy := List (List Role × Nat)
def regular (H : Hierarchy) := ∃ P : Role → Role → Prop, (∀ r, ¬P r r) ∧
  (∀ a b c, P a b → P b c → P a c) ∧ (∀ r s, P r s ↔ P r.rev s) ∧
  ∀ e ∈ H, let r := Role.pos e.2
           .all ∉ e.1 ∧ (e.1=[r,r] ∨ e.1=[r.rev] ∨ ∃ v : List Role, v≠[] ∧
             (∀ s ∈ v, P s r) ∧ (e.1=v ∨ e.1=r::v ∨ e.1=v++[r]))
def simpleRole (H : Hierarchy) (r : Role) := ∃ N : Set Role, r ∉ N ∧
  (∀ e ∈ H, 2≤e.1.length → Role.pos e.2 ∈ N) ∧ (∀ q ∈ N, q.rev ∈ N) ∧
  ∀ e ∈ H, ∀ s, e.1=[s] → (s ∈ N → Role.pos e.2 ∈ N) ∧ (s.rev ∈ N → Role.inv e.2 ∈ N)
inductive Concept where
  | name (a : Nat) | nom (a : Nat) | top | bot | neg (c : Concept)
  | conj (a b : Concept) | disj (a b : Concept)
  | someR (r : Role) (c : Concept) | allR (r : Role) (c : Concept)
  | lower (k : Nat) (r : Role) (c : Concept) | upper (k : Nat) (r : Role) (c : Concept)
  | selfR (r : Role)
def Concept.legal (H : Hierarchy) : Concept → Prop
  | .neg c | .someR _ c | .allR _ c => c.legal H
  | .conj a b | .disj a b => a.legal H ∧ b.legal H
  | .lower _ r c | .upper _ r c => simpleRole H r ∧ c.legal H
  | .selfR r => simpleRole H r | _ => True
def Concept.bits : Concept → Bits
  | .name a => code 0++code a | .nom a => code 1++code a | .top => code 2 | .bot => code 3
  | .neg c => code 4++c.bits | .conj a b => code 5++a.bits++b.bits | .disj a b => code 6++a.bits++b.bits
  | .someR r c => code 7++r.bits++c.bits | .allR r c => code 8++r.bits++c.bits
  | .lower k r c => code 9++code k++r.bits++c.bits | .upper k r c => code 10++code k++r.bits++c.bits
  | .selfR r => code 11++r.bits
structure Interpretation (U : Type) where
  ordinary : Nat → U → Prop
  nominal : Nat → U
  named : Nat → U
  relation : Nat → U → U → Prop
def Role.eval {U} (I : Interpretation U) : Role → U → U → Prop
  | .pos i,a,b => I.relation i a b | .inv i,a,b => I.relation i b a | .all,_,_ => True
def atLeast {U : Type} (k : Nat) (P : U → Prop) := ∃ f : Fin k → U, Function.Injective f ∧ ∀ i, P (f i)
def Concept.eval {U} (I : Interpretation U) : Concept → U → Prop
  | .name a,x => I.ordinary a x | .nom a,x => I.nominal a=x | .top,_ => True | .bot,_ => False
  | .neg c,x => ¬c.eval I x | .conj a b,x => a.eval I x ∧ b.eval I x | .disj a b,x => a.eval I x ∨ b.eval I x
  | .someR r c,x => ∃ y, r.eval I x y ∧ c.eval I y
  | .allR r c,x => ∀ y, r.eval I x y → c.eval I y
  | .lower k r c,x => atLeast k (fun y => r.eval I x y ∧ c.eval I y)
  | .upper k r c,x => ¬atLeast (k+1) (fun y => r.eval I x y ∧ c.eval I y)
  | .selfR r,x => r.eval I x x
inductive Assert where
  | reflR (r : Role) | irr (r : Role) | asym (r : Role) | disjoint (r s : Role)
  | incl (a b : Concept) | atName (c : Concept) (a : Nat)
  | pair (truth : Bool) (r : Role) (a b : Nat) | unequal (a b : Nat)
def Assert.legal (H : Hierarchy) : Assert → Prop
  | .reflR r => r≠.all | .irr r | .asym r => r≠.all ∧ simpleRole H r
  | .disjoint r s => r≠.all ∧ s≠.all ∧ simpleRole H r ∧ simpleRole H s
  | .incl a b => a.legal H ∧ b.legal H | .atName c _ => c.legal H | _ => True
def Assert.bits : Assert → Bits
  | .reflR r => code 0++r.bits | .irr r => code 1++r.bits | .asym r => code 2++r.bits
  | .disjoint r s => code 3++r.bits++s.bits | .incl a b => code 4++a.bits++b.bits
  | .atName c a => code 5++c.bits++code a | .pair b r i j => code 6++[b]++r.bits++code i++code j
  | .unequal i j => code 7++code i++code j
def Assert.eval {U} (I : Interpretation U) : Assert → Prop
  | .reflR r => ∀ x, r.eval I x x | .irr r => ∀ x, ¬r.eval I x x
  | .asym r => ∀ x y, r.eval I x y → ¬r.eval I y x | .disjoint r s => ∀ x y, r.eval I x y → ¬s.eval I x y
  | .incl a b => ∀ x, a.eval I x → b.eval I x | .atName c a => c.eval I (I.named a)
  | .pair b r i j => (b=true ↔ r.eval I (I.named i) (I.named j)) | .unequal i j => I.named i≠I.named j
def rolePath {U} (I : Interpretation U) : List Role → U → U → Prop
  | [],x,y => x=y | r::rs,x,y => ∃ z, r.eval I x z ∧ rolePath I rs z y
abbrev Term (k : Nat) := Fin k ⊕ Nat
inductive QAtom (k : Nat) where
  | unary (nom : Bool) (name : Nat) (v : Term k)
  | binary (role : Option Nat) (v w : Term k)
def termBits {k} : Term k → Bits | .inl i => false::code i.val | .inr j => true::code j
def QAtom.bits {k} : QAtom k → Bits
  | .unary b n v => [false,b]++code n++termBits v
  | .binary r v w => [true]++code (r.elim 0 Nat.succ)++termBits v++termBits w
def QAtom.eval {U k} (I : Interpretation U) (assign : Fin k → U) (q : QAtom k) :=
  let v := Sum.elim assign I.named
  match q with
  | .unary nom n x => if nom then v x=I.nominal n else I.ordinary n (v x)
  | .binary none _ _ => True | .binary (some r) x y => I.relation r (v x) (v y)
def entails (H : Hierarchy) (facts : List Assert) {k} (q : List (QAtom k)) := ∀ (U : Type) (I : Interpretation U),
  Nonempty U → (∀ e ∈ H, ∀ x y, rolePath I e.1 x y → I.relation e.2 x y) →
  (∀ a ∈ facts, a.eval I) → ∃ assign, ∀ a ∈ q, a.eval I assign
end
end DL
def descriptionEntailment := decidableTM fun x => ∃ (H : DL.Hierarchy) (facts : List DL.Assert) (k : Nat) (q : List (DL.QAtom k)),
  x=seqCode (fun a => seqCode DL.Role.bits a.1 ++ code a.2) H ++ seqCode DL.Assert.bits facts ++ code k ++ seqCode DL.QAtom.bits q ∧
  DL.regular H ∧ (∀ a ∈ facts, a.legal H) ∧ DL.entails H facts q
end TCS500.Full.D
