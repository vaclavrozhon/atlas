import GroupC.Machines
namespace Atlas500.GroupC
open AtlasA
noncomputable section
/-- Labels outside the support are irrelevant. Edges always have both endpoints in the support. -/
inductive CW {n k : ℕ} : Subsets n → (Fin n → Fin k) → (Fin n → Fin n → Prop) → Prop
  | vertex (u : Fin n) (lab : Fin n → Fin k) : CW {u} lab (fun _ _ => False)
  | mix {S T f g P Q} : CW S f P → CW T g Q → Disjoint S T →
    CW (S ∪ T) (fun v => if v ∈ S then f v else g v) (fun u v => P u v ∨ Q u v)
  | recolor {S f P} (i j : Fin k) : CW S f P → CW S (fun v => if f v = i then j else f v) P
  | connect {S f P} (i j : Fin k) : i ≠ j → CW S f P → CW S f (fun u v =>
      P u v ∨ (u ∈ S ∧ v ∈ S ∧ (f u = i ∧ f v = j ∨ f u = j ∧ f v = i)))

def widthAtMost {n : ℕ} (G : Graph n) (k : ℕ) :=
  n = 0 ∨ ∃ f : Fin n → Fin k, CW Finset.univ f G.Adj
def TCS7181 : Prop := ∀ k, 1 ≤ k → P (fun x => ∃ (n : ℕ) (G : Graph n),
  graphBits G = x ∧ widthAtMost G k)

inductive MSO where
  | eqv (i j : ℕ) | adj (i j : ℕ) | mem (i j : ℕ)
  | neg (p : MSO) | conj (p q : MSO) | exV (p : MSO) | exS (p : MSO)
def MSO.closed (v s : ℕ) : MSO → Prop
  | .eqv i j | .adj i j => i < v ∧ j < v
  | .mem i j => i < v ∧ j < s
  | .neg p => p.closed v s
  | .conj p q => p.closed v s ∧ q.closed v s
  | .exV p => p.closed (v+1) s
  | .exS p => p.closed v (s+1)
def MSO.enc : MSO → Bits
  | .eqv i j => codeNat 0 ++ codeNat i ++ codeNat j
  | .adj i j => codeNat 1 ++ codeNat i ++ codeNat j
  | .mem i j => codeNat 2 ++ codeNat i ++ codeNat j
  | .neg p => codeNat 3 ++ p.enc
  | .conj p q => codeNat 4 ++ p.enc ++ q.enc
  | .exV p => codeNat 5 ++ p.enc
  | .exS p => codeNat 6 ++ p.enc
def MSO.holds {n} (G : Graph n) : MSO → List (Fin n) → List (Subsets n) → Prop
  | .eqv i j, v, _ => v[i]? = v[j]?
  | .adj i j, v, _ => ∃ a b, v[i]? = some a ∧ v[j]? = some b ∧ G.Adj a b
  | .mem i j, v, s => ∃ a b, v[i]? = some a ∧ s[j]? = some b ∧ a ∈ b
  | .neg p, v,s => ¬ p.holds G v s
  | .conj p q,v,s => p.holds G v s ∧ q.holds G v s
  | .exV p,v,s => ∃ a, p.holds G (a::v) s
  | .exS p,v,s => ∃ a, p.holds G v (a::s)

def TCS6654 : Prop := ∀ K : (n : ℕ) → Graph n → Prop,
  (∀ n m (G : Graph n) (H : Graph m), Nonempty (G ≃g H) → (K n G ↔ K m H)) →
  Recursive (fun x => ∃ p : MSO, p.enc = x ∧ p.closed 0 0 ∧
    ∃ (n : ℕ) (G : Graph n), K n G ∧ p.holds G [] []) →
  ∃ k, 1 ≤ k ∧ ∀ n (G : Graph n), K n G → widthAtMost G k

def connectedSet {n} (G : Graph n) (S : Subsets n) :=
  S.Nonempty ∧ ∀ a ∈ S, ∀ b ∈ S, Relation.ReflTransGen (fun x y => x ∈ S ∧ y ∈ S ∧ G.Adj x y) a b
def decomposition {n m} (G : Graph n) (T : Graph m) (bag : Fin m → Subsets n) := by
  classical exact tree T ∧ (∀ u, connectedSet T (Finset.univ.filter (fun i => u ∈ bag i))) ∧
    ∀ u v, G.Adj u v → ∃ i, u ∈ bag i ∧ v ∈ bag i
def treewidthBelow {n} (G : Graph n) (t : ℕ) := ∃ (m : ℕ) (T : Graph m) (bag : Fin m → Subsets n),
  0 < m ∧ decomposition G T bag ∧ ∀ i, (bag i).card ≤ t
def gridMinor {n} (G : Graph n) (r : ℕ) := ∃ B : Fin r × Fin r → Subsets n,
  (∀ i, connectedSet G (B i)) ∧ (∀ i j, i ≠ j → Disjoint (B i) (B j)) ∧
  ∀ i j : Fin r × Fin r, (i.1.val-j.1.val) + (j.1.val-i.1.val) + (i.2.val-j.2.val) + (j.2.val-i.2.val) = 1 →
    ∃ u ∈ B i, ∃ v ∈ B j, G.Adj u v
def gridThreshold (r : ℕ) := sInf {t : ℕ | ∀ n (G : Graph n), ¬ treewidthBelow G t → gridMinor G r}
def TCS6683 (answer : ℝ) : Prop :=
  |answer - sInf {e : ℝ | 0 ≤ e ∧ ∃ (C : ℝ) (N : ℕ), 0 < C ∧
    ∀ r ≥ max 2 N, gridThreshold r ≤ C*(r:ℝ)^e}| ≤ 1/100
end
end Atlas500.GroupC
