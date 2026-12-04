import GroupD.Probes
import Mathlib.Topology.Instances.ENNReal.Lemmas
namespace TCS500.Full.D
open scoped Classical BigOperators ENNReal
noncomputable section
inductive Access (s w : Nat) where
  | done (bit : Bool)
  | read (i : Fin s) (next : Fin (2^w) → Access s w)
  | write (i : Fin s) (v : Fin (2^w)) (next : Access s w)
abbrev Cells (s w : Nat) := Fin s → Fin (2^w)
def Access.exec {s w} : Access s w → Cells s w → Cells s w × Bool × Nat
  | .done b,M => (M,b,0)
  | .read i next,M => let (N,b,k) := (next (M i)).exec M; (N,b,k+1)
  | .write i v next,M => let (N,b,k) := next.exec (Function.update M i v); (N,b,k+1)
structure Weights where
  mass : Nat → ℝ≥0∞
  total : ∑' i, mass i=1
structure ProbeDS (s w : Nat) where
  initLaw : Weights
  initialMemory : Nat → Cells s w
  law : Bits → Weights
  action : Bits → Nat → Access s w
def ProbeDS.play {s w} (D : ProbeDS s w) : (ops : List Bits) → (Nat → Nat) → Cells s w → List Bool × Nat
  | [],_,_ => ([],0)
  | o::os,r,M => let (N,b,t) := (D.action o (r 0)).exec M
                  let (bs,u) := D.play os (fun i => r (i+1)) N
                  (b::bs,t+u)
def probeAverage {s w} (D : ProbeDS s w) (ops : List Bits) (f : List Bool × Nat → ℝ≥0∞) :=
  ∑' k : Fin (ops.length+1) → Nat,
    D.initLaw.mass (k 0)*(∏ i : Fin ops.length, (D.law ops[i]).mass (k i.succ))*
    f (D.play ops (fun j => if h : j<ops.length then k (Fin.succ ⟨j,h⟩) else 0) (D.initialMemory (k 0)))

abbrev Next := Nat → Bits → Bits → Option (Bits × Option Bool)
def runProblem (f : Next) (n : Nat) : Bits → List Bits → Option (List (Option Bool))
  | _,[] => some []
  | x,o::ops => do
    let (z,b) ← f n x o
    return b :: (← runProblem f n z ops)
def tagged : Option (Bits × Option Bool) → Bits
  | none => [false] | some (z,b) => true :: (seqCode (fun v => [v]) z ++ match b with | none => [] | some bit => [bit])
def explicitDynamic (f : Next) (a : Nat) := ∃ (m : Machine) (K d : Nat), ∀ n ≥ 2,
  ∀ st arg : Bits, st.length≤n^a → arg.length≤a*AtlasA.RAM.clog (n+2) →
  detRun m (List.replicate n true++[false]++seqCode (fun b => [b]) st++arg) (K*(n+1)^d)=some (true,tagged (f n st arg)) ∧
  ∀ z b, f n st arg=some (z,b) → z.length≤n^a ∧ (b.isSome → z=st)
def permittedOps (a n : Nat) (ops : List Bits) := ∀ o ∈ ops, o.length≤a*AtlasA.RAM.clog (n+2)
def dynamicProbeLower := ∃ (a : Nat) (f : Next), 1≤a ∧ explicitDynamic f a ∧
  ∀ s c : Nat, 1≤s → 1≤c → (∀ n ≥ 2, n^s ≤ 2^⌈c*lg (n+2)⌉₊) →
  ∃ η : ℝ, 0<η ∧ ∀ D : (n : Nat) → ProbeDS (n^s) ⌈c*lg (n+2)⌉₊,
  (∀ n ≥ 2, ∀ ops ans, permittedOps a n ops → runProblem f n (List.replicate (n^a) false) ops=some ans →
    ∀ j : Fin ans.length, ∀ b, ans[j]=some b →
    (2/3:ℝ≥0∞) ≤ probeAverage (D n) ops (fun (bs,_) => if bs[j.val]?=some b then 1 else 0)) →
  ∃ (k : Nat) (C : ℝ), 0<C ∧ ∀ N : Nat, ∃ n ≥ max 2 N, ∃ ops ans, ops.length≤n^k ∧ permittedOps a n ops ∧
    runProblem f n (List.replicate (n^a) false) ops=some ans ∧ (∃ b, some b ∈ ans) ∧
    ENNReal.ofReal (C*ops.length*(n:ℝ)^η) ≤ probeAverage (D n) ops (fun out => out.2)
end
end TCS500.Full.D
