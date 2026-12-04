import GroupB.ExtendedArithmetic

namespace Atlas500.B.Extended
open Atlas500.B
noncomputable section
open Classical

/-- Each invocation has only the public parameters and the observations already requested.
It replays its finite prefix of the same private random tape. Recomputing a polynomial-time
algorithm after each observation incurs at most polynomial overhead and preserves its stopping rule. -/
def graphInput {p T} (d r : Nat) (κ : ℚ) (j : Nat) (z : Entries T p ℝ) : List Cell :=
  let header := tuple [unary p,unary d,encRat κ,unary r,unary j]
  (header.map fun b => Cell.idx (if b then 1 else 0)) ++
  ((List.finRange T).take j).flatMap (fun i => (List.ofFn (z i)).map Cell.real)

def graphStop {p T} (P : List Op) (d r : Nat) (κ : ℚ) (z : Entries T p ℝ) (b : Cube T)
    (j : Nat) (G : Fin p → Fin p → Bool) : Prop :=
  let response := fun t =>
    let w := graphInput d r κ t z
    eRun P w (fun _ a => a≤(T+w.length+2)^3) (finiteTape b false) (fun _ => 0) T 0 {}
  j≤T ∧ (∀ i<j, response i=some [.idx 0]) ∧
    response j=some (.idx 1 :: (List.finRange p).flatMap fun i =>
      (List.ofFn (G i)).map fun v => Cell.idx (if v then 1 else 0))

def optimalGaussianGraph : Prop := ∃ (P : List Op) (C B a : Nat), 1≤C ∧ 1≤B ∧ 1≤a ∧
  rational P ∧ onlyBits P ∧ (∀ i j, Op.base (.sqrt i j)∉P) ∧
  ∀ p d r : Nat, 2≤p → 1≤d → d<p → 2≤r → ∀ κ : ℚ, 0<κ → κ<1 →
    let T := polyBound B a (p+d+⌈κ⁻¹⌉₊+r+(encRat κ).length)
    (∀ z : Entries T p ℝ, ∀ b : Cube T, ∃ j G, graphStop P d r κ z b j G ∧
      (∀ i, G i i=false) ∧ (∀ i h, G i h=G h i) ∧
      (∀ m, minimSamples p d r κ m → j≤C*m)) ∧
    ∀ (u : Vec p) (S : SqR p), admissibleCov d κ S → batch T (gaussian u S) (fun z => frac (fun b =>
      ∃ j, graphStop P d r κ z b j (graphCov S))) ≥ 1-(1/2:ℝ)^r
end
end Atlas500.B.Extended
