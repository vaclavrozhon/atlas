import Std

/-! A read-only endmarked input, finitely many two-way work tapes, finite transition
tables, and a write-only output port. A split chooses one of exactly two moves.
A run reports the interval of visited cells on each tape, including its initial cell. -/
namespace AtlasA

abbrev Bits := List Bool
abbrev Lang := Bits → Prop
def pack (x : Bits) : Bits := List.replicate x.length true ++ false :: x
def pair (x y : Bits) := pack x ++ y
def tuple (xs : List Bits) := xs.flatMap pack
def bin (n : Nat) : Bits := (List.range (n.log2+1)).reverse.map n.testBit
def codeNat (n : Nat) := pack (bin n)
def logSize (n : Nat) := (n+1).log2+1

inductive Motion | left | stay | right deriving DecidableEq
def shift (p : Int) : Motion → Int
  | .left => p-1 | .stay => p | .right => p+1

inductive InSym | left | right | bit (b : Bool)
inductive Operation (Q Γ I : Type) where
  | halt (answer : Bool)
  | step (state : Q) (input : Motion) (write : I → Γ) (move : I → Motion) (emit : Option Bool)
inductive Branch (A : Type) where
  | one (a : A)
  | two (a b : A)
structure TM where
  states : Nat
  symbols : Nat
  tapes : Nat
  table : Fin (states+1) → InSym → (Fin tapes → Fin (symbols+1)) →
    Branch (Operation (Fin (states+1)) (Fin (symbols+1)) (Fin tapes))

structure Config (M : TM) where
  q : Fin (M.states+1)
  p : Int
  head : Fin M.tapes → Int
  tape : Fin M.tapes → Int → Fin (M.symbols+1)
  lo : Fin M.tapes → Int
  hi : Fin M.tapes → Int
  trail : Bits
  outRev : Bits

def initial (M : TM) : Config M :=
  ⟨0,0,fun _ => 0,fun _ _ => 0,fun _ => 0,fun _ => 0,[],[]⟩
def symbolAt (x : Bits) (i : Int) : InSym :=
  if i ≤ 0 then .left else match x[i.toNat-1]? with | none => .right | some b => .bit b

def spaceUsed {M : TM} (s : Config M) : Nat :=
  (List.ofFn fun i => (s.hi i - s.lo i + 1).toNat).sum

structure Result where
  yes : Bool
  work : Nat
  path : Bits
  output : Bits
  deriving DecidableEq

def TM.exec (M : TM) (x : Bits) (oracle : Nat → Bool) : Nat → Config M → Option Result
  | 0, _ => none
  | fuel+1, s =>
    let selection := M.table s.q (symbolAt x s.p) fun i => s.tape i (s.head i)
    let (op, trail) := match selection with
      | .one op => (op, s.trail)
      | .two a b => let pick := oracle s.trail.length; (if pick then b else a, pick :: s.trail)
    match op with
    | .halt yes => some ⟨yes, spaceUsed s, trail, s.outRev.reverse⟩
    | .step q idir write move emit =>
      let head i := shift (s.head i) (move i)
      M.exec x oracle fuel {
        q, p := max 0 (min ((x.length+1 : Nat) : Int) (shift s.p idir)), head
        tape := fun i j => if j = s.head i then write i else s.tape i j
        lo := fun i => min (s.lo i) (head i), hi := fun i => max (s.hi i) (head i)
        trail, outRev := match emit with | none => s.outRev | some b => b :: s.outRev }

def Deterministic (M : TM) := ∀ q a t, ∃ op, M.table q a t = .one op
abbrev Budget := Option (Nat → Nat)
def within (b : Budget) (n v : Nat) : Prop := ∀ f, b = some f → v ≤ f n

def Class (det : Bool) (time space : Budget) (L : Lang) : Prop :=
  ∃ M : TM, (det = true → Deterministic M) ∧ ∀ x,
    (∀ choices, ∃ t r, M.exec x choices t (initial M) = some r ∧
      within time x.length t ∧ within space x.length r.work) ∧
    (L x ↔ ∃ choices t r, M.exec x choices t (initial M) = some r ∧ r.yes = true)

def poly (c d n : Nat) := (c+1)*(n+1)^(d+1)
def P (L : Lang) := ∃ c d, Class true (some (poly c d)) none L
def NP (L : Lang) := ∃ c d, Class false (some (poly c d)) none L
def ExpClass (det : Bool) (L : Lang) := ∃ c d : Nat,
  Class det (some fun n => (c+1)*2^((n+1)^(d+1))) none L
def LogClass (det : Bool) (L : Lang) := ∃ c : Nat,
  Class det none (some fun n => (c+1)*logSize n) L
def PSpace (L : Lang) := ∃ c d, Class true none (some (poly c d)) L
def Complement (L : Lang) : Lang := fun x => ¬ L x
def FTime (time : Nat → Nat) (f : Bits → Bits) : Prop :=
  ∃ M : TM, Deterministic M ∧ ∀ x, ∃ r,
    M.exec x (fun _ => false) (time x.length) (initial M) = some r ∧ r.output = f x
def FP (f : Bits → Bits) := ∃ c d, FTime (poly c d) f
def Computed (f : Bits → Bits) := ∃ M : TM, Deterministic M ∧ ∀ x, ∃ t r,
  M.exec x (fun _ => false) t (initial M) = some r ∧ r.output = f x
def Recursive (L : Lang) := Class true none none L
def Reduction (A B : Lang) := ∃ f, FP f ∧ ∀ x, A x ↔ B (f x)
def CompleteNP (L : Lang) := NP L ∧ ∀ A, NP A → Reduction A L

def blocks (p : Nat) : Nat → Bool → List Bits → (List Bits → Prop) → Prop
  | 0, _, acc, accept => accept acc.reverse
  | k+1, existential, acc, accept =>
    if existential then ∃ y : Bits, y.length = p ∧ blocks p k false (y::acc) accept
    else ∀ y : Bits, y.length = p → blocks p k true (y::acc) accept
def Sigma (k : Nat) (L : Lang) := ∃ (R : Lang) (a b : Nat), P R ∧ ∀ x,
  L x ↔ blocks ((a+1)*(x.length+1)^b) k true [] (fun ys => R (tuple (x::ys)))
def PH (L : Lang) := ∃ k, Sigma k L

def TCS0001 := ∀ L, NP L → P L
def TCS0004 := ∀ L, LogClass false L → LogClass true L
def TCS6530 := ∀ L, PSpace L → P L
def TCS0002 := ∀ L, NP L → NP (Complement L)
def TCS6532 := ∀ k, ∃ L, Sigma (k+1) L ∧ ¬ Sigma k L
def TCS7524 := ∀ L, ExpClass false L → ExpClass false (Complement L)
def TCS6531 := ∀ L, P L → LogClass true L
def TCS7158 := ∀ L, PSpace L → PH L
def TCS0018 := ∃ L, NP L ∧ NP (Complement L) ∧ ¬ P L
def TCS6534 := ∀ A B, CompleteNP A → CompleteNP B →
  ∃ f g, FP f ∧ FP g ∧ (∀ x, g (f x) = x) ∧ (∀ y, f (g y) = y) ∧ ∀ x, A x ↔ B (f x)

def TFNP (R : Bits → Bits → Prop) := (∃ V : Lang, P V ∧ ∀ x y, R x y ↔ V (pair x y)) ∧
  (∀ x, ∃ y, R x y) ∧ ∃ c d, ∀ x y, R x y → y.length ≤ poly c d x.length
def searchReduce (R S : Bits → Bits → Prop) := ∃ f g, FP f ∧ FP g ∧ ∀ x z,
  S (f x) z → R x (g (pair x z))
def TCS4988 := ∃ Q, TFNP Q ∧ ∀ R, TFNP R → searchReduce R Q

def UL (L : Lang) := ∃ (M : TM) (c a b : Nat), ∀ x,
  (∀ choices, ∃ t r, M.exec x choices t (initial M) = some r ∧
    t ≤ poly a b x.length ∧ r.work ≤ (c+1)*logSize x.length) ∧
  ((L x) ↔ ∃ ch t r, M.exec x ch t (initial M) = some r ∧ r.yes = true) ∧
  (∀ ch t r ch' t' r', M.exec x ch t (initial M) = some r →
    M.exec x ch' t' (initial M) = some r' → r.yes = true → r'.yes = true → r.path = r'.path)
def TCS6533 := ∀ L, LogClass false L → UL L

end AtlasA
