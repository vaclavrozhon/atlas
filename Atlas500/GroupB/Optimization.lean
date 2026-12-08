import Mathlib.MeasureTheory.Measure.Real
import GroupB.Models
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.Complex.Basic

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
abbrev Vec (n : ℕ) := Fin n → ℝ
abbrev Entries (m n : ℕ) (α : Type) := Fin m → Fin n → α
def dot {n} (x y : Vec n) := ∑ i, x i * y i
def lengthE {n} (x : Vec n) := Real.sqrt (dot x x)
def distanceE {n} (x y : Vec n) := lengthE (x-y)
def matWord {m n α} (enc : α → Word) (A : Entries m n α) := encNat m ++ encNat n ++ vector (vector enc) A
structure Fraction where
  num : ℤ
  den : ℕ
  deriving DecidableEq
def Fraction.val (r : Fraction) : ℚ := r.num / ((r.den+1 : ℕ) : ℚ)
def Fraction.encode (r : Fraction) := encInt r.num ++ encNat (r.den+1)
def tcs7264 : Prop := ∃ (M : TM) (C c : ℕ), C ≥ 1 ∧ c ≥ 1 ∧ ∀ (m n : ℕ)
  (Q : Entries m n Fraction) (b : Fin m → Fraction),
  let w := matWord Fraction.encode Q ++ vector Fraction.encode b
  ∃ bit : Bool, det M w (2^(C*n)*(w.length+1)^c) = some [bit] ∧
    (bit = true ↔ ∃ x : Fin n → ℤ, ∀ i, ∑ j, (Q i j).val * (x j : ℚ) ≤ (b i).val)

def tcs7231 : Prop := ∃ (M : TM) (B k : ℕ), B ≥ 1 ∧ k ≥ 1 ∧ ∀ n ≥ 1,
  ∀ (A : Matrix (Fin n) (Fin n) ℚ) (q : Fin n → ℚ),
    let input := encNat n ++ vector (vector encRat) A ++ vector encRat q
    ∃ out, det M input (polyBound B k input.length) = some out ∧
      ((∀ S : Finset (Fin n), S.Nonempty → 0 < (A.submatrix (fun i : S => i.val) (fun i : S => i.val)).det) →
        ∃ z w : Fin n → ℚ, out = vector encRat z ++ vector encRat w ∧
          ∀ i, w i = (∑ j, A i j*z j) + q i ∧ 0 ≤ z i ∧ 0 ≤ w i ∧ z i*w i = 0)

def tcs7438 : Prop := ∀ Δ : ℕ, Δ ≥ 1 → ∃ (M : TM) (B k : ℕ), ∀ m n
  (A : Matrix (Fin m) (Fin n) ℤ) (b : Fin m → ℤ) (c : Fin n → ℤ),
  (∀ r, ∀ (row : Fin r ↪ Fin m) (col : Fin r ↪ Fin n), |(A.submatrix row col).det| ≤ (Δ : ℤ)) →
  let input := matWord encInt A ++ vector encInt b ++ vector encInt c
  let feasible := fun (x : Fin n → ℤ) => ∀ i, ∑ j, A i j*x j ≤ b i
  let cost := fun (x : Fin n → ℤ) => ∑ j, c j*x j
  ∃ out, det M input (polyBound B k input.length) = some out ∧
    ((out = [false] ∧ ¬∃ x, feasible x) ∨ (out = [true,false] ∧ ∀ K : ℤ, ∃ x, feasible x ∧ cost x < K) ∨
      ∃ x, out = [true,true] ++ vector encInt x ++ encInt (cost x) ∧ feasible x ∧ ∀ y, feasible y → cost x ≤ cost y)

def tcs7439 : Prop := ∃ C : ℝ, 0 < C ∧ ∀ n ≥ 1, ∀ K : Set (Vec n), IsCompact K → Convex ℝ K →
  (interior K).Nonempty → (∀ z : Fin n → ℤ, (fun i => (z i : ℝ)) ∉ interior K) →
  sInf {w : ℝ | ∃ z : Fin n → ℤ, z ≠ 0 ∧ let h := fun x => dot (fun i => (z i : ℝ)) x
    w = sSup (h '' K) - sInf (h '' K)} ≤ C*n

def cNorm {n} (x : Fin n → ℂ) := Real.sqrt (∑ i, Complex.normSq (x i))
def applyMatrix {n} (A : Entries n n ℂ) (x : Fin n → ℂ) (i : Fin n) := ∑ j, A i j*x j
def tcs6579 : Prop := ∀ n ≥ 1, ∀ (A : Matrix (Fin n) (Fin n) ℂ) (m : ℕ) (p : Fin (m+1) → ℂ),
  let B : Matrix (Fin n) (Fin n) ℂ := ∑ j, p j • A^j.val
  ∀ x : Fin n → ℂ, cNorm x = 1 → ∃ y : Fin n → ℂ, cNorm y = 1 ∧
    cNorm (applyMatrix B x) ≤ 2*‖∑ j, p j*(∑ i, (star (y i))*(applyMatrix A y i))^j.val‖

def submodular {n} (f : Finset (Fin n) → ℝ) := ∀ A B, f (A∪B) + f (A∩B) ≤ f A + f B
def tcs6483 : Prop := ∀ C : ℝ, ∃ N : ℕ, ∀ n ≥ N, ∀ t : ℕ,
  ∀ (Ω : Type) [MeasurableSpace Ω] (μ : MeasureTheory.Measure Ω), μ Set.univ=1 →
  ∀ trees : Ω → Tree (Finset (Fin n)) ℝ (Finset (Fin n)) t,
  (∀ f, submodular f →
    let success := {r | ∀ S, f (answer f (trees r)) ≤ f S}
    MeasurableSet success ∧ μ.real success ≥ 2/3) → (t:ℝ) > C*n

def tcs7298 : Prop := ∃ (M : TM) (b k : ℕ) (C : ℝ), C ≥ 1 ∧ ∀ m n r,
  1 ≤ m → 1 ≤ n → r ≤ min m n → ∀ raw : Entries m n Fraction,
    let A := fun i j => (raw i j).val
    let w := encNat m ++ encNat n ++ encNat r ++ vector (vector Fraction.encode) raw
    let factors := fun (U : Entries m r ℚ) (V : Entries r n ℚ) => vector (vector encRat) U ++ vector (vector encRat) V
    (∀ coins, ∃ U V, clocked M b k w coins = some (factors U V)) ∧ frac (fun coins =>
      ∃ (U : Entries m r ℚ) (V : Entries r n ℚ), clocked M b k w coins = some (factors U V) ∧
      ∀ (X : Entries m r ℝ) (Y : Entries r n ℝ),
        (∑ i, ∑ j, |(A i j : ℝ) - ∑ h, (U i h : ℝ)*(V h j : ℝ)|) ≤ C*∑ i, ∑ j, |(A i j : ℝ) - ∑ h, X i h*Y h j|) ≥ 2/3
end
end Atlas500.B
