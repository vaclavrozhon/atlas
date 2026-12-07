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
structure Regs extends RState where
  iw : ℕ → ℕ := fun _ => 0
  out : List Cell := []

def readReal : Cell → ℝ | .real v => v | .idx k => k
def eRun (P : List Op) (input : List Cell) (cap : ℕ → ℕ → Bool) (bits : ℕ → Bool) (z : ℕ → ℝ) :
    ℕ → ℕ → Regs → Option (List Cell)
 | 0, _, _ => none
 | t+1, time, s =>
   let next := {s with pc:=s.pc+1}
   let go := eRun P input cap bits z t (time+1)
   let wr := fun i v => go {next with regs:=Function.update s.regs i v}
   let wi := fun i v => if cap time v then go {next with ints:=Function.update s.ints i v} else none
   match P[s.pc]? with
   | none => none
   | some (.normal d) => wr d (z time)
   | some (.iRead d a) => match input[s.ints a]? with | some (.idx v) => wi d v | _ => none
   | some (.iLoad d a) => wi d (s.iw (s.ints a))
   | some (.iStore a d) => go {next with iw:=Function.update s.iw (s.ints a) (s.ints d)}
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
  (∀ r z, (run r z).isSome) ∧
  dollars t (fun r => (Measure.pi (fun _ : Fin t => gaussianReal 0 1)).real {z | ∃ Z : Entries n k ℝ,
    run r z=some (matrixAnswer Z) ∧ (∀ i j, (∑ h, Z h i*Z h j)=if i=j then 1 else 0) ∧
    ∀ U : Entries n k ℝ, ∀ V : Entries k n ℝ,
      spectral (A-prodR Z (prodR (fun i j => Z j i) A)) ≤ (1+(ε:ℝ))*spectral (A-prodR U V)}) ≥ 2/3

/-- An arithmetic-and-comparison circuit with guarded division and data-dependent
constants. Reuse of any earlier wire is permitted. -/
inductive TestGate where
 | literal (c : ℝ) | arith (op : Arith) (a b : ℕ) | chooseLT (a b u v : ℕ)
def TestGate.code : TestGate → List ℝ
 | .literal x => [0,x]
 | .arith q a b => [(match q with | .plus => 1 | .minus => 2 | .times => 3 | .divide => 4),a,b]
 | .chooseLT a b u v => [5,a,b,u,v]
def TestGate.refs : TestGate → List ℕ | .literal _ => [] | .arith _ i j => [i,j] | .chooseLT i j u v => [i,j,u,v]
def TestGate.eval (v : ℕ → ℝ) : TestGate → ℝ
 | .literal c => c
 | .arith q a b => match q with | .plus => v a+v b | .minus => v a-v b | .times => v a*v b | .divide => if v b=0 then 0 else v a/v b
 | .chooseLT a b u w => if v a<v b then v u else v w
def testCode (g : List TestGate) (o : ℕ) := [(g.length:ℝ),o]++g.flatMap TestGate.code
def testOK (n : ℕ) (g : List TestGate) (o : ℕ) := o<n+g.length ∧ ∀ i : Fin g.length, ∀ j∈g[i].refs, j<n+i.val
def evalTest {n} (g : List TestGate) (o : ℕ) (x : Vec n) :=
  let vs := g.foldl (fun l h => l++[h.eval (fun j => l[j]?.getD 0)]) (List.ofFn x)
  decide (0≤vs[o]?.getD 0)
def gaussianIntersections : Prop := ∃ (P : List ROp) (B a : ℕ), ratProg P ∧ noSqrt P ∧
  ∀ n k t : ℕ, 1≤n → 1≤k → 3≤t → ∀ s≤k, ∀ (W : Fin s → Vec n) (θ : Fin s → ℝ),
  let target := fun x : Vec n => decide (∀ i, θ i≤dot (W i) x)
  let T := polyBound B a (n+k+t)
  let run := fun (z : Entries T n ℝ) => runR P ([(n:ℝ),k,t]++(List.ofFn fun i =>
    List.ofFn (z i)++[if target (z i) then (1:ℝ) else -1]).flatten) T
  (∀ z r, ∃ g o, testOK n g o ∧ run z r=some (testCode g o)) ∧
  batch T standard (fun z => frac (fun r => ∃ g o, testOK n g o ∧ run z r=some (testCode g o) ∧
    riskG target (evalTest g o)≤1/(t:ℝ))) ≥ 2/3
def halfspaceIntersections (gaussianAnswer cubeAnswer : Bool) : Prop :=
  (gaussianAnswer=true ↔ gaussianIntersections) ∧ (cubeAnswer=true ↔ Learn halfInter id true true false 3)
end
end Atlas500.B.Extended
