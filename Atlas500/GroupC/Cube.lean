import GroupC.Graphs
import Mathlib.Data.Fintype.Pi

namespace Atlas500.GroupC
noncomputable section
open Finset

abbrev Cube (n : ℕ) := Fin n → Bool
abbrev Subsets (n : ℕ) := Finset (Fin n)

def sign (b : Bool) : ℝ := if b then 1 else -1
def log₂ (x : ℝ) : ℝ := Real.log x / Real.log 2
def avg {n : ℕ} (f : Cube n → ℝ) : ℝ := (∑ x, f x) / 2^n
def character {n : ℕ} (s : Subsets n) (x : Cube n) : ℝ := ∏ i ∈ s, sign (x i)
def fourier {n : ℕ} (f : Cube n → Bool) (s : Subsets n) :=
  avg (fun x => sign (f x) * character s x)
def energy {n : ℕ} (f : Cube n → Bool) (s : Subsets n) := (fourier f s)^2
def infSum {n : ℕ} (f : Cube n → Bool) : ℝ := ∑ s : Subsets n, s.card * energy f s

def TCS6604 : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ n, 1 ≤ n → ∀ f : Cube n → Bool,
    (∑ s : Subsets n, energy f s * log₂ (1 / energy f s)) ≤ C * infSum f

abbrev DNF (n : ℕ) := List (List (Fin n × Bool))
def dnfEval {n} (F : DNF n) (x : Cube n) := F.any (fun t => t.all (fun l => x l.1 == l.2))

def TCS6581 : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ n s : ℕ, 1 ≤ n → 2 ≤ s → ∀ F : DNF n, F.length ≤ s →
    ∀ ε : ℝ, 0 < ε → ε ≤ 1/2 → ∃ K : Finset (Subsets n),
      K.card ≤ ⌈(s : ℝ) ^ (C * log₂ (1/ε))⌉₊ ∧
        (∑ S ∈ (Finset.univ \ K), energy (dnfEval F) S) ≤ ε

def polynomial {n} (a : Subsets n → ℝ) (x : Cube n) : ℝ := ∑ s, a s * character s x
def degreeAtMost {n} (a : Subsets n → ℝ) (d : ℕ) := ∀ s, d < s.card → a s = 0

def TCS6605 : Prop := ∃ C : ℕ, 0 < C ∧ ∀ n d, 1 ≤ d → d ≤ n →
  ∀ a : Subsets n → ℝ, degreeAtMost a d → (∀ x, 0 ≤ polynomial a x ∧ polynomial a x ≤ 1) →
  ∃ i : Fin n, ((∑ s ∈ Finset.univ.filter (fun s : Subsets n => s.Nonempty), (a s)^2) / d)^C
    ≤ ∑ s ∈ Finset.univ.filter (fun s : Subsets n => i ∈ s), (a s)^2

def TCS6664 : Prop := by
  classical
  exact ∃ C : ℝ, 0 < C ∧ ∀ n d, 1 ≤ d → d ≤ n → ∀ a : Subsets n → ℝ,
    degreeAtMost a d → (∀ x, polynomial a x ≠ 0) →
    infSum (fun x => decide (0 < polynomial a x)) ≤ C*d*Real.sqrt n

inductive Query (X : Type) where
  | leaf (b : Bool)
  | ask (e : X) (no yes : Query X)

def Query.run {X : Type} (x : X → Bool) : Query X → Nat × Bool
  | .leaf b => (0,b)
  | .ask e no yes => let v := if x e then yes.run x else no.run x; (v.1+1,v.2)

def TCS7219 : Prop := by
  classical
  exact ∀ n : ℕ, 2 ≤ n → ∀ f : Graph n → Bool,
    (∀ G H, Nonempty (G ≃g H) → f G = f H) → (∀ G H, G ≤ H → f G = true → f H = true) →
    (∃ G H, f G ≠ f H) → ∀ t : Query (Fin n × Fin n),
    (∀ G, (t.run (fun e => decide (G.Adj e.1 e.2))).2 = f G) →
    ∃ G : Graph n, n*(n-1)/2 ≤ (t.run (fun e => decide (G.Adj e.1 e.2))).1

inductive Protocol (X Y Z : Type) where
  | stop (output : Z)
  | alice (send : X → Bool) (no yes : Protocol X Y Z)
  | bob (send : Y → Bool) (no yes : Protocol X Y Z)

def Protocol.run {X Y Z : Type} (x : X) (y : Y) : Protocol X Y Z → ℕ × Z
  | .stop out => (0,out)
  | .alice send no yes => let a := if send x then yes.run x y else no.run x y; (a.1+1,a.2)
  | .bob send no yes => let a := if send y then yes.run x y else no.run x y; (a.1+1,a.2)

/-- Ordinary real rank via the least inner dimension of a real matrix factorization. -/
def rank01 {p q} (f : Fin p → Fin q → Bool) := sInf {r : ℕ |
  ∃ (u : Fin p → Fin r → ℝ) (v : Fin r → Fin q → ℝ),
  ∀ x y, (if f x y then (1:ℝ) else 0) = ∑ j, u x j * v j y}

def TCS6603 : Prop := ∃ C k : ℕ, 1 ≤ C ∧ 1 ≤ k ∧ ∀ p q : ℕ, 1 ≤ p → 1 ≤ q →
  ∀ f : Fin p → Fin q → Bool, ∃ t : Protocol (Fin p) (Fin q) Bool, ∀ x y,
    (t.run x y).2 = f x y ∧ ((t.run x y).1 : ℝ) ≤ C * (log₂ (rank01 f + 2))^k

def randomizedCost {X Y Z : Type} (f : X → Y → Z) := sInf {cost : ℕ |
  ∃ (r : ℕ) (t : Cube r → Protocol X Y (Y → Z)), ∀ x y,
    (∀ a, ((t a).run x y).1 ≤ cost) ∧
    avg (fun a => by classical exact if ((t a).run x y).2 y = f x y then 1 else 0) ≥ 2/3}

def TCS5892 : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ p q k : ℕ, 0 < p → 0 < q → 0 < k → ∀ f : Fin p → Fin q → Bool,
    c*k*randomizedCost f ≤ (randomizedCost
      (fun (x : Fin k → Fin p) (y : Fin k → Fin q) (i : Fin k) => f (x i) (y i)) : ℝ)

end
end Atlas500.GroupC
