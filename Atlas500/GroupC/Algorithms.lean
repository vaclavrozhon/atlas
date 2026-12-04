import GroupC.Machines
import Mathlib.Data.Fintype.Perm
namespace Atlas500.GroupC
open AtlasA
noncomputable section
open Finset

def triples {n} (F : DNF n) := unary n ++ listCode (listCode (fun l : Fin n × Bool =>
  codeNat l.1.val ++ [l.2])) F
def sizeSet {n} (G : Graph n) (S : Subsets n) : ℕ := by
  classical exact (Finset.univ.filter (fun e : Fin n × Fin n =>
    e.1 < e.2 ∧ e.1 ∈ S ∧ e.2 ∈ S ∧ G.Adj e.1 e.2)).card
def crossing {n} (G : Graph n) (S : Subsets n) : ℕ := by
  classical exact (Finset.univ.filter (fun e : Fin n × Fin n =>
    e.1 ∈ S ∧ e.2 ∉ S ∧ G.Adj e.1 e.2)).card
def validCut {n} (S : Subsets n) := 0 < S.card ∧ S.card < n
def sparsity {n} (G : Graph n) (S : Subsets n) : ℝ := (crossing G S : ℝ)/(S.card*(n-S.card):ℕ)

def TCS6587 : Prop := ∃ C : ℝ, 1 ≤ C ∧ detPoly (fun x r =>
  ∀ n (G : Graph n) (k : ℕ), 1 ≤ k → k ≤ n → x = graphBits G ++ codeNat k →
  ∃ S : Subsets n, r.output = setBits S ∧ S.card = k ∧
  ∀ T : Subsets n, T.card = k → sizeSet G T ≤ C*sizeSet G S)

def cover {n} (G : Graph n) (S : Subsets n) := ∀ u v, G.Adj u v → u ∈ S ∨ v ∈ S
def TCS7282 : Prop := ∃ ε : ℚ, 0 < ε ∧ ε < 1 ∧ detPoly (fun x r =>
  ∀ n (G : Graph n), x = graphBits G → ∃ S : Subsets n, r.output = setBits S ∧ cover G S ∧
    ∀ T : Subsets n, cover G T → (S.card : ℚ) ≤ (2-ε)*T.card)

def TCS7266 : Prop := ∃ (M : TM) (C : ℝ) (a b : ℕ), 1 ≤ C ∧ ∀ n, 2 ≤ n → ∀ G : Graph n,
  let x := graphBits G; let t := poly a b n
  everyRun M x t (fun r => ∃ S : Subsets n, validCut S ∧ r.output = setBits S) ∧
  2/3 ≤ chance M x t (fun r => ∃ S : Subsets n, validCut S ∧ r.output = setBits S ∧
    ∀ T : Subsets n, validCut T → sparsity G S ≤ C*sparsity G T)

def metricCost {n : ℕ} {K : Type} [Add K] [LE K] [Zero K] (d : Fin n → Fin n → K) :=
  (∀ i j, 0 ≤ d i j) ∧ (∀ i, d i i = 0) ∧ ∀ i j k, d i k ≤ d i j + d j k
def tourCost {n : ℕ} {K : Type} [AddCommMonoid K] (hn : 0 < n) (d : Fin n → Fin n → K)
    (p : Equiv.Perm (Fin n)) := ∑ i, d (p i) (p ⟨(i.val+1)%n,Nat.mod_lt _ hn⟩)
def tourBits {n} (p : Equiv.Perm (Fin n)) := (List.ofFn fun i => codeNat (p i).val).flatten
def TCS7356 : Prop := ∃ (M : TM) (a b : ℕ), ∀ n (hn : 0 < n) (d : Fin n → Fin n → ℚ),
  3 ≤ n → metricCost d → (∀ i j, i ≠ j → 0 < d i j) → (∀ i j, d i j = d j i) →
  let x := unary n ++ table ratBits d; let t := poly a b x.length
  ∃ p : Cube t → Equiv.Perm (Fin n),
    (∀ r, ∃ s, execR M x r = some s ∧ s.output = tourBits (p r)) ∧
    ∀ q, avg (fun r => ((tourCost hn d (p r) : ℚ) : ℝ)) ≤ 4/3*((tourCost hn d q : ℚ) : ℝ)

def lpFeasible {n} (x : Fin n → Fin n → ℝ) :=
  (∀ i j, 0 ≤ x i j) ∧ (∀ i, x i i = 0) ∧
  (∀ i, (∑ j, x i j) = 1 ∧ (∑ j, x j i) = 1) ∧
  ∀ S : Subsets n, validCut S → 1 ≤ ∑ i ∈ S, ∑ j ∈ Finset.univ \ S, x i j
def TCS6590 : Prop := ∀ n : ℕ, 2 ≤ n → ∀ (hn : 0 < n) (d : Fin n → Fin n → ℝ),
  metricCost d → (∀ x, lpFeasible x → 0 < ∑ i, ∑ j, d i j * x i j) →
  ∀ x, lpFeasible x → ∃ p, tourCost hn d p ≤ 2*(∑ i, ∑ j, d i j*x i j)

def enumeration {A : Type} (P : A → Prop) (xs : List A) := xs.Nodup ∧ ∀ a, a ∈ xs ↔ P a
def transv {n} (H : List (Subsets n)) (S : Subsets n) := ∀ e ∈ H, ∃ i ∈ S, i ∈ e
def minimal {n} (P : Subsets n → Prop) (S : Subsets n) := P S ∧ ∀ T, T ⊂ S → ¬ P T
def setListBits {n} (S : Subsets n) := listCode (fun i : Fin n => codeNat i.val) (S.sort (· ≤ ·))
def TCS7112 : Prop := ∃ (M : TM) (a b : ℕ), Deterministic M ∧ ∀ n (H : List (Subsets n)),
  let x := unary n ++ listCode setListBits H
  ∃ L : List (Subsets n), enumeration (minimal (transv H)) L ∧
    let y := listCode setListBits L
    outcome M x (poly a b (x.length+y.length)) (fun r => r.output = y)

def approx (Z z ε : ℚ) := 0 ≤ z ∧ (1-ε)*Z ≤ z ∧ z ≤ (1+ε)*Z
def TCS1004 : Prop := ∃ (M : TM) (a b : ℕ), Deterministic M ∧ ∀ n (F : DNF n) (q : ℕ),
  2 ≤ q → let x := triples F ++ codeNat q
  let Z := (Finset.univ.filter (fun v : Cube n => dnfEval F v)).card
  outcome M x (poly a b (x.length+q)) (fun r => ∃ z, r.output = ratBits z ∧ approx Z z (1/q))
def TCS6629 : Prop := ∃ (M : TM) (a b : ℕ), Deterministic M ∧ ∀ n, 1 ≤ n →
  ∀ (A : Fin n → Fin n → ℚ) (ε : ℚ), (∀ i j, 0 ≤ A i j) → 0 < ε → ε < 1 →
  let x := unary n ++ table ratBits A ++ ratBits ε
  outcome M x (poly a b (x.length+⌈1/ε⌉₊)) (fun r => ∃ z, r.output = ratBits z ∧
    approx (∑ p : Equiv.Perm (Fin n), ∏ i, A i (p i)) z ε)

def perfect {n} (G : Graph n) (S : Finset (Arc n)) := (∀ e ∈ S, e.1 < e.2 ∧ G.Adj e.1 e.2) ∧
  ∀ i, (S.filter (fun e => i = e.1 ∨ i = e.2)).card = 1
def TCS6511 : Prop := detPoly (fun x r => ∀ n (G : Graph n) (R : Finset (Arc n)) (k : ℕ),
  Even n → k ≤ n/2 → (∀ e ∈ R, e.1 < e.2 ∧ G.Adj e.1 e.2) →
  x = graphBits G ++ table (fun b => [b]) (fun i j => decide ((i,j) ∈ R)) ++ codeNat k →
  correct (∃ S, perfect G S ∧ (S ∩ R).card = k) r)
def TCS6628 : Prop := by
  classical
  exact ∃ (M : TM) (a b : ℕ), ∀ n (G : Graph n) (ε : ℚ), 0 < ε → ε < 1 →
    let Z := (Finset.univ.filter (perfect G)).card
    let x := graphBits G ++ ratBits ε; let t := poly a b (x.length+⌈1/ε⌉₊)
    everyRun M x t (fun r => ∃ z : ℚ, 0 ≤ z ∧ r.output = ratBits z ∧ (Z = 0 → z = 0)) ∧
    3/4 ≤ chance M x t (fun r => ∃ z, r.output = ratBits z ∧ approx Z z ε)

def polyMember {m d} (M : Fin m → Fin d → ℚ) (b : Fin m → ℚ) (x : Fin d → ℝ) :=
  ∀ i, (∑ j, (M i j : ℝ)*x j) ≤ b i
def isVertex {d} (P : (Fin d → ℝ) → Prop) (v : Fin d → ℝ) :=
  P v ∧ ∀ x y, P x → P y → (∀ i, (x i+y i)/2 = v i) → x = y
def TCS7240 : Prop := ∃ (A : TM) (a c : ℕ), Deterministic A ∧ ∀ m d : ℕ, 1 ≤ m → 1 ≤ d →
  ∀ (M : Fin m → Fin d → ℚ) (b : Fin m → ℚ),
  let P := polyMember M b
  (∃ B : ℝ, ∀ x, P x → ∀ i, |x i| ≤ B) →
  let x := codeNat m ++ codeNat d ++ table ratBits M ++ (List.ofFn fun i => ratBits (b i)).flatten
  ∃ L : List (Fin d → ℚ), L.Nodup ∧
    (∀ v, isVertex P v ↔ ∃ q ∈ L, ∀ i, (q i : ℝ) = v i) ∧
    let y := listCode (fun q : Fin d → ℚ => (List.ofFn fun i => ratBits (q i)).flatten) L
    outcome A x (poly a c (x.length+y.length)) (fun r => r.output = y)

end
end Atlas500.GroupC
