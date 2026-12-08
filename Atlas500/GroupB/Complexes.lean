import GroupB.Geometry
import Mathlib.Data.Finset.Sort

namespace Atlas500.B
noncomputable section
open Classical
abbrev SC := Finset (Finset ℕ)
def faces (facets : List (List ℕ)) : SC := facets.toFinset.biUnion (fun F => F.toFinset.powerset)
def faceCode (facets : List (List ℕ)) := encNat facets.length ++ facets.flatMap (fun F => encNat F.length ++ F.flatMap encNat)
def complexOK (K : SC) := ∅ ∈ K ∧ ∀ A ∈ K, ∀ B ⊆ A, B ∈ K
def link (K : SC) (S : Finset ℕ) := K.filter (fun B => Disjoint B S ∧ B ∪ S ∈ K)
def relabel (K L : SC) := ∃ f : Equiv.Perm ℕ, L=K.image (fun A => A.map f.toEmbedding)
def stellar (K L : SC) := ∃ S ∈ K, S.Nonempty ∧ ∃ v : ℕ, {v} ∉ K ∧ ∀ A,
  A ∈ L ↔ (A ∈ K ∧ ¬S ⊆ A) ∨ ∃ B ∈ link K S, ∃ T ⊂ S, A=insert v (B∪T)
/-- Stellar equivalence is the combinatorial characterization of PL homeomorphism. -/
def pl (K L : SC) := Relation.ReflTransGen (fun A B => relabel A B ∨ stellar A B ∨ stellar B A) K L

def boundarySimplex (d : ℕ) := (Finset.range (d+1)).powerset.erase (Finset.range (d+1))
def closedManifold (d : ℕ) (K : SC) := complexOK K ∧ (∃ A ∈ K, A.card = d+1) ∧
  (∀ A ∈ K, ∃ B ∈ K, A ⊆ B ∧ B.card=d+1) ∧ ∀ v, {v} ∈ K → pl (link K {v}) (boundarySimplex d)
def tcs7242 : Prop := ∃ M : TM, ∀ F : List (List ℕ), closedManifold 4 (faces F) →
  ∃ t b, det M (faceCode F) t=some [b] ∧ (b=true ↔ pl (faces F) (boundarySimplex 5))

def collapse (K L : SC) := ∃ F ∈ K, F.Nonempty ∧ ∃ T ∈ K, F ⊂ T ∧ T.card=F.card+1 ∧
  (∀ U ∈ K, F ⊂ U → U=T) ∧ L=(K.erase F).erase T

def simplePoint (K : SC) := ∃ v : ℕ, Relation.ReflTransGen (fun A B => collapse A B ∨ collapse B A ∨ relabel A B) K ({(∅ : Finset ℕ),{v}} : SC)
def tcs6199 : Prop := ∃ M : TM, ∀ F : List (List ℕ), (∃ A ∈ faces F, A.Nonempty) → (∀ A ∈ faces F, A.card ≤ 3) →
  ∃ t b, det M (faceCode F) t=some [b] ∧ (b=true ↔ simplePoint (faces F))

/-- Standard barycentric vertices. Only the finitely many axes occurring in K are used. -/
def baryVertex (j : ℕ) : ℕ → ℝ := fun k => if j = k then 1 else 0

def hullFace {ι : Type} (v : ι → ℕ → ℝ) (F : Finset ι) : Set (ℕ → ℝ) :=
  convexHull ℝ (v '' (F : Set ι))

/-- Embed a common, finite abstract subdivision into the canonical realization of K.
Every original simplex must be covered by its subdividing simplices. -/
def realizesSubdivision {v : ℕ} (S : Finset (Finset (Fin v))) (K : SC)
    (x : Fin v → ℕ → ℝ) : Prop :=
  Function.Injective x ∧
  (∀ F ∈ S, ∀ c : F → ℝ, (∑ i, c i) = 0 → (∑ i, (c i) • x i) = 0 → ∀ i, c i = 0) ∧
  (∀ F ∈ S, ∀ G ∈ S, hullFace x F ∩ hullFace x G = hullFace x (F ∩ G)) ∧
  (∀ F ∈ S, ∃ T ∈ K, hullFace x F ⊆ hullFace baryVertex T) ∧
  ∀ T ∈ K, ∀ z ∈ hullFace baryVertex T,
    ∃ F ∈ S, z ∈ hullFace x F ∧ hullFace x F ⊆ hullFace baryVertex T

def plSubdivision (K L : SC) := ∃ (v : ℕ) (S : Finset (Finset (Fin v))),
  ∅ ∈ S ∧ (∀ i, {i} ∈ S) ∧ (∀ F ∈ S, ∀ G ⊆ F, G ∈ S) ∧
  (∃ x, realizesSubdivision S K x) ∧ (∃ x, realizesSubdivision S L x)

def tcs7292 : Prop := ∃ (M : TM) (B k : ℕ),
  1 ≤ B ∧ (∀ w, ∃ b : Bool, det M w (polyBound B k w.length)=some [b]) ∧ ∀ (m : ℕ) (F : List (List ℕ)),
  (∀ T ∈ F, T.length = 4 ∧ T.Pairwise (· < ·) ∧ ∀ i ∈ T, 1 ≤ i ∧ i ≤ m) →
  (∀ i ∈ Finset.Icc 1 m, ∃ T ∈ F, i ∈ T) → F.Pairwise (· < ·) →
  4 ≤ m → F ≠ [] → (∀ v ∈ Finset.Icc 1 m, plSubdivision (link (faces F) {v}) (boundarySimplex 3)) → (∀ i ∈ Finset.Icc 1 m, ∀ j ∈ Finset.Icc 1 m,
    Relation.ReflTransGen (fun a b => {a,b} ∈ faces F) i j) →
  let input := encNat m ++ encNat F.length ++ F.flatten.flatMap encNat
  det M input (polyBound B k input.length)=some [true] ↔ plSubdivision (faces F) (boundarySimplex 4)

abbrev Graph (n : ℕ) := Fin n → Fin n → Bool

def walks {n} (E : Graph n) (w : Fin n → Fin n → ℝ) : Fin n → Fin n → ℝ → Prop := fun a b d =>
  ∃ t : ℕ, ∃ p : Fin (t+1) → Fin n, p 0=a ∧ p (Fin.last t)=b ∧
    (∀ i : Fin t, E (p i.castSucc) (p i.succ)=true) ∧ d=∑ i : Fin t, w (p i.castSucc) (p i.succ)
def shortest {n} (E : Graph n) (w : Fin n → Fin n → ℝ) (i j : Fin n) := sInf {d | walks E w i j d}
def graphSimple {n} (E : Graph n) := (∀ i j, E i j = E j i) ∧ ∀ i, E i i=false
def branchMinor {n m} (H : Graph m) (E : Graph n) (sets : Fin m → Finset (Fin n)) : Prop :=
  (∀ i, (sets i).Nonempty ∧ ∀ a ∈ sets i, ∀ b ∈ sets i, Relation.ReflTransGen (fun u v => u∈sets i ∧ v∈sets i ∧ E u v=true) a b) ∧
  (∀ i j, i ≠ j → Disjoint (sets i) (sets j)) ∧ ∀ i j, H i j=true → ∃ a ∈ sets i, ∃ b ∈ sets j, E a b=true

def tcs6525 : Prop := ∀ h : ℕ, ∀ H : Graph h, graphSimple H → ∃ C : ℝ, 1 ≤ C ∧ ∀ n : ℕ, 1 ≤ n →
  ∀ E : Graph n, graphSimple E → (∀ i j, Relation.ReflTransGen (fun i j => E i j=true) i j) →
  (¬∃ sets, branchMinor H E sets) → ∀ w : Fin n → Fin n → ℝ, (∀ i j, E i j=true → w i j=w j i ∧ 0<w i j) →
  ∃ m : ℕ, 1 ≤ m ∧ ∃ f : Fin n → Vec m, ∀ i j, shortest E w i j ≤ l₁ (f i) (f j) ∧ l₁ (f i) (f j) ≤ C*shortest E w i j

def tcs6527 : Prop := ∃ C : ℝ, 1≤C ∧ ∀ n m : ℕ, 2≤m → ∀ K : Fin m ↪ Fin n, ∀ E : Graph n, graphSimple E →
  (∀ i j, Relation.ReflTransGen (fun i j => E i j=true) i j) → ∀ w : Fin n → Fin n → ℝ, (∀ i j, E i j=true → w i j=w j i ∧ 0≤w i j) →
  ∃ H : Graph m, graphSimple H ∧ (∀ i j, Relation.ReflTransGen (fun i j => H i j=true) i j) ∧
  (∃ sets, branchMinor H E sets ∧ ∀ i, K i ∈ sets i) ∧
  ∃ z : Fin m → Fin m → ℝ, (∀ i j, H i j=true → z i j=z j i ∧ 0≤z i j) ∧
    ∀ i j, shortest E w (K i) (K j) ≤ shortest H z i j ∧ shortest H z i j ≤ C*shortest E w (K i) (K j)
end
end Atlas500.B
