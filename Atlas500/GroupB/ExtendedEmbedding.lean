import GroupB.ExtendedArithmetic

namespace Atlas500.B.Extended
open Atlas500.B MeasureTheory
open scoped BigOperators ENNReal
noncomputable section
open Classical
def intervalProb (P : List Op) (input : List Cell) (cap : ℕ → ℕ → Bool) (E : List Cell → Prop) (t : ℕ) :=
  frac (fun s : Cube t => ∃ v, eRun P input cap (finiteTape s false) (fun _=>0) t 0 {}=some v ∧ E v)
def sparseInput {d} (k : ℕ) (v : List Cell) (x : Vec d) (l : List (Fin d)) :=
  [Cell.idx d,.idx k,.idx l.length,.idx v.length]++l.flatMap (fun i => [.idx i.val,.real (x i)])++v
def jlFull : Prop := ∃ (S P : List Op) (a b w q : ℕ) (C D : ℝ), rational S ∧ rational P ∧ onlyBits S ∧ onlyBits P ∧
  0<C ∧ 0<D ∧ ∀ d≥1, ∀ ε δ : ℝ, 0<ε → ε<1/2 → 0<δ → δ<1/2 → ∃ k : ℕ,
  1≤k ∧ k≤d ∧ k≤⌈C*ε^(-2:ℤ)*logtwo (1/δ)⌉₊ ∧
  let pub := [Cell.idx d,.real ε,.real δ]
  let size := d+⌈1/ε⌉₊+⌈logtwo (1/δ)⌉₊
  let sc := fun (j v : ℕ) => decide (v≤(size+j+2)^w)
  let complete := fun t => intervalProb S pub sc (fun _=>True) t
  let app := fun (v : List Cell) (x : Vec d) (l : List (Fin d)) =>
    let input := sparseInput k v x l
    let T := ⌊D*(l.length+k)*(logtwo (d+2))^q⌋₊
    eRun P input (fun j u => decide (u≤(d+input.length+j+2)^w)) (fun _=>false) (fun _=>0) T 0 {}
  let linear := fun v (A : Entries k d ℝ) => ∀ x l, l.Nodup → (∀ i, i∈l ↔ x i≠0) →
    app v x l=some ((List.ofFn (rmat A x)).map Cell.real)
  (∑' t : ℕ, ENNReal.ofReal (1-complete t)) ≤ (polyBound a b size : ℝ≥0∞) ∧
  (∀ t, ∀ r : Cube t, ∀ v, eRun S pub sc (finiteTape r false) (fun _=>0) t 0 {}=some v → v.head?=some (Cell.idx k) ∧ ∃ A, linear v A) ∧
  ∀ x : Vec d, 1-δ ≤ sSup {p : ℝ | ∃ t : ℕ, p=intervalProb S pub sc (fun v => ∃ A, linear v A ∧
    (1-ε)*lengthE x ≤ lengthE (rmat A x) ∧ lengthE (rmat A x) ≤ (1+ε)*lengthE x) t}
end
end Atlas500.B.Extended
