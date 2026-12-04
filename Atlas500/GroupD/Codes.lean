import GroupD.BitMachine
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Order.LiminfLimsup

namespace TCS500.Full.D
noncomputable section
open scoped BigOperators
abbrev Word (n : Nat) := Fin n → Bool

def hamming {n} (x y : Word n) := countTrue (fun i => x i ≠ y i)
def separated {n} (C : Finset (Word n)) (δ : ℝ) := C.Nonempty ∧
  ∀ x ∈ C, ∀ y ∈ C, x≠y → δ*n ≤ (hamming x y:ℝ)
def linearCode {n} (C : Finset (Word n)) := (fun _ => false) ∈ C ∧
  ∀ x ∈ C, ∀ y ∈ C, (fun i => xor (x i) (y i)) ∈ C

def lg (x : ℝ) := Real.log x / Real.log 2
def codeRate (δ : ℝ) (linear : Bool) : ℝ := Filter.limsup (fun n : Nat =>
  sSup {r : ℝ | ∃ C : Finset (Word n), separated C δ ∧ (linear = true → linearCode C) ∧ r = lg C.card / n}) Filter.atTop

def binaryRate (g : ℝ → ℝ) : Prop := ∀ δ, 0 < δ → δ < 1/2 → |g δ - codeRate δ false| ≤ 1/100
def nonlinearGap : Prop := ∃ δ : ℝ, 0 < δ ∧ δ < 1/2 ∧ codeRate δ true < codeRate δ false

def gvGap : Prop := ∃ δ η : ℝ, 0 < δ ∧ δ < 1/2 ∧ 0 < η ∧ ∀ N : Nat, 1 ≤ N → ∃ n, N ≤ n ∧
  ∃ C : Finset (Word n), separated C δ ∧ 1 + δ*lg δ + (1-δ)*lg (1-δ) + η ≤ lg C.card / n

def deletionRate (q : ℝ) : Prop :=
  let ach := {p : ℝ | 0 ≤ p ∧ p ≤ 1 ∧ ∃ r : ℝ, 0 < r ∧ r ≤ 1 ∧ ∀ N : Nat, 1 ≤ N → ∃ n, N ≤ n ∧
    ∃ C : Finset (Word n), C.Nonempty ∧ (2:ℝ)^(r*n) ≤ C.card ∧ ∀ x ∈ C, ∀ y ∈ C, x ≠ y →
    ∀ s : Bits, s.Sublist (allFin x) → s.Sublist (allFin y) → s.length + ⌊p*n⌋₊ < n}
  |q-sSup ach| ≤ 1/100

/-- Index each outcome by an atom, so arbitrary real probabilities and randomized decoders are included. -/
def law {α : Type} [Fintype α] (p : α → ℝ) := (∀ x, 0 ≤ p x) ∧ ∑ x, p x = 1

def maskTrace {n} (x z : Word n) : Bits := ((List.finRange n).filter fun i => z i).map x

def traceSamples : Prop := ∀ δ : ℝ, 0 < δ → δ < 1 → ∃ K a : Nat, 0 < a ∧ ∀ n : Nat, 2 ≤ n →
  ∃ m : Nat, m ≤ K*n^a ∧ ∃ dec : (Fin m → Bits) → Word n → ℝ,
    (∀ obs, law (dec obs)) ∧ ∀ x : Word n,
    2/3 ≤ ∑ mask : Fin m → Word n, (∏ j, ∏ i, if mask j i then 1-δ else δ) *
      dec (fun j => maskTrace x (mask j)) x

inductive QueryTree (I : Type) where
  | leaf (b : Bool)
  | query (i : I) (no yes : QueryTree I)

def QueryTree.depth {I} : QueryTree I → Nat
  | .leaf _ => 0 | .query _ a b => 1+max a.depth b.depth

def QueryTree.read {I} (f : I → Bool) : QueryTree I → Bool
  | .leaf b => b | .query i a b => if f i then b.read f else a.read f

/-- Finite mixture suffices because the input-coordinate set, labels and depth are finite. -/
def testTree {I : Type} (t : Nat) (spec : (I → Bool) → Bool → Prop) :=
  ∃ (m : Nat) (p : Fin m → ℝ) (a : Fin m → QueryTree I), law p ∧ (∀ j, (a j).depth ≤ t) ∧
  ∀ f b, spec f b → 2/3 ≤ ∑ j, if (a j).read f = b then p j else 0

def localDecode : Prop := ∃ (q : Nat) (C d δ : ℝ), 1 ≤ q ∧ 1 ≤ C ∧ 1 ≤ d ∧ 0 < δ ∧ δ < 1/2 ∧
  ∀ k : Nat, 1 ≤ k → ∃ n, k ≤ n ∧ (n:ℝ) ≤ C*(k:ℝ)^d ∧ ∃ enc : Word k → Word n,
    Function.Injective enc ∧ ∀ i, testTree q (fun z b => ∃ x, (hamming z (enc x):ℝ) < δ*n ∧ x i=b)

def monoDist {n} (f : Word n → Bool) : ℝ := sInf {d | ∃ g : Word n → Bool, Monotone g ∧
  d = (countTrue (fun x => f x ≠ g x):ℝ)/2^n}

def tolerantMono : Prop := ∀ a b : ℚ, 0 < a → a < b → b ≤ 1/2 → ∃ C q : Nat, ∀ n : Nat, 1 ≤ n →
  testTree (C*(n+1)^q) (fun (f : Word n → Bool) v => (v=true ∧ monoDist f ≤ (a:ℝ)) ∨ (v=false ∧ (b:ℝ) ≤ monoDist f))

end
end TCS500.Full.D
