import GroupB.RealPrograms

namespace Atlas500.B.Extended
open Atlas500.B
noncomputable section
open Classical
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
end
end Atlas500.B.Extended
