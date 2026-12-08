import GroupB.Models
import Mathlib.RingTheory.Algebraic.Basic

/-! Instruction-level arithmetic machines. An index is never obtained by converting a
real to an integer. Integer arithmetic, memory, branching and output each take a step.
Bounds on word width are computed from elapsed steps, not a declared future clock. -/
namespace Atlas500.B.ArithmeticMachine
noncomputable section
open Classical

inductive Constants | rational | algebraic | real
inductive Addresses
  | tape
  | addOnly
  | ordinary
  | sized (factor : ℕ) (growsWithTime : Bool) (bitOperations : Bool)

structure Model where
  constants : Constants
  addresses : Addresses
  sqrt : Bool
  random : Bool

inductive Arithmetic | add | sub | mul | div
inductive BitOp | and | or | xor | not | left | right
inductive Instruction
  | halt
  | literal (dst : ℕ) (value : ℝ)
  | copy (dst src : ℕ)
  | realOp (op : Arithmetic) (dst a b : ℕ)
  | sqrt (dst src : ℕ)
  | realLt (a b yes no : ℕ)
  | coin (dst : ℕ)
  | indexLiteral (dst : ℕ) (value : ℤ)
  | indexOp (op : Arithmetic) (dst a b : ℕ)
  | indexMod (dst a b : ℕ)
  | indexBit (op : BitOp) (dst a b : ℕ)
  | indexLt (a b yes no : ℕ)
  | toReal (dst src : ℕ)
  | input (dst address : ℕ)
  | indexLoad (dst address : ℕ) | indexStore (address src : ℕ)
  | load (dst address : ℕ) | store (address src : ℕ)
  | tapeLoad (dst tape : ℕ) | tapeStore (tape src : ℕ)
  | move (tape : ℕ) (direction : Move)
  | sample
  | sampleToTape (tape : ℕ)
  | sampleCoordinate (dst address : ℕ)
  | jump (label : ℕ)
  | emit (src : ℕ)

structure State where
  pc : ℕ := 0
  real : ℕ → ℝ := fun _ => 0
  index : ℕ → ℤ := fun _ => 0
  reals : ℕ → ℝ := fun _ => 0
  indices : ℕ → ℤ := fun _ => 0
  heads : ℕ → ℤ := fun _ => 0
  tapes : ℕ → ℤ → ℝ := fun _ _ => 0
  reversed : List ℝ := []
  samples : ℕ := 0
  observation : List ℝ := []
  busy : ℕ := 0

def width (a : Addresses) (n elapsed : ℕ) : Option ℕ := match a with
  | .sized c useTime _ => some (c * ((n + (if useTime then elapsed else 0) + 2).log2 + 1))
  | _ => none

def admissible : Constants → ℝ → Prop
  | .rational, x => ∃ q : ℚ, x = (q : ℝ)
  | .algebraic, x => IsAlgebraic ℚ x
  | .real, _ => True

def bit (op : BitOp) (w : ℕ) (a b : ℤ) : ℤ :=
  let modulus := (2 : ℕ)^w
  let x := (a % (modulus : ℤ)).toNat
  let y := (b % (modulus : ℤ)).toNat
  match op with
  | .and => x &&& y | .or => x ||| y | .xor => x ^^^ y
  | .not => modulus - 1 - x
  | .left => if y < w then (x <<< y) % modulus else 0
  | .right => x >>> (min y w)

def run (model : Model) (program : List Instruction) (input : List ℝ) (n : ℕ)
    (coins : ℕ → Bool) (examples : Option (ℕ → Option (List ℝ))) : ℕ → ℕ → State → Option (List ℝ)
  | 0, _, _ => none
  | fuel+1, elapsed, s => do
    let go := run model program input n coins examples fuel (elapsed+1)
    if s.busy > 0 then return ←go {s with busy := s.busy-1}
    let next := {s with pc := s.pc+1}
    let put := fun i x => go {next with real := Function.update s.real i x}
    let isRAM := match model.addresses with | .tape => false | _ => true
    let full := match model.addresses with | .tape | .addOnly => false | _ => true
    let putI := fun (i : ℕ) (v : ℤ) => do
      guard isRAM
      if let some w := width model.addresses n (elapsed+1) then guard (v.natAbs < 2^w)
      go {next with index := Function.update s.index i v}
    let addr := fun i => if 0 ≤ s.index i then some (s.index i).toNat else none
    let rw := fun r v => Function.update (s.tapes r) (s.heads r) v
    match ←program[s.pc]? with
    | .halt => some s.reversed.reverse
    | .literal i x => if admissible model.constants x then put i x else none
    | .copy i j => put i (s.real j)
    | .realOp op i a b => match op with
      | .add => put i (s.real a+s.real b) | .sub => put i (s.real a-s.real b)
      | .mul => put i (s.real a*s.real b)
      | .div => if s.real b ≠ 0 then put i (s.real a/s.real b) else none
    | .sqrt i j => if model.sqrt && decide (0 ≤ s.real j) then put i (Real.sqrt (s.real j)) else none
    | .realLt a b y z => go {s with pc := if s.real a < s.real b then y else z}
    | .coin i => if model.random then put i (if coins elapsed then 1 else 0) else none
    | .indexLiteral i k => putI i k
    | .indexOp op i a b => match op with
      | .add => putI i (s.index a+s.index b) | .sub => putI i (s.index a-s.index b)
      | .mul => if full then putI i (s.index a*s.index b) else none
      | .div => if full && decide (s.index b ≠ 0) then putI i (s.index a/s.index b) else none
    | .indexMod i a b => if full && decide (s.index b ≠ 0) then putI i (s.index a % s.index b) else none
    | .indexBit op i a b =>
      let .sized _ _ true := model.addresses | none
      let some w := width model.addresses n (elapsed+1) | none
      putI i (bit op w (s.index a) (s.index b))
    | .indexLt a b y z => if isRAM then go {s with pc := if s.index a < s.index b then y else z} else none
    | .toReal i j => if full then put i (s.index j) else none
    | .input i a => guard isRAM; put i (←input[←addr a]?)
    | .indexLoad i a => putI i (s.indices (←addr a))
    | .indexStore a i => guard isRAM; go {next with indices := Function.update s.indices (←addr a) (s.index i)}
    | .load i a => guard isRAM; put i (s.reals (←addr a))
    | .store a i => guard isRAM; go {next with reals := Function.update s.reals (←addr a) (s.real i)}
    | .tapeLoad i r => guard (!isRAM); put i (s.tapes r (s.heads r))
    | .tapeStore r i => guard (!isRAM); go {next with tapes := Function.update s.tapes r (rw r (s.real i))}
    | .move r dir =>
      guard (!isRAM)
      let p := s.heads r
      let p' := match dir with | .left => p-1 | .stay => p | .right => p+1
      go {next with heads := Function.update s.heads r p'}
    | .sample =>
      let stream ←examples
      let row ←stream s.samples
      go {next with samples := s.samples+1, observation := row, busy := row.length-1}
    | .sampleToTape tape =>
      guard (!isRAM)
      let stream ←examples
      let row ←stream s.samples
      let start := s.heads tape
      let updated := fun i : ℤ => if start ≤ i then row[(i-start).toNat]?.getD (s.tapes tape i) else s.tapes tape i
      go {next with samples := s.samples+1, busy := row.length-1, tapes := Function.update s.tapes tape updated}
    | .sampleCoordinate i a => guard isRAM; put i (←s.observation[←addr a]?)
    | .jump pc => go {s with pc := pc}
    | .emit i => go {next with reversed := s.real i :: s.reversed}

def compute (model : Model) (P : List Instruction) (n : ℕ) (x : List ℝ) (t : ℕ) (r : ℕ → Bool)
    (examples : Option (ℕ → Option (List ℝ)) := none) :=
  if ∀ i z, Instruction.literal i z ∈ P → admissible model.constants z then
    run model P x n r examples t 0 {index := fun j => if j = 0 then n else 0, tapes := fun tape i =>
    if tape = 0 ∧ 0 ≤ i then x[i.toNat]?.getD 0 else 0}
  else none

def deterministic (model : Model) (P : List Instruction) (n : ℕ) (x : List ℝ) (t : ℕ) :=
  compute {model with random := false} P n x t (fun _ => false)

end
end Atlas500.B.ArithmeticMachine
