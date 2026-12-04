import GroupD.Codes

namespace TCS500.Full.D
noncomputable section
open scoped BigOperators Classical

abbrev Alloc (n m : Nat) := Fin m → Fin n

def bundleSum {n m} (v : Fin m → ℝ) (a : Alloc n m) (i : Fin n) := ∑ j, if a j=i then v j else 0

def maximin (q : ℝ) : Prop :=
  let works := fun r : ℝ => ∀ n m : Nat, 0 < n → ∀ v : Fin n → Fin m → ℝ, (∀ i j, 0 ≤ v i j) →
    ∃ a : Alloc n m, ∀ i, r * sSup {val | ∃ b : Alloc n m, val = sInf (Set.range (bundleSum (v i) b))} ≤ bundleSum (v i) a i
  |q - sSup {r | 0 ≤ r ∧ r ≤ 1 ∧ works r}| ≤ 1/100

def scheduleTruth : Prop := ∃ K : ℝ, 1 ≤ K ∧ ∀ m n : Nat, 2 ≤ m → 0 < n →
  let ty := Fin m → Fin n → NNReal
  ∃ (p : ty → Alloc m n → ℝ) (pay : ty → Fin m → ℝ), (∀ t, law (p t)) ∧
  let load := fun (t : ty) (a : Alloc m n) i => bundleSum (fun j => ((t i j):ℝ)) a i
  let span := fun (t : ty) a => sSup (Set.range (load t a))
  (∀ t i alt, let changed := Function.update t i alt
              pay changed i - (∑ a, p changed a * load t a i) ≤ pay t i - (∑ a, p t a * load t a i)) ∧
  ∀ t a', ∑ a, p t a * span t a ≤ K * span t a'

def positional : Prop := ∀ n k : Nat, 0 < n → 0 < k → ∀ (E : Fin n → Fin n → Prop)
  (owner : Fin n → Fin k) (start : Fin n) (target : Fin k → Fin n → Prop), (∀ v, ∃ u, E v u) →
  ∃ s : Fin n → Fin n, (∀ v, E v (s v)) ∧ ∀ i (play : Nat → Fin n), play 0=start →
    (∀ t, E (play t) (play (t+1))) → (∀ t, owner (play t) ≠ i → play (t+1)=s (play t)) →
    (∃ t, target i (play t)) → ∃ t, target i (s^[t] start)

abbrev Ranking (n k : Nat) := Fin n → Equiv.Perm (Fin k)

def distortion (q : ℝ) : Prop :=
  let achievable := {D : ℝ | 1 ≤ D ∧ ∃ f : (n k : Nat) → Ranking n k → Fin k → ℝ,
    ∀ n k : Nat, 0<n → 0<k → ∀ rank, law (f n k rank) ∧ ∀ d : (Fin n ⊕ Fin k) → (Fin n ⊕ Fin k) → ℝ,
    (∀ x y, 0 ≤ d x y ∧ d x y=d y x) → (∀ x, d x x=0) → (∀ x y z, d x z ≤ d x y+d y z) →
    (∀ i a b, rank i a < rank i b → d (.inl i) (.inr a) ≤ d (.inl i) (.inr b)) →
    ∀ b, ∑ a, f n k rank a * (∑ i, d (.inl i) (.inr a)) ≤ D * ∑ i, d (.inl i) (.inr b)}
  |q - sInf achievable| ≤ 1/100

/-- In an undirected edge-labelled graph a path specifies its distinct vertices and its edges.
An empty path is allowed from a vertex to itself. -/
structure Road (n : Nat) where
  edges : Finset (Fin n × Fin n)
  sorted : ∀ e ∈ edges, e.1 < e.2
  cost : Fin n × Fin n → NNReal

def Road.legal {n} (G : Road n) (s t : Fin n) (p : List (Fin n)) := p.Nodup ∧ p.head?=some s ∧ p.getLast?=some t ∧
  p.IsChain (fun x y => (min x y,max x y) ∈ G.edges)

def edgeOfPath {n} (e : Fin n × Fin n) (p : List (Fin n)) := ∃ l r, p=l++[e.1,e.2]++r ∨ p=l++[e.2,e.1]++r

def priceStability : Prop := ∃ K : ℝ, 1 ≤ K ∧ ∀ n k : Nat, 0<k → ∀ G : Road n, ∀ s t : Fin k → Fin n,
  (∀ i, ∃ p, G.legal (s i) (t i) p) →
  let valid := fun (P : Fin k → List (Fin n)) => ∀ i, G.legal (s i) (t i) (P i)
  let bill := fun P i => ∑ e ∈ G.edges, if edgeOfPath e (P i) then (G.cost e:ℝ) / (countTrue (fun j => edgeOfPath e (P j))) else 0
  let total := fun (P : Fin k → List (Fin n)) => ∑ e ∈ G.edges, if ∃ j, edgeOfPath e (P j) then (G.cost e:ℝ) else 0
  ∃ P, valid P ∧ (∀ i p, G.legal (s i) (t i) p → bill P i ≤ bill (Function.update P i p) i) ∧
    ∀ Q, valid Q → total P ≤ K * total Q

end
end TCS500.Full.D
