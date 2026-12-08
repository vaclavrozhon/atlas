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


/-- Edge identifiers distinguish parallel roads with the same endpoints. -/
structure Road (n e : Nat) where
  endpoints : Fin e → Fin n × Fin n
  cost : Fin e → NNReal

structure RoadPath (n e : Nat) where
  start : Fin n
  steps : List (Fin e × Fin n)

def Road.legal {n e} (G : Road n e) (s t : Fin n) (p : RoadPath n e) :=
  let vertices := p.start :: p.steps.map Prod.snd
  p.start = s ∧ vertices.getLast? = some t ∧ vertices.Nodup ∧
    ∀ i : Fin p.steps.length,
      let step := p.steps[i.val]
      let u := vertices[i.val]?.getD p.start
      G.endpoints step.1 = (u,step.2) ∨ G.endpoints step.1 = (step.2,u)

def priceStability : Prop := ∃ K : ℝ, 1 ≤ K ∧ ∀ n e k : Nat, 0<k →
  ∀ (G : Road n e) (s t : Fin k → Fin n),
  (∀ i, ∃ p, G.legal (s i) (t i) p) →
  let valid := fun (P : Fin k → RoadPath n e) => ∀ i, G.legal (s i) (t i) (P i)
  let uses := fun (p : RoadPath n e) (j : Fin e) => j ∈ p.steps.map Prod.fst
  let bill := fun P i => ∑ j : Fin e, if uses (P i) j then
    (G.cost j:ℝ) / (countTrue (fun h => uses (P h) j)) else 0
  let total := fun (P : Fin k → RoadPath n e) => ∑ j : Fin e,
    if ∃ i, uses (P i) j then (G.cost j:ℝ) else 0
  ∃ P, valid P ∧ (∀ i p, G.legal (s i) (t i) p → bill P i ≤ bill (Function.update P i p) i) ∧
    ∀ Q, valid Q → total P ≤ K * total Q


end
end TCS500.Full.D
