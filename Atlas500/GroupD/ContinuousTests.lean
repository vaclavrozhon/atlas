import GroupD.GraphTargets
import GroupB.RealPrograms
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.MeasureTheory.Constructions.Pi
namespace TCS500.Full.D
noncomputable section
open MeasureTheory ProbabilityTheory
open scoped Classical BigOperators
def responses {n} (query : (i : Nat) → (Fin i → Bool) → Fin n → ℝ) (S : Set (Fin n → ℝ)) :
    (t : Nat) → Bits
  | 0 => []
  | t+1 => let prev := responses query S t
           prev++[decide (query t (fun i => prev.getD i.val false) ∈ S)]
def gaussianConvex := ∀ ε : ℚ, 0<ε → ε<1/2 → ∃ C a : Nat, ∀ n : Nat, 1≤n →
  let T := C*n^a
  let γ := Measure.pi (fun _ : Fin n => gaussianReal 0 1)
  ∃ (Ω : Type) (s : MeasurableSpace Ω) (μ : @Measure Ω s), μ Set.univ=1 ∧
  ∃ (query : Ω → (i : Nat) → (Fin i → Bool) → Fin n → ℝ) (out : Ω → Bits → Bool),
    (∀ i h, Measurable (fun r => query r i h)) ∧ (∀ h, Measurable (fun r => out r h)) ∧
    ∀ S : Set (Fin n → ℝ), MeasurableSet S →
      let A := {r | out r (responses (query r) S T)=true}
      (Convex ℝ S → 2/3≤μ.real A) ∧
      ((∀ K : Set (Fin n → ℝ), MeasurableSet K → Convex ℝ K → (ε:ℝ)≤γ.real ((S\K)∪(K\S))) → μ.real A≤1/3)

abbrev Chain (n : Nat) := Fin n → Fin n → ℝ
def symmetricChain {n} (Q : Chain n) := (∀ i j, 0≤Q i j ∧ Q i j=Q j i) ∧ ∀ i, ∑ j, Q i j=1
def discrepancy {n} (P Q : Chain n) := 1-sSup {v : ℝ | ∃ (l : ℝ) (x : Fin n → ℝ), x≠0 ∧ v=|l| ∧
  ∀ i, ∑ j, Real.sqrt (P i j*Q i j)*x j = l*x i}
def fixedRealRun (p : List Atlas500.B.ROp) (x : List ℝ) (t : Nat) (coins : Fin t → Bool) :=
  Atlas500.B.rrun p x t (fun j => if h : j<t then coins ⟨j,h⟩ else false) {limit:=(x.length+t+2)^3}
def pathMass {n t} (P : Chain n) (s : Fin n) (v : Fin t → Fin n) :=
  ∏ i : Fin t, P (((s::List.ofFn v).getD i.val s)) (v i)
def markovIdentity := ∃ (p : List Atlas500.B.ROp) (C : Nat), Atlas500.B.ratProg p ∧
  ∀ n ≥ 2, ∀ ε : ℚ, 0<ε → ε≤1/4 → ∀ P Q : Chain n, symmetricChain P → symmetricChain Q →
  ∀ s : Fin n, let m := ⌈(C*n:ℚ)/ε⌉₊
  let input := fun (v : Fin m → Fin n) => [(n:ℝ),(ε.num:ℝ),(ε.den:ℝ)]++
    (List.ofFn (fun i => List.ofFn (Q i))).flatten++[(s.val:ℝ)]++List.ofFn (fun i => ((v i).val:ℝ))
  ∃ t : Nat, (∀ v r, ∃ b : Bool, fixedRealRun p (input v) t r=some [if b then 1 else 0]) ∧
    let accept := ∑ v, pathMass P s v * (countTrue (fun r => fixedRealRun p (input v) t r=some [1]):ℝ)/2^t
    (P=Q → 2/3≤accept) ∧ (ε<discrepancy P Q → accept≤1/3)
end
end TCS500.Full.D
