import GroupB.ExtendedArithmetic

namespace Atlas500.B.Extended
open Atlas500.B
noncomputable section
open Classical

def graphAnswer {p : ℕ} (G : Fin p → Fin p → Bool) : List ℝ :=
  (List.ofFn fun i => List.ofFn fun j => if G i j then (1:ℝ) else 0).flatten

def optimalGaussianGraph : Prop :=
  ∃ (P : List ArithmeticMachine.Instruction) (C B a width : ℕ), 0 < width ∧ 1≤C ∧ 1≤B ∧ 1≤a ∧
  ∀ p d r : Nat, 2≤p → 1≤d → d<p → 2≤r → ∀ κ : ℚ, 0<κ → κ<1 →
    let header := tuple [unary p,unary d,encRat κ,unary r]
    let params := header.map fun b => if b then (1:ℝ) else 0
    let T := polyBound B a (p+d+⌈κ⁻¹⌉₊+r+(encRat κ).length)
    let run := fun (z : Entries T p ℝ) (coins : Cube T) (cap : ℕ) =>
      sampleRun P (.sized width true false) false p params (fun i => List.ofFn (z i)) coins cap
    (∀ z coins, ∃ G : Fin p → Fin p → Bool, run z coins T = some (graphAnswer G) ∧
      (∀ i, G i i=false) ∧ (∀ i j, G i j=G j i) ∧
      (∀ m, minimSamples p d r κ m → run z coins (C*m) = some (graphAnswer G))) ∧
    ∀ (u : Vec p) (S : SqR p), admissibleCov d κ S → batch T (gaussian u S) (fun z => frac (fun coins =>
      run z coins T = some (graphAnswer (graphCov S)))) ≥ 1-(1/2:ℝ)^r

end
end Atlas500.B.Extended
