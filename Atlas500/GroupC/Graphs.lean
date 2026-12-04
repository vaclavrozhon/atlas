import Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Analysis.SpecialFunctions.Pow.Real

namespace Atlas500.GroupC
open SimpleGraph

abbrev Graph (n : Nat) := SimpleGraph (Fin n)

def cyclic {n : Nat} (R : Fin n → Fin n → Prop) (l : Nat) : Prop :=
  ∃ (pos : 0 < l) (p : Fin l ↪ Fin n),
    ∀ i : Fin l, R (p i) (p ⟨(i.val + 1) % l, Nat.mod_lt _ pos⟩)

def tree {n : Nat} (G : Graph n) : Prop :=
  G.Connected ∧ ∀ l, 3 ≤ l → ¬ cyclic G.Adj l

/-- A set of vertices is mapped injectively, preserving both edges and nonedges. -/
def inducedCopy {n h : Nat} (H : Graph h) (G : Graph n) : Prop :=
  ∃ f : Fin h ↪ Fin n, ∀ u v, H.Adj u v ↔ G.Adj (f u) (f v)

def TCS6652 : Prop :=
  ∀ h, 2 ≤ h → ∀ H : Graph h, ∃ c : ℝ, 0 < c ∧
    ∀ n, 1 ≤ n → ∀ G : Graph n, ¬ inducedCopy H G →
      (n : ℝ) ^ c ≤ (max G.cliqueNum G.indepNum : ℕ)

structure Multi (n m : Nat) where
  left : Fin m → Fin n
  right : Fin m → Fin n
  loopless : ∀ e, left e ≠ right e

def Multi.bridgeless {n m} (G : Multi n m) : Prop :=
  ∀ e : Fin m, Relation.ReflTransGen (fun u v =>
    ∃ f : Fin m, f ≠ e ∧ (G.left f = u ∧ G.right f = v ∨ G.left f = v ∧ G.right f = u))
    (G.left e) (G.right e)

def TCS7248 : Prop :=
  ∀ n m (G : Multi n m), G.bridgeless →
    ∃ z : Fin m → ℤ, (∀ e, 1 ≤ (z e).natAbs ∧ (z e).natAbs ≤ 4) ∧
      ∀ u, (∑ e, if G.left e = u then z e else 0) =
        ∑ e, if G.right e = u then z e else 0

noncomputable def TCS2783 : Prop := by
  classical
  exact ∀ k : ℕ, 1 ≤ k → ∃ (c : ℝ) (N : ℕ), 0 < c ∧ ∀ n ≥ N,
    ∃ G : Graph n, c * (n : ℝ) ^ (1 + 1 / (k : ℝ)) ≤ (G.edgeFinset.card : ℝ) ∧
      ∀ l, 3 ≤ l → l < 2*k+2 → ¬ cyclic G.Adj l

def TCS6653 : Prop :=
  ∀ h : ℕ, 1 ≤ h → ∀ T : Graph h, tree T → ∀ r : ℕ, 1 ≤ r →
    ∃ B : ℕ, ∀ n (G : Graph n), G.cliqueNum ≤ r → ¬ inducedCopy T G → G.Colorable B

def TCS7216 : Prop :=
  ∀ n : ℕ, 3 ≤ n → ∀ G H : Graph n,
    (∃ p : Equiv.Perm (Fin n), ∀ v, Nonempty
      ((G.induce {w | w ≠ v}) ≃g (H.induce {w | w ≠ p v}))) → Nonempty (G ≃g H)

def Multi.proper {n m} {Color : Type} (G : Multi n m) (c : Fin m → Color) : Prop :=
  ∀ e f, e ≠ f → (G.left e = G.left f ∨ G.left e = G.right f ∨
    G.right e = G.left f ∨ G.right e = G.right f) → c e ≠ c f

/-- Any feasible palette size k may be used; taking the least gives the card. -/
def TCS7218 : Prop :=
  ∀ n m (G : Multi n m) (k : ℕ), (∃ c : Fin m → Fin k, G.proper c) →
    ∀ L : Fin m → Finset ℕ, (∀ e, k ≤ (L e).card) →
      ∃ c : Fin m → ℕ, G.proper c ∧ ∀ e, c e ∈ L e

noncomputable def TCS7251 : Prop := by
  classical
  exact ∀ n r : ℕ, 2 ≤ n → 1 ≤ r → r < n → ∀ R : Fin n → Fin n → Prop,
    (∀ v, ¬ R v v) → (∀ v, r ≤ (Finset.univ.filter (R v)).card) →
    ∃ l, 2 ≤ l ∧ l ≤ (n+r-1)/r ∧ cyclic R l

def TCS7289 : Prop :=
  ∀ n : ℕ, 1 ≤ n → ∀ G : Graph n, G.Connected →
    (∀ u v : Fin n, ∃ f : G ≃g G, f u = v) →
    ∃ p : Equiv.Perm (Fin n), ∀ i (hi : i+1 < n),
      G.Adj (p ⟨i, Nat.lt_of_succ_lt hi⟩) (p ⟨i+1, hi⟩)

abbrev Arc (n : Nat) := Fin n × Fin n

def arborescence {n} (A : Finset (Arc n)) (r : Fin n) (T : Finset (Arc n)) : Prop :=
  T ⊆ A ∧ T.card = n-1 ∧ (∀ v, (T.filter (fun e => e.2 = v)).card = if v = r then 0 else 1) ∧
  ∀ v, Relation.ReflTransGen (fun u w => (u,w) ∈ T) r v

def TCS7488 : Prop :=
  ∀ n (A : Finset (Arc n)) (r : Fin n), (∀ e ∈ A, e.1 ≠ e.2) →
    (∃ T, arborescence A r T) → ∃ L : List (Finset (Arc n)), L.Nodup ∧
      (∀ T, T ∈ L ↔ arborescence A r T) ∧ L.IsChain (fun X Y => (X \ Y).card = 1 ∧ (Y \ X).card = 1)

end Atlas500.GroupC
