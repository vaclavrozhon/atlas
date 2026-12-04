import GroupD.Codes
namespace TCS500.Full.D
open scoped BigOperators Classical
abbrev Grammar := List (List (Sum Nat Nat))
def grammarEnc (g : Grammar) := seqCode (seqCode (fun a => match a with
  | .inl t => false :: code t | .inr j => true :: code (j+1))) g
def grammarCost (g : Grammar) := (g.map List.length).sum
def expansion (g : Grammar) := g.foldl (fun (prev : List (List Nat)) r =>
  prev ++ [r.flatMap (fun a => match a with | .inl t => [t] | .inr j => prev.getD j [])]) []
def generates (g : Grammar) (s : List Nat) :=
  g ≠ [] ∧ (expansion g).getLast? = some s ∧
  (∀ i : Fin g.length, g[i] ≠ [] ∧ ∀ a ∈ g[i], match a with
    | .inl t => 1 ≤ t ∧ t ≤ s.length | .inr j => j < i.val) ∧
  ∀ i : Fin g.length, Relation.ReflTransGen
    (fun (a b : Nat) => Sum.inr b ∈ g.getD a []) (g.length-1) i.val
def smallestGrammar := ∃ (C : Nat) (m : Machine) (K d : Nat), ∀ (s : List Nat),
  1 ≤ s.length → (∀ a ∈ s, 1 ≤ a ∧ a ≤ s.length) →
  let x := seqCode code s
  ∃ g : Grammar, detRun m x (K*(x.length+1)^d) = some (true,grammarEnc g) ∧ generates g s ∧
    ∀ h, generates h s → grammarCost g ≤ C*grammarCost h

def metricTable {a : Nat} (d : Option (Fin a) → Option (Fin a) → ℚ) :=
  ∀ x y, 0 ≤ d x y ∧ (d x y = 0 ↔ x = y) ∧ d x y = d y x ∧ ∀ z, d x z ≤ d x y + d y z
def symbol {a : Nat} : Option (Fin a) → Nat | none => 0 | some j => j.val+1
def alignOK {a k l : Nat} (s : Fin k → List (Fin a)) (A : Fin k → Fin l → Option (Fin a)) :=
  (∀ i, (List.ofFn (A i)).filterMap id = s i) ∧ ∀ j, ∃ i, A i j ≠ none
def alignCost {a k l : Nat} (d : Option (Fin a) → Option (Fin a) → ℚ) (A : Fin k → Fin l → Option (Fin a)) :=
  ∑ i, ∑ j, if i < j then ∑ c, d (A i c) (A j c) else 0
def alignment := ∃ (ε : ℚ) (m : Machine) (K e : Nat), 0<ε ∧ ε<1 ∧
  (∀ x, (detRun m x (K*(x.length+1)^e)).isSome) ∧ ∀ a k : Nat, 2 ≤ k →
  ∀ (s : Fin k → List (Fin a)) (d : Option (Fin a) → Option (Fin a) → ℚ), metricTable d →
  let syms := none :: ((List.finRange a).map some)
  let x := code a ++ seqCode (seqCode (fun i => code (i.val+1))) (List.ofFn s) ++
    syms.flatMap (fun i => syms.flatMap (fun j => ratCode (d i j)))
  ∃ (l : Nat) (A : Fin k → Fin l → Option (Fin a)), alignOK s A ∧
    detRun m x (K*(x.length+1)^e) = some (true, code l ++
      (List.finRange k).flatMap (fun i => (List.ofFn (fun j => code (symbol (A i j)))).flatten)) ∧
    ∀ v (B : Fin k → Fin v → Option (Fin a)), alignOK s B → alignCost d A ≤ (2-ε)*alignCost d B

def superWord (a : Nat) (s : List (List Nat)) (w : List Nat) :=
  (∀ j ∈ w, 1≤j ∧ j≤a) ∧ ∀ u ∈ s, ∃ b e : List Nat, w = b++u++e
def superstring := ∃ (m : Machine) (K d : Nat), ∀ a : Nat, 1≤a → ∀ s : List (List Nat),
  (∀ u ∈ s, ∀ j ∈ u, 1≤j ∧ j≤a) →
  let x := code a ++ seqCode (seqCode code) s
  ∃ w, superWord a s w ∧ detRun m x (K*(x.length+1)^d) = some (true,seqCode code w) ∧
    ∀ v, superWord a s v → w.length ≤ 2*v.length
end TCS500.Full.D
