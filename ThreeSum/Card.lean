import Pilot

/-! The Las Vegas word-RAM existence question on TCS500 card TCS-0557.
The machine reads three lengths followed by the three lists. Only a random-word
instruction branches probabilistically. Expectations use exact finite averages. -/

namespace TCS500.ThreeSum.RAM

/-- On the valid domain n ≥ 2 this is ceil(log₂((n+1)^(B+3))). -/
def width (n B : Nat) : Nat := Nat.log2 ((n + 1) ^ (B + 3) - 1) + 1

inductive Bin where
  | add | sub | mul | quot | rem | band | bor | bxor | shl | shr

def Bin.eval {w : Nat} (op : Bin) (a b : BitVec w) : BitVec w :=
  match op with
  | .add => a + b
  | .sub => a - b
  | .mul => a * b
  | .quot => if b = 0 then 0 else a.udiv b
  | .rem => if b = 0 then 0 else a.umod b
  | .band => a &&& b
  | .bor => a ||| b
  | .bxor => a ^^^ b
  | .shl => if b.toNat ≥ w then 0 else a.shiftLeft b.toNat
  | .shr => if b.toNat ≥ w then 0 else a.ushiftRight b.toNat

/-- Register and instruction numbers are fixed literals in a finite program.
Only words held in registers can address the input or working memory. -/
inductive Instr where
  | lit (dst value : Nat)
  | copy (dst src : Nat)
  | invert (dst src : Nat)
  | binary (op : Bin) (dst lhs rhs : Nat)
  | load (dst addr : Nat)
  | store (addr src : Nat)
  | jump (label : Nat)
  | ifEq (lhs rhs label : Nat)
  | ifLt (lhs rhs label : Nat)
  | random (dst : Nat)
  | halt (verdict : Bool)

abbrev Program := List Instr

structure State (w : Nat) where
  pc : Nat
  reg : Nat → BitVec w
  mem : BitVec w → BitVec w

def initial (w : Nat) (x : Instance) : State w :=
  let header : List Int := [x.left.length, x.right.length, x.target.length]
  let words := header ++ x.left ++ x.right ++ x.target
  ⟨0, fun _ => 0, fun i => BitVec.ofInt w (words.getD i.toNat 0)⟩

inductive Action (w : Nat) where
  | halt (verdict : Bool)
  | go (next : State w)
  | draw (next : BitVec w → State w)

def step {w : Nat} (P : Program) (s : State w) : Action w :=
  let writeReg (i : Nat) (v : BitVec w) : State w :=
    { s with pc := s.pc + 1, reg := fun j => if j = i then v else s.reg j }
  let branch (condition : Bool) (label : Nat) : Action w :=
    .go { s with pc := if condition then label else s.pc + 1 }
  match P[s.pc]? with
  | none => .go s
  | some (.halt b) => .halt b
  | some (.lit d v) => .go (writeReg d (BitVec.ofNat w v))
  | some (.copy d i) => .go (writeReg d (s.reg i))
  | some (.invert d i) => .go (writeReg d (~~~(s.reg i)))
  | some (.binary op d i j) => .go (writeReg d (op.eval (s.reg i) (s.reg j)))
  | some (.load d i) => .go (writeReg d (s.mem (s.reg i)))
  | some (.store i j) =>
      .go { s with pc := s.pc + 1, mem := fun a => if a = s.reg i then s.reg j else s.mem a }
  | some (.jump l) => branch true l
  | some (.ifEq i j l) => branch (s.reg i == s.reg j) l
  | some (.ifLt i j l) => branch ((s.reg i).ult (s.reg j)) l
  | some (.random d) => .draw (writeReg d)

/-- Every verdict reached within this many instructions must be correct. -/
def correctThrough {w : Nat} (yes : Prop) (P : Program) : Nat → State w → Prop
  | 0, _ => True
  | t+1, s => match step P s with
    | .halt b => b = true ↔ yes
    | .go s' => correctThrough yes P t s'
    | .draw f => ∀ word, correctThrough yes P t (f word)

/-- Exact E[min(runtime, t)], counting the halt instruction. Each fresh word
has probability 1/2^w, independently of the previous draws. -/
def cappedMean {w : Nat} (P : Program) : Nat → State w → Rat
  | 0, _ => 0
  | t+1, s => match step P s with
    | .halt _ => 1
    | .go s' => 1 + cappedMean P t s'
    | .draw f =>
        let costs := (List.range (2^w)).map fun u => cappedMean P t (f (BitVec.ofNat w u))
        1 + costs.sum / ((2^w : Nat) : Rat)

/-- One finite word program for each universe exponent B. A natural envelope
T(n) bounds all capped means, equivalently the full expected running time;
this also entails almost-sure termination. One d ≥ 2 fixes ε = 1/d for all B. -/
def Statement : Prop :=
  ∃ d : Nat, 2 ≤ d ∧ ∀ B : Nat, 1 ≤ B →
    ∃ (P : Program) (T : Nat → Nat) (K n₀ : Nat), 0 < K ∧
      (∀ n, n₀ ≤ n → T n ^ d ≤ K * n ^ (2*d - 1)) ∧
      ∀ (n : Nat) (x : Instance), 2 ≤ n → x.lengthBound n → x.magnitudeBound (n^B) →
        let s := initial (width n B) x
        (∀ t, correctThrough x.yes P t s) ∧ (∀ t, cappedMean P t s ≤ (T n : Rat))

end TCS500.ThreeSum.RAM
