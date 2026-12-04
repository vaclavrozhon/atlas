import GroupD.BitMachine
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Perm
import Mathlib.Data.ZMod.Basic
import Mathlib.Order.Filter.AtTopBot.Tendsto

namespace TCS500.Full.D
open Filter
noncomputable section
open scoped BigOperators

/-- The common pairwise intersection may be empty. -/
def sunflower : Prop := ∀ r : Nat, 3 ≤ r → ∃ C : ℝ, 1 ≤ C ∧
  ∀ n k : Nat, 1 ≤ k → ∀ F : Finset (Finset (Fin n)), (∀ S ∈ F, S.card = k) →
  C ^ k < F.card → ∃ (s : Fin r → Finset (Fin n)) (core : Finset (Fin n)),
  Function.Injective s ∧ (∀ i, s i ∈ F) ∧ ∀ i j, i ≠ j → s i ∩ s j = core

def balanceOrder : Prop := ∀ n : Nat, 2 ≤ n → ∀ rel : Fin n → Fin n → Prop,
  (∀ a, rel a a) → (∀ a b, rel a b → rel b a → a=b) → (∀ a b c, rel a b → rel b c → rel a c) →
  (∃ a b, ¬rel a b ∧ ¬rel b a) →
  let ext := fun L : Equiv.Perm (Fin n) => ∀ a b, a ≠ b → rel a b → L a < L b
  ∃ a b, ¬rel a b ∧ ¬rel b a ∧
    let e := countTrue ext
    let f := countTrue (fun L => ext L ∧ L a < L b)
    e ≤ 3*f ∧ 3*f ≤ 2*e

def monochrome (N n : Nat) (edge : Fin N → Fin N → Bool) :=
  ∃ (S : Finset (Fin N)) (color : Bool), S.card = n ∧ ∀ i ∈ S, ∀ j ∈ S, i < j → edge i j = color

def ramseyN (n : Nat) : Nat := sInf {N | ∀ color, monochrome N n color}
/-- A submission specifies an independently specified real approximation, or none for divergence. -/
def ramseyBase (answer : Option ℝ) : Prop :=
  let converges := fun b : ℝ => Tendsto (fun n : Nat => (ramseyN n : ℝ) ^ (1/(n:ℝ))) atTop (nhds b)
  match answer with | none => ¬∃ b, converges b | some a => ∃ b, converges b ∧ |a-b| ≤ 1/100

def hadamard : Prop := ∀ n : Nat, 1 ≤ n → ∃ h : Fin (4*n) → Fin (4*n) → ℝ,
  (∀ i j, h i j = 1 ∨ h i j = -1) ∧ ∀ i j, ∑ k, h i k * h j k = if i=j then (4*(n:ℝ)) else (0:ℝ)

def rota : Prop := ∀ E n : Nat, 0 < n → ∀ ind : Finset (Fin E) → Prop,
  ind ∅ → (∀ a b, a ⊆ b → ind b → ind a) →
  (∀ a b, ind a → ind b → a.card < b.card → ∃ x ∈ b, x ∉ a ∧ ind (insert x a)) →
  (∀ a, ind a → a.card ≤ n) → ∀ row : Fin n → Finset (Fin E),
  (∀ i, (row i).card = n ∧ ind (row i)) → ∃ m : Fin n → Fin n → Fin E,
  (∀ i, Finset.univ.image (m i) = row i) ∧
  ∀ j, Function.Injective (fun i => m i j) ∧ ind (Finset.univ.image (fun i => m i j))

def capMax (n : Nat) := sSup {m : Nat | ∃ S : Finset (Fin n → ZMod 3), S.card=m ∧
  ∀ x ∈ S, ∀ y ∈ S, ∀ z ∈ S, x+y+z=0 → x=y ∧ y=z}

def capExponent (q : ℚ) : Prop := ∃ g : ℝ, |(q:ℝ)-g| ≤ 1/100 ∧
  Tendsto (fun n : Nat => Real.log (capMax n) / Real.log 3 / n) atTop (nhds g)

def nivat : Prop := ∀ A : Nat, 0 < A → ∀ c : Int × Int → Fin A,
  (∃ m n : Nat, 0 < m ∧ 0 < n ∧
    countTrue (fun f : Fin m → Fin n → Fin A => ∃ u v : Int, ∀ i j, f i j = c (u + i.val,v+j.val)) ≤ m*n) →
  ∃ u v : Int, (u≠0 ∨ v≠0) ∧ ∀ x y, c (x+u,y+v)=c (x,y)

def lonelyRunner : Prop := ∀ k : Nat, 1 ≤ k → ∀ v : Fin k → Nat,
  (∀ i, 0 < v i) → Function.Injective v → ∃ t : ℝ, 0 ≤ t ∧
  ∀ i (z : Int), 1/(k+1:ℝ) ≤ |t*(v i:ℝ)-(z:ℝ)|

end
end TCS500.Full.D
