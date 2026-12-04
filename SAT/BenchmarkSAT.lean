import KSatFreeCodeStatement

/-! TCS-6593 and TCS-6595, with the TCS500 self-delimiting code and a
deterministic multitape machine. An instruction reads/writes one symbol and can
move each head by one cell. The head of the first tape starts on the first bit. -/

namespace TCS500.SAT
open Sat3 (CNF Lit Satisfiable)

def natCode (a : Nat) : List Bool :=
  let b := (a+1).log2 + 1
  List.replicate b true ++ [false] ++ ((List.range b).reverse.map (a+1).testBit)

def literalCode {n : Nat} (l : Lit n) : List Bool := (!l.2) :: natCode (l.1.val+1)
def clauseCode {n : Nat} (c : List (Lit n)) : List Bool := natCode c.length ++ c.flatMap literalCode

def encode {n : Nat} (f : CNF n) : List Bool :=
  natCode n ++ natCode f.length ++ f.flatMap clauseCode

def RawValid (q : Nat) {n : Nat} (f : CNF n) : Prop :=
  (∀ c ∈ f, c.length ≤ q) ∧ ∀ i : Fin n, ∃ c ∈ f, ∃ l ∈ c, l.1 = i

def WellFormed (q : Nat) (bits : List Bool) : Prop :=
  ∃ (n : Nat) (f : CNF n), RawValid q f ∧ encode f = bits

inductive Direction where
  | left | stay | right

inductive Instruction (state symbol tape : Type) where
  | halt (answer : Bool)
  | advance (next : state) (write : tape → symbol) (move : tape → Direction)

/-- Each finite table is one uniform program. Symbols 0, 1, 2 are blank,
input bit 0, input bit 1. Remaining symbols are for the work tapes. -/
structure Machine where
  extraStates : Nat
  extraSymbols : Nat
  extraTapes : Nat
  transition : Fin (extraStates+1) → (Fin (extraTapes+1) → Fin (extraSymbols+3)) →
    Instruction (Fin (extraStates+1)) (Fin (extraSymbols+3)) (Fin (extraTapes+1))

structure Config (M : Machine) where
  state : Fin (M.extraStates+1)
  head : Fin (M.extraTapes+1) → Int
  data : Fin (M.extraTapes+1) → Int → Fin (M.extraSymbols+3)

def start (M : Machine) (bits : List Bool) : Config M where
  state := 0
  head := fun _ => 0
  data := fun tape pos =>
    if tape = 0 ∧ pos ≥ 0 then
      match bits[pos.toNat]? with
      | none => 0
      | some false => 1
      | some true => 2
    else 0

def run (M : Machine) : Nat → Config M → Option Bool
  | 0, _ => none
  | t+1, c =>
    match M.transition c.state (fun i => c.data i (c.head i)) with
    | .halt b => some b
    | .advance next write move =>
      run M t {
        state := next
        head := fun i => match move i with
          | .left => c.head i - 1
          | .stay => c.head i
          | .right => c.head i + 1
        data := fun i p => if p = c.head i then write i else c.data i p }

noncomputable def RawInTime (q : Nat) (rate : ℝ) : Prop :=
  ∃ (M : Machine) (C d D e : Nat), 0 < C ∧ 0 < D ∧
    (∀ (n : Nat) (f : CNF n), RawValid q f →
      let bits := encode f
      ∃ b : Bool, (b = true ↔ Satisfiable f) ∧
        run M ⌊(C : ℝ) * (2 : ℝ) ^ (rate * n) * ((bits.length+1 : Nat) : ℝ) ^ d⌋₊
          (start M bits) = some b) ∧
    (∀ bits, ¬ WellFormed q bits → run M (D * (bits.length+1)^e) (start M bits) = some false)

/-- One positive rate is excluded for every deterministic 3-SAT machine. -/
def RawETH : Prop := ∃ c : ℝ, 0 < c ∧ ¬ RawInTime 3 c

/-- The saving is chosen first. The excluded width may depend on that saving. -/
def RawSETH : Prop :=
  ∀ ε : ℝ, 0 < ε → ε < 1 → ∃ q : Nat, 3 ≤ q ∧ ¬ RawInTime q (1-ε)

end TCS500.SAT
