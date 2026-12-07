import GroupB.Learning

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def ltree {X Y : Type} (H : Set (X → Y)) (d : ℕ) := ∃ (x : Word → X) (y : Word → Bool → Y),
  (∀ p, p.length < d → y p true ≠ y p false) ∧ ∀ b : Cube d, ∃ h ∈ H, ∀ i : Fin d,
    let p := (List.ofFn b).take i.val
    h (x p) = y p (b i)

def tcs2336 : Prop := ∃ C : ℝ, 0<C ∧ ∀ (X Y : Type) [Nonempty X] [Nonempty Y] (H : Set (X → Y))
  (d T : ℕ), H.Nonempty → d≥1 → d≤T → ¬ltree H (d+1) → ∀ ε : ℝ, 0<ε →
  ∃ A : List (X × Y) → X → Y → ℝ,
    (∀ l x, (∀ y, 0≤A l x y) ∧ sSup {v : ℝ | ∃ F : Finset Y, v=∑ y ∈ F, A l x y}=1) ∧
    ∀ z : Fin T → X × Y, ∀ h ∈ H,
      (∑ i, ((1-A ((List.ofFn z).take i.val) (z i).1 (z i).2)-indicator (h (z i).1 ≠ (z i).2))) ≤ C*Real.sqrt (d*T)+ε

def loss {X : Type} {m : ℕ} (s : Fin m → X × Bool) (h : X → Bool) := (∑ i, indicator (h (s i).1 ≠ (s i).2))/m
def tcs5847 : Prop := ∃ c : ℝ, 0<c ∧ ∀ x d n : ℕ, 1≤x → 1≤d → d≤n →
  ∀ H : Finset (Fin x → Bool), H.Nonempty → vc (H : Set (Fin x → Bool)) d →
  ∃ A : (Fin n → Fin x × Bool) → H → ℝ, (∀ s, distribution (A s)) ∧
    (∀ (s : Fin n → Fin x × Bool) (h : H), (∑ w : H, A s w*loss s w.val) ≤ loss s h.val+c*Real.sqrt (d/(n:ℝ))) ∧
    ∀ P : Fin x × Bool → ℝ, distribution P →
      (∑ z : Fin n → Bool → Fin x × Bool, (∏ i, P (z i false)*P (z i true))*
        dollars n (fun b => ∑ h : H, let p := A (fun i => z i (b i)) h
          let q := dollars n (fun b' => A (fun i => z i (b' i)) h)
          p*logtwo (p/q))) ≤ c*d

def tcs3691 : Prop := ∀ a : ℝ, 0≤a → a<1 → ∃ C : ℝ, 0≤C ∧ ∀ x m d : ℕ, 0<x → 0<m →
  ∀ (H : Finset (Fin x → Bool)) (P : (Fin m → Fin x × Bool) → ℝ) (D : Fin x × Bool → ℝ),
  H.Nonempty → vc (H : Set (Fin x → Bool)) d → distribution P → distribution D →
  (∀ i z, ∑ s, (if s i = z then P s else 0) = D z) →
  (∃ (K : Fin m → (Fin m → Fin x × Bool) → Fin x × Bool → ℝ) (c : Fin m → Fin m → ℝ),
    (∀ i s, distribution (K i s)) ∧ (∀ i s t, (∀ j, j≠i → s j=t j) → K i s=K i t) ∧
    (∀ i s z, P (Function.update s i z)= K i s z*(∑ w, P (Function.update s i w))) ∧
    (∀ i, c i i=0 ∧ ∑ j, c i j ≤ a) ∧ (∀ i j s t, i≠j → (∀ u, u≠j → s u=t u) →
      (∑ z, |K i s z-K i t z|)/2 ≤ c i j)) →
  ∀ δ : ℝ, 0<δ → δ<1 → (∑ s, P s*indicator (∃ h ∈ H,
      |loss s h - ∑ z, D z*indicator (h z.1 ≠ z.2)| > C*Real.sqrt ((d+Real.log (2/δ))/m))) ≤ δ

def halfInter : Concept := fun n k f => 1 ≤ k ∧ ∃ (t : ℕ) (w : Fin t → Fin n → ℝ) (b : Fin t → ℝ), t≤k ∧
  ∀ x, f x=true ↔ ∀ i, b i ≤ ∑ j, w i j*(if x j then 1 else -1)
def tcs5088 := Learn halfInter id true true false 3

def codedLetter {q : ℕ} (z : Fin q) := List.ofFn fun i : Fin ((q-1).log2+1) => z.val.testBit i.val
def codedWord {q n : ℕ} (w : Fin n → Fin q) := (List.ofFn w).flatMap codedLetter

def tcs5902 : Prop := ∃ (L : Sampler Word Word) (B k : ℕ), fastSampler id id L ∧
  ∀ q n s a b : ℕ, q≥2 → n≥1 → s≥1 → a≥3 → b≥3 → ∀ (init : Fin s) (step : Fin s → Fin q → Fin s)
    (accept : Fin s → Bool), let target := fun (w : Fin n → Fin q) => accept ((List.ofFn w).foldl step init)
    let m := polyBound B k (q+n+s+a+b)
    let input := fun xs : Fin m → Fin n → Fin q => tuple [unary q,unary n,unary s,unary a,unary b,
      (List.ofFn (fun i => codedWord (xs i)++[target (xs i)])).flatten]
    (∀ xs, outputsCircuit L (n*((q-1).log2+1)) (input xs)) ∧
    (∑ xs : Fin m → Fin n → Fin q, mean L id (input xs) (fun out =>
        indicator (∃ h : BC, h.code=out ∧ h.valid ∧ h.inputs=n*((q-1).log2+1) ∧ h.outputs.length=1 ∧
          frac (fun w : Fin n → Fin q => h.run (codedWord w) ≠ [target w]) ≤ 1/(a:ℝ)))) /
        ((q:ℝ)^(n*m)) ≥ 1-1/(b:ℝ)
end
end Atlas500.B
