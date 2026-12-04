import GroupB.Models
import Mathlib.Data.Finset.Union

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

abbrev Family (n : ℕ) := Finset (Finset (Fin n))
def clutter {n} (F : Family n) : Prop := ∀ A ∈ F, ∀ B ∈ F, A ⊆ B → A = B
def minorStep {n} (F G : Family n) : Prop := ∃ v : Fin n,
  G = F.filter (fun A => v ∉ A) ∨
  let H := F.image (fun A => A.erase v)
  G = H.filter (fun A => ∀ B ∈ H, B ⊆ A → B = A)
def packingEquality {n} (F : Family n) (w : Fin n → ℕ) : Prop :=
  ∃ (T : Finset (Fin n)) (y : Finset (Fin n) → ℕ),
    (∀ A ∈ F, (A ∩ T).Nonempty) ∧ (∀ i, ∑ A ∈ F.filter (fun A => i ∈ A), y A ≤ w i) ∧
    ∑ i ∈ T, w i = ∑ A ∈ F, y A
/-- Equality of feasible primal and dual integer values is an optimum certificate by weak duality. -/
def tcs7227 : Prop := ∀ n (F : Family n), clutter F → ∅ ∉ F →
  (∀ G, Relation.ReflTransGen minorStep F G → ∅ ∉ G → packingEquality G (fun _ => 1)) →
  ∀ w, packingEquality F w

def connected {n} (r : Fin n → Fin n → Prop) := ∀ x y, Relation.ReflTransGen r x y
def tcs7226 : Prop := ∀ n m (tail head : Fin m → Fin n), (∀ e, tail e ≠ head e) →
  let arc := fun x y => ∃ e, tail e = x ∧ head e = y
  let cuts := fun (S : Finset (Fin n)) => S.Nonempty ∧ S ≠ Finset.univ ∧
    ∀ e, head e ∈ S → tail e ∈ S
  let cross := fun (S : Finset (Fin n)) => Finset.univ.filter (fun e => tail e ∈ S ∧ head e ∉ S)
  connected (fun x y => arc x y ∨ arc y x) → ¬ connected arc →
  ∀ t : ℕ, 0 < t → (∀ S, cuts S → t ≤ (cross S).card) → ∃ color : Fin m → Fin t,
    ∀ S, cuts S → ∀ i, ∃ e ∈ cross S, color e = i

def tcs0491 : Prop := ∀ k : ℕ, k ≥ 1 → ∃ C : ℝ, C > 0 ∧ ∀ n : ℕ, n ≥ 2 →
  ∃ t : ℕ, (t : ℝ) ≤ C*(1+logtwo n)^2 ∧
  ∃ tree : Tree (Fin k → Fin n) (Fin k → Fin n) (Fin k → Fin n) t,
    ∀ f, Monotone f → f (answer f tree) = answer f tree

def Access {n} (G : Finset (Fin n) → Prop) : Prop := ¬G ∅ ∧ G Finset.univ ∧ ∀ A B, G A → A ⊆ B → G B
abbrev Shares {n} (s : Fin n → ℕ) := (i : Fin n) → Fin (s i)
def Perfect {n} (G : Finset (Fin n) → Prop) (s : Fin n → ℕ) : Prop :=
  (∀ i, 0 < s i) ∧ ∃ p : Bool → Shares s → ℝ, (∀ b x, 0 ≤ p b x) ∧ (∀ b, ∑ x, p b x = 1) ∧
  ∀ A : Finset (Fin n), let view := fun (x : Shares s) (i : A) => x i
    (G A → ∃ decode : ((i : A) → Fin (s i)) → Bool, ∀ b x, p b x > 0 → decode (view x) = b) ∧
    (¬G A → ∀ z, ∑ x, (if view x = z then p true x else 0) = ∑ x, (if view x = z then p false x else 0))

def tcs0465 : Prop := ∃ K c : ℝ, 0 < K ∧ 0 < c ∧ c < 1/2 ∧ ∀ n ≥ 1, ∀ G, @Access n G →
  ∃ s, Perfect G s ∧ ∀ i, logtwo (s i) ≤ K*(2:ℝ)^(c*n)
def tcs7526 : Prop := ∃ c : ℝ, 0 < c ∧ ∃ N ≥ 1, ∀ n ≥ N, ∃ G, @Access n G ∧
  ∀ s, Perfect G s → ∃ i, (2:ℝ)^(c*n) ≤ logtwo (s i)

def tcs7527 : Prop := ∃ C : ℝ, 0 < C ∧ ∃ k ≥ 1, ∀ n ≥ 2, ∃ R ≥ 1,
  ∃ (q : Bool → Fin n → Fin R → Word) (a : Bool → Cube n → Word → Word)
    (decode : Fin n → Fin R → Word → Word → Bool),
  (∀ j i i' w, (Finset.univ.filter (fun r => q j i r = w)).card = (Finset.univ.filter (fun r => q j i' r = w)).card) ∧
  ∀ x i r, let u := q false i r; let v := q true i r
    let p := a false x u; let z := a true x v
    decode i r p z = x i ∧ ((u.length + v.length + p.length + z.length : ℕ) : ℝ) ≤ C*(logtwo n)^k

def tcs7528 : Prop := ∃ ε C : ℝ, 0 < ε ∧ ε < 2/3 ∧ 0 < C ∧ ∃ N₀ : ℕ, N₀ ≥ 2 ∧ ∀ N : ℕ, N ≥ N₀ →
  ∃ s t : ℕ, (s:ℝ) ≤ C*N^((2:ℝ)/3-ε) ∧ (t:ℝ) ≤ C*N^((2:ℝ)/3-ε) ∧
  ∃ (advice : (Fin N → Fin N) → Cube s) (D : Fin N → Cube s → Tree (Fin N) (Fin N) (Fin N) t),
    frac (fun (f : Fin N → Fin N) => frac (fun x => f (answer f (D (f x) (advice f))) = f x) ≥ 1/2) ≥ 1/2

end
end Atlas500.B
