import GroupB.RealPrograms
import GroupB.Combinatorics
import GroupB.Circuits
import Mathlib.MeasureTheory.Integral.Bochner.Basic

namespace Atlas500.B
open scoped BigOperators ENNReal
open MeasureTheory
noncomputable section
open Classical

def tcs6523 : Prop := ∃ C : ℝ, C>0 ∧ ∀ n : ℕ, n≥1 → ∀ μ : Measure (Vec n), μ Set.univ = 1 →
  (∀ i, Integrable (fun x : Vec n => x i) μ ∧ ∫ x, x i ∂μ = 0) →
  (∀ i j, Integrable (fun x : Vec n => x i*x j) μ ∧ ∫ x, x i*x j ∂μ = if i=j then 1 else 0) →
  (∀ A B : Set (Vec n), IsCompact A → IsCompact B → ∀ t : ℝ, 0<t → t<1 →
    (μ A)^(1-t)*(μ B)^t ≤ μ {z | ∃ x ∈ A, ∃ y ∈ B, z=(1-t) • x + t • y}) →
  ∀ (f : Vec n → ℝ) (g : Vec n → Vec n),
  (∀ x, ∃ r L : ℝ, 0<r ∧ 0≤L ∧ ∀ y z, distanceE x y<r → distanceE x z<r → |f y-f z| ≤ L*distanceE y z) →
  (∀ᵐ x ∂μ, ∀ ε : ℝ, 0<ε → ∃ δ : ℝ, 0<δ ∧ ∀ y, distanceE x y < δ →
    |f y-f x-dot (g x) (y-x)| ≤ ε*distanceE x y) →
  Integrable (fun x => (f x)^2) μ → Integrable (fun x => dot (g x) (g x)) μ →
    (∫ x, (f x-(∫ y, f y ∂μ))^2 ∂μ) ≤ C*∫ x, dot (g x) (g x) ∂μ

/-- A fixed deterministic method achieves the specified error against every valid oracle. -/
def attainableMemoryError {d M : ℕ} (t : ℕ) (ε : ℝ) : Prop :=
  ∃ (query : Fin t → Cube M → Vec d) (update : Fin t → Cube M → ℝ → Vec d → Cube M) (out : Cube M → Vec d),
  ∀ f : Vec d → ℝ, ConvexOn ℝ Set.univ f → (∀ x y, |f x-f y| ≤ distanceE x y) →
  ∀ minim : Vec d, lengthE minim ≤ 1 → (∀ x, f minim ≤ f x) → ∀ (st : Fin (t+1) → Cube M),
  st 0 = (fun _=>false) → (∀ i : Fin t, let x := query i (st i.castSucc)
    ∃ g, (∀ y, f x + dot g (y-x) ≤ f y) ∧ st i.succ=update i (st i.castSucc) (f x) g) →
    f (out (st (Fin.last t))) ≤ f minim + ε

/-- Closure of attainable errors, as used in the full minimax tradeoff. -/
def memBound {d M : ℕ} (t : ℕ) (ε : ℝ) : Prop :=
  ∀ slack : ℝ, 0 < slack → @attainableMemoryError d M t (ε + slack)

def tcs0724 (guess : ℕ → ℕ → ℝ → ℝ≥0∞) : Prop := ∃ c C : ℝ, 0<c ∧ c≤C ∧ ∀ d M : ℕ, 1 ≤ d → ∀ ε : ℝ, 0<ε → ε≤1/4 →
  let T : ℝ≥0∞ := ⨅ t : {t : ℕ // @memBound d M t ε}, (t.val : ℝ≥0∞)
  ENNReal.ofReal c * guess d M ε ≤ T ∧ T ≤ ENNReal.ofReal C * guess d M ε ∧
  (guess d M ε = ⊤ ↔ ∀ t, ¬ @memBound d M t ε)

def psdReal {r} (Y : Entries r r ℝ) := (∀ i j, Y i j = Y j i) ∧ ∀ x : Vec r, 0 ≤ ∑ i, ∑ j, x i*Y i j*x j

def liftMatch (n r : ℕ) := ∃ (m : ℕ) (A : Fin m → Entries r r ℝ) (b : Vec m)
    (H : (Fin n × Fin n) → Entries r r ℝ) (h : (Fin n × Fin n) → ℝ),
  ∀ z : (Fin n × Fin n) → ℝ,
  z ∈ convexHull ℝ {p | ∃ E : GraphEdges n, matchEdges E ∧ ∀ e, p e = if e∈E then 1 else 0} ↔
    ∃ Y, psdReal Y ∧ (∀ i, (∑ u, ∑ v, A i u v*Y u v) = b i) ∧ ∀ e, z e=h e+∑ u, ∑ v, H e u v*Y u v

def tcs7283 : Prop := ∀ B b : ℕ, 1≤B → 1≤b → ∃ n : ℕ, 2≤n ∧ 2∣n ∧ ∀ r : ℕ, 1≤r → r≤B*n^b → ¬liftMatch n r

def matroidInd {n} (I : Finset (Fin n) → Prop) := I ∅ ∧ (∀ A B, A ⊆ B → I B → I A) ∧
  ∀ A B, I A → I B → A.card<B.card → ∃ e ∈ B\A, I (insert e A)
/-- Variational optimum when only oracle calls are charged. The two oracles return
exact values and independence bits, and finite random mixtures are allowed. -/
def tcs5407 (guess : ℝ) : Prop := |guess - sSup {a : ℝ | 0 ≤ a ∧ a ≤ 1 ∧ ∃ B k : ℕ, ∀ n : ℕ,
  ∃ R : ℕ, 0<R ∧ ∃ trees : Fin R → Tree (Bool × Finset (Fin n)) (ℝ × Bool) (Finset (Fin n)) (polyBound B k n),
    ∀ (f : Finset (Fin n) → ℝ) I, submodular f → (∀ A, 0 ≤ f A) → matroidInd I →
      let ans := fun r => answer (fun (b,S) => if b then (f S,false) else (0,decide (I S))) (trees r)
      (∀ r, I (ans r)) ∧ ∀ S, I S → a*f S ≤ (∑ r, f (ans r))/R}| ≤ 1/100

def letter {n} (w : Cube n) (i : Fin n) := w i
def binaryValue (w : Word) := w.foldl (fun a b => 2*a+(if b then 1 else 0)) 0

def eitherOK (S P T V : BC) := S.valid ∧ P.valid ∧ T.valid ∧ V.valid ∧ S.inputs≥1 ∧ T.inputs≥1 ∧
  S.inputs=P.inputs ∧ S.outputs.length=S.inputs ∧ P.outputs.length=S.inputs ∧
  T.outputs.length=T.inputs ∧ V.inputs=T.inputs ∧ 1≤V.outputs.length ∧
  let z := List.replicate S.inputs false
  P.run z=z ∧ S.run z≠z

def tcs7286 : Prop := ∃ F, FP F ∧ ∀ w, (F w=[] ↔ ¬∃ S P T V, eitherOK S P T V ∧ w=tuple [S.code,P.code,T.code,V.code]) ∧
  ∀ S P T V, eitherOK S P T V → w=tuple [S.code,P.code,T.code,V.code] →
  (∃ v : Word, v.length=S.inputs ∧ F w=false::v ∧ (P.run (S.run v)≠v ∨ (v≠List.replicate S.inputs false ∧ S.run (P.run v)≠v))) ∨
  (∃ v : Word, v.length=T.inputs ∧ F w=true::v ∧ binaryValue (V.run v) ≤ binaryValue (V.run (T.run v)))

end
end Atlas500.B
