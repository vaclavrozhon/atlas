import GroupB.Numerical
import GroupB.Statistical
import GroupB.ArithmeticCircuits
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

namespace Atlas500.B
open scoped BigOperators
open MeasureTheory
noncomputable section
open Classical
abbrev SqR (n : ℕ) := Matrix (Fin n) (Fin n) ℝ
def gaussian {n} (u : Vec n) (S : SqR n) (x : Vec n) : ℝ :=
  Real.exp (-dot (x-u) (rmat S⁻¹ (x-u))/2)/(Real.sqrt (2*Real.pi)^n*Real.sqrt S.det)
def standard {n} (x : Vec n) := Real.exp (-dot x x/2)/(Real.sqrt (2*Real.pi)^n)
def covOK {n} (S : SqR n) := (∀ i j, S i j=S j i) ∧ ∀ v : Vec n, v≠0 → 0<dot v (rmat S v)
def batch {n : ℕ} (m : ℕ) (density : Vec n → ℝ) (f : Entries m n ℝ → ℝ) :=
  ∫ z, ((∏ i, density (fun j => z (i,j)))*f (fun i j => z (i,j))) ∂(leb (Fin m × Fin n))

def sphereMix {k n : ℕ} (w : Fin k → ℝ) (u : Fin k → Vec n) (s : Fin k → ℝ) (x : Vec n) :=
  ∑ i, w i*standard (fun j => (x j-u i j)/s i)/(s i)^n
def mixWord {k n : ℕ} (w : Fin k → ℝ) (u : Fin k → Vec n) (s : Fin k → ℝ) :=
  List.ofFn w++rlist u++List.ofFn s
/-- A request loads one independent row and charges one operation per entry. The next
request uses the next row of the product distribution, even on adaptive stopping paths. -/
def sampleRun {t : ℕ} (P : List ArithmeticMachine.Instruction) (model : ArithmeticMachine.Addresses)
    (sqrt : Bool) (n : ℕ) (args : List ℝ) (z : Fin t → List ℝ) (r : Cube t) (cap : ℕ := t) :=
  ArithmeticMachine.compute ⟨.rational, model, sqrt, true⟩ P n args t
    (fun j => if h : j < t then r ⟨j,h⟩ else false)
    (some (fun j => if h : j < t ∧ j < cap then some (z ⟨j,h.1⟩) else none))

def tcs3391 : Prop := ∃ (P : List ArithmeticMachine.Instruction) (c : ℝ) (B a width : ℕ), 0 < width ∧ 1 ≤ B ∧ 1 ≤ a ∧ c≥1 ∧
  ∀ k n s R t : ℕ, k≥3 → n≥1 → s≥k → R≥1 → t≥3 →
  ∀ (w : Fin k → ℝ) (u : Fin k → Vec n) (σ : Fin k → ℝ), distribution w →
  (∀ i, 1/(s:ℝ)≤w i ∧ 0<σ i) → (∀ i j, σ i≤R*σ j) →
  (∀ i j, i≠j → c*max (σ i) (σ j)*Real.sqrt (Real.log (s*R)) ≤ distanceE (u i) (u j)) →
  let T := polyBound B a (n+k+s+R+t)
  let run := fun (z : Entries T n ℝ) => fun r => sampleRun P (.sized width true false) true n [n,k,s,R,t] (fun i => List.ofFn (z i)) r
  (∀ z r, (run z r).isSome) ∧ batch T (sphereMix w u σ) (fun z => frac (fun r =>
    ∃ (v : Fin k → ℝ) (p : Fin k → Vec n) (h : Fin k → ℝ), run z r=some (mixWord v p h) ∧
    ∃ π : Equiv.Perm (Fin k), ∀ i, |v (π i)-w i| ≤ w i/t ∧ distanceE (p (π i)) (u i) ≤ σ i/t ∧
      |h (π i)-σ i| ≤ σ i/(t*Real.sqrt n))) ≥ 2/3

def mixOK {k n} (w : Vec k) (S : Fin k → SqR n) := distribution w ∧ ∀ i, covOK (S i)
def mixDensity {k n} (w : Vec k) (u : Fin k → Vec n) (S : Fin k → SqR n) (x : Vec n) := ∑ i, w i*gaussian (u i) (S i) x
def fullMixWord {k n} (w : Vec k) (u : Fin k → Vec n) (S : Fin k → SqR n) := List.ofFn w++rlist u++(List.ofFn (fun i => rlist (S i))).flatten
def tcs5443 : Prop := ∃ P : List ArithmeticMachine.Instruction, ∀ t : ℕ, t≥3 → ∃ B a : ℕ, ∀ k n : ℕ, k≥1 → n≥1 →
  let T := polyBound B a (k+n)
  let run := fun (z : Entries T n ℝ) => fun r => sampleRun P .tape true n (((encNat n ++ encNat k ++ encNat t).map fun b => if b then 1 else 0)) (fun i => List.ofFn (z i)) r
  (∀ z r, ∃ v p h, mixOK v h ∧ run z r=some (@fullMixWord k n v p h)) ∧
  ∀ (w : Vec k) u S, mixOK w S → batch T (mixDensity w u S) (fun z => frac (fun r => ∃ v p h, mixOK v h ∧
    run z r=some (@fullMixWord k n v p h) ∧ (∫ x, |mixDensity w u S x - mixDensity v p h x| ∂(leb (Fin n)))/2 ≤ 1/(t:ℝ))) ≥ 2/3

def riskG {n} (f h : Vec n → Bool) := ∫ x, standard x*indicator (f x≠h x) ∂(leb (Fin n))
def tcs4592 : Prop := ∃ (P : List ArithmeticMachine.Instruction) (K C : ℝ) (width : ℕ), 0 < width ∧ K>0 ∧ C>0 ∧
  ∀ (n : ℕ) (t : ℚ), 2≤n → 3≤t → ∀ f : Vec n → Bool, Measurable f →
    let T := ⌊K*(n:ℝ)^(C*logtwo t)⌋₊
    let run := fun (z : Entries T n ℝ) => fun r => sampleRun P (.sized width true false) false n [n,t]
      (fun i => List.ofFn (z i) ++ [if f (z i) then (1:ℝ) else -1]) r
    (∀ z r, ∃ g o, Extended.testOK n g o ∧ run z r=some (Extended.testCode g o)) ∧
    batch T standard (fun z => frac (fun r => ∃ g o, Extended.testOK n g o ∧
      run z r=some (Extended.testCode g o) ∧ ∀ w b,
      riskG f (Extended.evalTest g o) ≤ riskG f (fun x => decide (0≤dot w x+b))+1/(t:ℝ))) ≥ 2/3

def perceptron (κ : ℚ) := sSup (insert (0:ℝ) {a | ∃ α : ℚ, 0<α ∧ a=(α:ℝ) ∧
  ∃ (P : List ArithmeticMachine.Instruction) (B k : ℕ), 1 ≤ B ∧ 1 ≤ k ∧
    let outcome := fun (n : ℕ) (z : Entries ⌊a*n⌋₊ n ℝ) (r : Cube (polyBound B k n)) =>
      ArithmeticMachine.compute ⟨.rational, .addOnly, false, true⟩ P n
        ([(n:ℝ),⌊a*n⌋₊]++rlist z) (polyBound B k n)
        (fun j => if h : j < polyBound B k n then r ⟨j,h⟩ else false)
    let signs := fun {n : ℕ} (s : Cube n) (i : Fin n) => if s i then (1:ℝ) else -1
    (∀ n ≥ 1, ∀ z r, outcome n z r = some [] ∨ ∃ s : Cube n, outcome n z r = some (List.ofFn (signs s))) ∧
    ∀ ε : ℝ, ε>0 → ∃ N : ℕ, ∀ n ≥ N,
      batch ⌊a*n⌋₊ standard (fun z => frac (fun r => ∃ s : Cube n,
        outcome n z r = some (List.ofFn (signs s)) ∧ ∀ i, |dot (z i) (signs s)| ≤ κ*Real.sqrt n)) ≥ 1-ε})
def tcs5011 : Prop := ∃ (C : ℝ) (a : ℕ) (k₀ : ℝ), 1≤C ∧ 0<k₀ ∧ k₀≤1/2 ∧
  ∀ κ : ℚ, 0<κ → (κ:ℝ)≤k₀ →
    (κ:ℝ)^2/(C*(Real.log (1/(κ:ℝ)))^a) ≤ perceptron κ ∧ perceptron κ ≤ C*(κ:ℝ)^2*(Real.log (1/(κ:ℝ)))^a

def graphCov {p} (S : SqR p) (i j : Fin p) := decide (i≠j ∧ S⁻¹ i j≠0)
def admissibleCov {p} (d : ℕ) (κ : ℚ) (S : SqR p) := covOK S ∧ ∀ i,
  (Finset.univ.filter (fun j => graphCov S i j)).card ≤ d ∧
  ∀ j, graphCov S i j=true → κ*Real.sqrt (S⁻¹ i i*S⁻¹ j j) ≤ |S⁻¹ i j|
def minimSamples (p d r : ℕ) (κ : ℚ) (m : ℕ) := ∃ K : Entries m p ℝ → (Fin p → Fin p → Bool) → ℝ,
  (∀ z, distribution (K z)) ∧ (∀ g, Measurable (fun z => K z g)) ∧ ∀ u S, admissibleCov d κ S →
    batch m (gaussian u S) (fun z => K z (graphCov S)) ≥ 1-(1/2:ℝ)^r
def tcs5119 : Prop := ∃ (P : List ROp) (M : Word → Word) (C B a : ℕ), ratProg P ∧ FP M ∧ 1≤C ∧
  ∀ p d r : ℕ, 2≤p → 1≤d → d<p → 2≤r → ∀ κ : ℚ, 0<κ → κ<1 → ∃ m : ℕ,
    M (tuple [unary p,unary d,unary r,encRat κ])=unary m ∧
    (∀ m', minimSamples p d r κ m' → m≤C*m') ∧
    let T := polyBound B a (p+d+⌈κ⁻¹⌉₊+r+(encRat κ).length)
    let run := fun (z : Entries m p ℝ) => runR P ([(p:ℝ),d,κ,r,m]++rlist z) T
    (∀ z s, (run z s).isSome) ∧ ∀ u S, admissibleCov d κ S → batch m (gaussian u S) (fun z =>
      frac (fun s => run z s=some (rlist (fun i j => if graphCov S i j then (1:ℝ) else 0)))) ≥ 1-(1/2:ℝ)^r
end
end Atlas500.B
