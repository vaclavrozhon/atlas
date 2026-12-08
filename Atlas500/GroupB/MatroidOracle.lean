import GroupB.Oracles

namespace Atlas500.B.MatroidOracle
open scoped BigOperators
noncomputable section
open Classical

/-- A program mentions finitely many tape numbers. Tape 0 initially contains n in
binary, tape 1 holds incidence queries. Real and bit heads move one cell per step. -/
inductive Op where
  | halt | jump (pc : Nat)
  | moveBit (t : Nat) (dir : Move) | moveReal (t : Nat) (dir : Move)
  | write (t : Nat) (v : Option Bool) | test (t blank no yes : Nat)
  | coin (t : Nat) | emit (v : Bool)
  | lit (t : Nat) (q : ℚ) | copy (dst src : Nat)
  | arith (dst x y : Nat) (a : Arith) | lt (x y yes no : Nat)
  | value (dst : Nat) | indep (dst : Nat)

structure State where
  pc : Nat := 0
  bh : Nat → Int := fun _ => 0
  rh : Nat → Int := fun _ => 0
  bits : Nat → Int → Option Bool := fun _ _ => none
  reals : Nat → Int → ℝ := fun _ _ => 0
  output : Word := []

def shift (z : Int) : Move → Int
  | .left => z-1 | .right => z+1 | .stay => z

def initial (n : Nat) : State :=
  let input := (List.range (n.log2+1)).reverse.map n.testBit
  {bits := fun tape z => if tape=0 ∧ 0≤z then input[z.toNat]? else none}

/-- Query tapes contain one contiguous incidence vector at the origin.
Invalid division and malformed queries cannot lead to a successful return. -/
def run {n} (P : List Op) (f : Finset (Fin n) → ℝ) (I : Finset (Fin n) → Prop) :
    Nat → (Nat → Bool) → State → Option Word
  | 0, _, _ => none
  | k+1, coins, s =>
    let step := run P f I k (fun j => coins (j+1))
    let next := {s with pc := s.pc+1}
    let rd := fun t => s.reals t (s.rh t)
    let wr := fun t x => step {next with reals := Function.update s.reals t (Function.update (s.reals t) (s.rh t) x)}
    let wb := fun t x => step {next with bits := Function.update s.bits t (Function.update (s.bits t) (s.bh t) x)}
    let query := Finset.univ.filter (fun i : Fin n => s.bits 1 i.val=some true)
    let valid := ∀ z : Int, (s.bits 1 z).isSome=true ↔ 0≤z ∧ z<n
    match P[s.pc]? with
    | none => none | some .halt => some s.output.reverse
    | some (.jump i) => step {s with pc := i}
    | some (.moveBit t dir) => step {next with bh := Function.update s.bh t (shift (s.bh t) dir)}
    | some (.moveReal t dir) => step {next with rh := Function.update s.rh t (shift (s.rh t) dir)}
    | some (.test t blank no yes) => step {s with pc := match s.bits t (s.bh t) with
        | none => blank | some false => no | some true => yes}
    | some (.write t v) => wb t v | some (.coin t) => wb t (some (coins 0))
    | some (.emit v) => step {next with output := v::s.output}
    | some (.lit t q) => wr t (q:ℝ) | some (.copy t u) => wr t (rd u)
    | some (.lt x y yes no) => step {s with pc := if rd x < rd y then yes else no}
    | some (.arith d x y a) => match a with
      | .plus => wr d (rd x+rd y) | .minus => wr d (rd x-rd y)
      | .times => wr d (rd x*rd y) | .divide => if rd y=0 then none else wr d (rd x/rd y)
    | some (.value t) => if valid then wr t (f query) else none
    | some (.indep t) => if valid then wb t (some (decide (I query))) else none

/-- The same finite program and clock must be feasible for every instance and tape. -/
def ratio (a : ℝ) : Prop := ∃ (P : List Op) (C k : Nat), 1≤C ∧ ∀ n : Nat,
  ∀ (f : Finset (Fin n) → ℝ) (I : Finset (Fin n) → Prop),
  submodular f → (∀ S, 0≤f S) → matroidInd I →
  let T := polyBound C k n
  ∃ out : Cube T → Finset (Fin n),
    (∀ coins, I (out coins) ∧ run P f I T (fun j => if h : j<T then coins ⟨j,h⟩ else false)
       (initial n) = some (List.ofFn fun i => decide (i∈out coins))) ∧
    ∀ S, I S → a*f S ≤ (∑ coins, f (out coins))/(2:ℝ)^T

def optimum : ℝ := sSup {a : ℝ | 0≤a ∧ a≤1 ∧ ratio a}

def approximation (answer : ℝ) : Prop := |answer - optimum| ≤ 1/100

/-- The alternative interval certificate offered on the card implies the
primary submission criterion at its midpoint. -/
theorem approximation_of_interval (l u : ℝ) (low : l ≤ optimum)
    (high : optimum ≤ u) (width : u-l ≤ 1/50) :
    approximation ((l+u)/2) := by
  unfold approximation
  apply abs_le.mpr
  constructor <;> linarith
end
end Atlas500.B.MatroidOracle
