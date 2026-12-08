import GroupB.Gaussian
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.MeasureTheory.Constructions.Pi

namespace Atlas500.B.Extended
open Atlas500.B MeasureTheory ProbabilityTheory
open scoped BigOperators ENNReal
noncomputable section
open Classical

inductive Cell | real (v : ℝ) | idx (v : ℕ)
inductive Op where
 | base (i : ROp)
 | normal (dst : ℕ)
 | iRead (dst addr : ℕ)
 | iLoad (dst addr : ℕ)
 | iStore (addr src : ℕ)
 | iEmit (src : ℕ)
 | iDiv (dst left right : ℕ) | iMod (dst left right : ℕ)
 | iBit (op : ArithmeticMachine.BitOp) (dst left right : ℕ)
structure Regs extends RState where
  iw : ℕ → ℕ := fun _ => 0
  out : List Cell := []

def readReal : Cell → ℝ | .real v => v | .idx k => k
def runEngine (wordBits : ℕ → Option ℕ) (P : List Op) (input : List Cell) (cap : ℕ → ℕ → Bool) (bits : ℕ → Bool) (z : ℕ → ℝ) :
    ℕ → ℕ → Regs → Option (List Cell)
 | 0, _, _ => none
 | t+1, time, s =>
   let next := {s with pc:=s.pc+1}
   let go := runEngine wordBits P input cap bits z t (time+1)
   let wr := fun i v => go {next with regs:=Function.update s.regs i v}
   let wi := fun i v => if cap time v then go {next with ints:=Function.update s.ints i v} else none
   match P[s.pc]? with
   | none => none
   | some (.normal d) => wr d (z time)
   | some (.iRead d a) => match input[s.ints a]? with | some (.idx v) => wi d v | _ => none
   | some (.iLoad d a) => wi d (s.iw (s.ints a))
   | some (.iStore a d) => go {next with iw:=Function.update s.iw (s.ints a) (s.ints d)}
   | some (.iDiv d a b) => if s.ints b > 0 then wi d (s.ints a / s.ints b) else none
   | some (.iMod d a b) => if s.ints b > 0 then wi d (s.ints a % s.ints b) else none
   | some (.iBit op d a b) => match wordBits time with
     | none => none
     | some bits => wi d (ArithmeticMachine.bit op bits (s.ints a) (s.ints b)).toNat
   | some (.iEmit d) => go {next with out:=Cell.idx (s.ints d)::s.out}
   | some (.base op) => match op with
    | .halt => some s.out.reverse
    | .literal d x => wr d x | .intLit d v => wi d v
    | .bin d a b m => match m with
      | .plus => wr d (s.regs a+s.regs b) | .minus => wr d (s.regs a-s.regs b)
      | .times => wr d (s.regs a*s.regs b) | .divide => if s.regs b=0 then none else wr d (s.regs a/s.regs b)
    | .sqrt d a => if s.regs a<0 then none else wr d (Real.sqrt (s.regs a))
    | .iadd d a b => wi d (s.ints a+s.ints b) | .isub d a b => wi d (s.ints a-s.ints b)
    | .imul d a b => wi d (s.ints a*s.ints b) | .intoReal d a => wr d (s.ints a)
    | .load d a => wr d (s.mem (s.ints a)) | .store a d => go {next with mem:=Function.update s.mem (s.ints a) (s.regs d)}
    | .readInput d a => match input[s.ints a]? with | some v => wr d (readReal v) | none => none
    | .branch a b j k => go {s with pc:=if s.regs a < s.regs b then j else k}
    | .ibranch a b j k => go {s with pc:=if s.ints a < s.ints b then j else k}
    | .emit d => go {next with out:=Cell.real (s.regs d)::s.out}
    | .coin d => wi d (if bits time then 1 else 0) | .jump pc => go {s with pc:=pc}

abbrev eRun := runEngine (fun _ => none)

/-- A public input mentioning coordinates up to d needs words wide enough for d
and the input cells. Each further step can allocate one more word. Reserving one
dummy cell per step realizes the same bound in an allocated-storage convention. -/
def wordRun (scale d : ℕ) (P : List Op) (input : List Cell) :=
  let bits := fun elapsed : ℕ => scale * ((d+input.length+elapsed+2).log2+1)
  runEngine (fun t => some (bits t)) P input (fun t v => decide (v<2^(bits t)))

def rational (P : List Op) := ∀ i x, Op.base (.literal i x)∈P → ∃ q : ℚ, x=(q:ℝ)
def onlyBits (P : List Op) := ∀ d, Op.normal d∉P
def finiteTape {t α} (b : Fin t → α) (fallback : α) (j : ℕ) := if h : j<t then b ⟨j,h⟩ else fallback
def matrixAnswer {n k} (Z : Entries n k ℝ) := (rlist Z).map Cell.real

def spectralApproximation : Prop := ∃ (P : List Op) (C b : ℝ), rational P ∧ 0<C ∧ 0<b ∧
  ∀ n k : ℕ, 1≤k → k<n → ∀ ε : ℚ, 0<ε → ε≤1/2 → ∀ A : Entries n n ℝ, ∀ l : List (Fin n × Fin n),
  l.Nodup → (∀ i j, (i,j)∈l ↔ A i j≠0) →
  let w := [Cell.idx n,.idx k,.real ε,.idx l.length]++l.flatMap (fun (i,j)=>[.idx i.val,.idx j.val,.real (A i j)])
  let t := ⌊C*l.length+C*n*((k:ℝ)/ε)^b⌋₊
  let run := fun (r : Cube t) (z : Vec t) => eRun P w (fun _ _ => true) (finiteTape r false) (finiteTape z 0) t 0 {}
  (∀ r z, ∃ Z : Entries n k ℝ, run r z = some (matrixAnswer Z)) ∧
  dollars t (fun r => (Measure.pi (fun _ : Fin t => gaussianReal 0 1)).real {z | ∃ Z : Entries n k ℝ,
    run r z=some (matrixAnswer Z) ∧ (∀ i j, (∑ h, Z h i*Z h j)=if i=j then 1 else 0) ∧
    ∀ U : Entries n k ℝ, ∀ V : Entries k n ℝ,
      spectral (A-prodR Z (prodR (fun i j => Z j i) A)) ≤ (1+(ε:ℝ))*spectral (A-prodR U V)}) ≥ 2/3

def gaussianIntersections : Prop := ∃ (P : List ArithmeticMachine.Instruction) (B a width : ℕ), 0 < width ∧ 1 ≤ B ∧ 1 ≤ a ∧
  ∀ n k t : ℕ, 1≤n → 1≤k → 3≤t → ∀ s≤k, ∀ (W : Fin s → Vec n) (θ : Fin s → ℝ),
  let target := fun x : Vec n => decide (∀ i, θ i≤dot (W i) x)
  let T := polyBound B a (n+k+t)
  let run := fun (z : Entries T n ℝ) => fun r => sampleRun P (.sized width true false) false n [n,k,t] (fun i =>
    List.ofFn (z i)++[if target (z i) then (1:ℝ) else -1]) r
  (∀ z r, ∃ g o, testOK n g o ∧ run z r=some (testCode g o)) ∧
  batch T standard (fun z => frac (fun r => ∃ g o, testOK n g o ∧ run z r=some (testCode g o) ∧
    riskG target (evalTest g o)≤1/(t:ℝ))) ≥ 2/3
def halfspaceIntersections (gaussianAnswer cubeAnswer : Bool) : Prop :=
  (gaussianAnswer=true ↔ gaussianIntersections) ∧ (cubeAnswer=true ↔ Learn halfInter id true true false 3)

theorem cubeLearning_iff :
    tcs5088 ↔ ∃ gaussianAnswer, halfspaceIntersections gaussianAnswer true := by
  classical
  constructor
  · intro h
    exact ⟨decide gaussianIntersections, decide_eq_true_iff, ⟨fun _ => h, fun _ => rfl⟩⟩
  · rintro ⟨_, _, h⟩
    exact h.mp rfl
end
end Atlas500.B.Extended
