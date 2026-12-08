import GroupB.Circuits

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def shattered {X : Type} (H : Set (X → Bool)) (S : Finset X) :=
  ∀ lab : X → Bool, ∃ h ∈ H, ∀ x ∈ S, h x = lab x
def vc {X : Type} (H : Set (X → Bool)) (d : ℕ) :=
  (∀ S, shattered H S → S.card ≤ d) ∧ ∃ S, shattered H S ∧ S.card = d

def tcs6541 : Prop := ∃ C ≥ 1, ∀ (X : Type) (H : Set (X → Bool)) (d : ℕ), H.Nonempty → 1 ≤ d → vc H d →
  ∃ k b, k+b ≤ C*d ∧ ∃ (compress : Finset (X × Bool) → Finset (X × Bool) × Cube b)
    (decode : Finset (X × Bool) × Cube b → X → Bool), ∀ S,
    (∃ h ∈ H, ∀ z ∈ S, h z.1 = z.2) → (compress S).1 ⊆ S ∧ (compress S).1.card ≤ k ∧
      ∀ z ∈ S, decode (compress S) z.1 = z.2

def scheme {X Y : Type} (H : Set (X → Y)) (s : ℕ) : Prop :=
  ∃ (compress : List (X × Y) → List (X × Y) × Word) (dec : List (X × Y) × Word → X → Y),
  ∀ l, let c := compress l
    c.1.length+c.2.length ≤ s ∧ (∀ z ∈ c.1, z ∈ l) ∧
    ((∃ h ∈ H, ∀ z ∈ l, h z.1 = z.2) → ∀ z ∈ l, dec c z.1 = z.2)
def graphShatter {X Y : Type} (H : Set (X → Y)) (S : Finset X) :=
  ∃ ref : X → Y, ∀ bits : X → Bool, ∃ h ∈ H, ∀ x ∈ S, h x = ref x ↔ bits x = true

def tcs4792 : Prop := ∀ f : ℕ → ℕ,
  (∀ (X : Type) [Nonempty X] (H : Set (X → Bool)) (v : ℕ), H.Nonempty → vc H v → scheme H (f v)) →
  ∃ A ≥ 1, ∀ (X Y : Type) [Nonempty X] [Nonempty Y] (H : Set (X → Y)) (d : ℕ),
    H.Nonempty → (∀ S, graphShatter H S → S.card ≤ d) → (∃ S, graphShatter H S ∧ S.card = d) → scheme H (A*f d)

def tcs2339 : Prop := ∃ K : ℝ, K > 0 ∧ ∀ n (H : Finset (Cube n)) (d : ℕ), H.Nonempty →
  vc (H : Set (Cube n)) d → ∀ D ⊆ H, D.Nonempty → ∃ h ∈ D, ∃ S : Finset (Fin n),
    (S.card : ℝ) ≤ K*d ∧ ∀ g ∈ D, (∀ i ∈ S, g i = h i) → g = h

def distribution {α : Type} [Fintype α] (p : α → ℝ) := (∀ x, 0 ≤ p x) ∧ ∑ x, p x = 1
def sparseHS {n} (r : ℕ) (h : Cube n → Bool) := ∃ (w : Fin n → ℝ) (θ : ℝ),
  (Finset.univ.filter (fun i => w i ≠ 0)).card ≤ r ∧ ∀ x, h x = true ↔ θ ≤ ∑ i, (if x i then w i else 0)
def tcs0694 : Prop := ∃ C a b : ℝ, 2 ≤ C ∧ 0 < a ∧ 0 < b ∧ ∀ (n r k : ℕ), 2 ≤ n → 1 ≤ r → r ≤ n →
  ∀ (D : Cube n → ℝ) (h : Fin k → Cube n → Bool), distribution D → Function.Injective h →
    (∀ i, sparseHS r (h i)) → (∀ i j, i ≠ j → |∑ x, D x*(if h i x = h j x then 1 else -1)| ≤ 1/(C*(r*logtwo n)^a)) → (k:ℝ) ≤ C*n^b

abbrev Concept := (n : ℕ) → ℕ → (Cube n → Bool) → Prop

def coinDist (n : ℕ) (_ : Cube n) : ℝ := (1/2 : ℝ)^n
def prediction (c : BC) {n} (x : Cube n) : Bool := (c.run (List.ofFn x)).head?.getD false

def trainingInput {n m} (params : Word) (f : Cube n → Bool) (xs : Fin m → Cube n) : Word :=
  tuple [params, (List.ofFn (fun i => (List.ofFn (xs i))++[f (xs i)])).flatten]

def outputsCircuit (learner : Sampler Word Word) (n : ℕ) (input : Word) : Prop :=
  ∀ coins : Cube (randLen learner id input), ∃ h : BC, h.valid ∧ h.inputs=n ∧
    h.outputs.length=1 ∧ h.code=learner.sample input (List.ofFn coins)

def fit (learner : Sampler Word Word) (params : Word) {n} (f : Cube n → Bool) (D : Cube n → ℝ)
    (samples : ℕ) (err : ℝ) : ℝ :=
  ∑ xs : Fin samples → Cube n, (∏ i, D (xs i)) * mean learner id
    (trainingInput params f xs) (fun output =>
      indicator (∃ h : BC, h.valid ∧ h.inputs=n ∧ h.outputs.length=1 ∧ h.code=output ∧
        ∑ x, D x * indicator (prediction h x ≠ f x) ≤ err))

/-- Budget counts both samples and computation polynomially. Supplying all independent
samples up front simulates an example oracle by ignoring the unused suffix. -/
def Learn (target : Concept) (complexity : ℕ → ℕ) (uniform fixedConfidence highConfidence : Bool)
    (minAccuracy : ℕ := 2) (minConfidence : ℕ := 2) : Prop :=
  ∃ (learner : Sampler Word Word) (B k : ℕ), fastSampler id id learner ∧
    ∀ (n s t b : ℕ), n ≥ 1 → t ≥ minAccuracy → b ≥ minConfidence → ∀ f D, target n s f → distribution D →
    (uniform = true → D = coinDist n) →
    let size := n+complexity s+t+(if fixedConfidence then 0 else b)
    let params := tuple [unary n, unary s, unary t, if fixedConfidence then [] else unary b]
    let m := polyBound B k size
    (∀ xs : Fin m → Cube n, outputsCircuit learner n (trainingInput params f xs)) ∧
    fit learner params f D m (1/(t:ℝ)) ≥
      (if fixedConfidence then 2/3 else if highConfidence then 1-(1/2:ℝ)^b else 1-1/(b:ℝ))

def DNF : Concept := fun n s f => s ≥ 1 ∧ ∃ terms : List (List (Fin n × Bool)), terms.length ≤ s ∧
  ∀ x, f x = terms.any (fun t => t.all (fun l => x l.1 == l.2))
def junta : Concept := fun n s f => ∃ u : Finset (Fin n), u.card ≤ s ∧ ∀ x y, (∀ i ∈ u, x i=y i) → f x=f y
inductive BT (n : ℕ) where
  | leaf (b : Bool) | node (i : Fin n) (l r : BT n)
def BT.nodes {n} : BT n → ℕ | .leaf _ => 1 | .node _ l r => 1+l.nodes+r.nodes
def BT.predict {n} (x : Cube n) : BT n → Bool | .leaf b => b | .node i l r => if x i then r.predict x else l.predict x

def circuitClass : Concept := fun n s f => s ≥ n+1 ∧ ∃ h : BC, h.inputs=n ∧ h.inputs+h.gates.length ≤ s ∧
  h.valid ∧ h.outputs.length=1 ∧ ∀ x, f x = prediction h x

def tcs5358 := Learn DNF id false false true
def tcs6543 := Learn (fun n s f => s ≤ n ∧ junta n s f) (fun s => 2^s) true true false 3
def tcs7294 := Learn (fun n s f => ∃ T : BT n, T.nodes ≤ s ∧ ∀ x, T.predict x = f x) id true true false 3
def tcs5090 := (¬ Learn circuitClass id false false false 3 3) → ∃ f, oneWay true false f

def twoHalfspaces : Concept := fun n s f => ∃ (w v : Fin n → ℤ) (a b : ℤ),
  (vector encInt w ++ vector encInt v ++ encInt a ++ encInt b).length ≤ s ∧ ∀ x,
    f x = true ↔ a ≤ ∑ i, (if x i then w i else 0) ∧ b ≤ ∑ i, (if x i then v i else 0)
def tcs7293 : Prop := ∃ (learner : Sampler Word Word) (C a : ℕ), fastSampler id id learner ∧
  ∀ (n B : ℕ) (ε : ℚ), 1 ≤ n → 0 < ε → ε < 1/2 →
  ∀ f D, twoHalfspaces n B f → distribution D →
    let params := tuple [unary n, unary B, encRat ε]
    let m := polyBound C a (n+B+⌈ε⁻¹⌉₊+(encRat ε).length)
    (∀ xs : Fin m → Cube n, outputsCircuit learner n (trainingInput params f xs)) ∧
    fit learner params f D m (ε:ℝ) ≥ 2/3

def lpnValue {n} (x s : Cube n) := (Finset.univ.filter (fun i => x i = true ∧ s i = true)).card % 2 = 1
def tcs6542 : Prop := ∀ η : ℚ, 0 < η → η < 1/2 → ∃ (learner : Sampler Word Word) (B k : ℕ),
  fastSampler id id learner ∧ ∀ n ≥ 1, ∀ secret : Cube n, let m := polyBound B k n
  (∑ samples : Fin m → Cube n × Bool, (∏ i, let z := samples i
      coinDist n z.1 * (if z.2 = decide (lpnValue z.1 secret) then 1-(η:ℝ) else (η:ℝ))) *
    mean learner id (tuple [unary n, (List.ofFn (fun i => (List.ofFn (samples i).1)++[(samples i).2])).flatten])
      (fun out => indicator (out = List.ofFn secret))) ≥ 2/3
end
end Atlas500.B
