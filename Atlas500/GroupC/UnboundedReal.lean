import GroupB.ExtendedArithmetic
import GroupC.Continuous

namespace Atlas500.GroupC.UnboundedReal
open Atlas500.B.Extended AtlasA MeasureTheory ProbabilityTheory
noncomputable section
open Classical

def fieldProgram (P : List Op) := rational P ∧ onlyBits P ∧ ∀ i j, Op.base (.sqrt i j)∉P

/-- A real array is accessible by integer address. The integer address registers
are unbounded naturals; the finite program has no access to digits of real cells. -/
def unboundedChance (P : List Op) (n : Nat) (z : List ℝ) (t : Nat) (ok : List Nat → Prop) : ℝ :=
  let input := Cell.idx n :: z.map Cell.real
  avg (fun r : Cube t => if ∃ o, ok o ∧
    eRun P input (fun _ _ => true) (finiteTape r false) (fun _ => 0) t 0 {} =
      some (o.map Cell.idx) then 1 else 0)

def randomAssignment : Prop := ∃ (p : List Op) (a b : ℕ) (η : ℕ → ℝ),
  fieldProgram p ∧ (∀ n, 0 ≤ η n) ∧ (∀ ζ : ℝ, 0 < ζ → ∃ N, ∀ n ≥ N, η n < ζ) ∧
  let experiment (n t : ℕ) (z : (Fin n × Fin n × Fin n) → ℝ) (ok : List ℕ → Prop) :=
    unboundedChance p n ((List.ofFn fun i => (List.ofFn fun j =>
      (List.ofFn fun k => z (i,j,k))).flatten).flatten) t ok
  (∀ n ≥ 1, ∀ z, (∀ e, 0 ≤ z e) → experiment n (poly a b n) z (fun o =>
    ∃ u v : Equiv.Perm (Fin n), o=permList u++permList v) = 1) ∧
  ∀ ζ : ℝ, 0 < ζ → ∃ N, ∀ n ≥ max N 1, (1-ζ) ≤ ∫ z,
    experiment n (poly a b n) z (fun o => ∃ u v : Equiv.Perm (Fin n), o=permList u++permList v ∧
      ∀ h j : Equiv.Perm (Fin n), (∑ i, z (i,u i,v i)) ≤ (1+η n)*(∑ i, z (i,h i,j i)))
    ∂independentLaw (volume.withDensity (fun x => if 0 ≤ x then ENNReal.ofReal (Real.exp (-x)) else 0))

def randomTSP : Prop := ∃ (p : List Op) (a b : ℕ), fieldProgram p ∧
  ∀ (n : ℕ) (hn : 2 ≤ n),
  let good (d : (Fin n × Fin n) → ℝ) (o : List ℕ) := ∃ u : Equiv.Perm (Fin n), o=permList u ∧
    ∀ v, tourCost (by omega : 0<n) (fun i j => d (i,j)) u ≤ tourCost (by omega : 0<n) (fun i j => d (i,j)) v
  let sample (d : (Fin n × Fin n) → ℝ) (t : ℕ) (ok : List ℕ → Prop) :=
    unboundedChance p n ((List.ofFn fun i =>
      (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten) t ok
  (∀ (d : (Fin n × Fin n) → ℝ) (t : ℕ) (r : Cube t) (out : List Cell),
    let input := Cell.idx n :: ((List.ofFn fun i =>
      (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten).map Cell.real
    eRun p input (fun _ _ => true) (finiteTape r false) (fun _ => 0) t 0 {} = some out →
      ∃ o, out = o.map Cell.idx ∧ good d o) ∧
  (∀ ζ : ℝ, 0 < ζ → ∃ t, 1-ζ ≤ ∫ d, sample d t (good d) ∂independentLaw unitLaw) ∧
  (∀ ζ : ℝ, 0 < ζ → ∃ N : ℕ, ∀ m ≥ max 2 N, 1-ζ ≤
   ∫ d : (Fin m × Fin m) → ℝ, unboundedChance p m
      ((List.ofFn fun i => (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten) (poly a b m)
      (fun _ => True) ∂independentLaw unitLaw)

end
end Atlas500.GroupC.UnboundedReal
