import GroupC.Average
import GroupC.RealMachines
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Probability.Distributions.Gaussian.Real
namespace Atlas500.GroupC
open AtlasA MeasureTheory ProbabilityTheory
noncomputable section

def unitLaw : Measure ℝ := volume.restrict (Set.Icc 0 1)
def independentLaw {A : Type} [Fintype A] (μ : Measure ℝ) : Measure (A → ℝ) := Measure.pi (fun _ => μ)
def flipGain {n m} (E : Fin m → Arc n) (w : Fin m → ℝ) (S : Subsets n) : ℝ :=
  ∑ i, if (E i).1 ∈ S ↔ (E i).2 ∉ S then w i else 0
def flipLength {n m} (E : Fin m → Arc n) (w : Fin m → ℝ) := sSup {t : ℕ |
  ∃ S : Fin (t+1) → Subsets n, ∀ i : Fin t,
    ∃ u : Fin n, (∀ v, (v ∈ S i.succ ↔ if v=u then v ∉ S i.castSucc else v ∈ S i.castSucc)) ∧
      flipGain E w (S i.castSucc) < flipGain E w (S i.succ)}
def TCS6658 : Prop := ∃ C a b : ℕ, ∀ n m (E : Fin m → Arc n), 1 ≤ n → validEdges E →
  ∀ (φ : ℝ) (f : Fin m → ℝ → ℝ), 1/2 ≤ φ →
  (∀ i, Measurable (f i) ∧ (∀ x, 0 ≤ f i x ∧ f i x ≤ φ ∧ (x ∉ Set.Icc (-1) 1 → f i x=0)) ∧
    (∫ x, f i x) = 1) →
  (∫ w, (flipLength E w:ℝ) ∂Measure.pi (fun i => volume.withDensity (fun x => ENNReal.ofReal (f i x)))) ≤
    (C+1)*(n+1)^a*(1+φ)^b

def maxValue {n} (x : Fin n → ℝ) := (List.ofFn x).foldl max 0
abbrev Stopper (n : ℕ) := (j : ℕ) → (Fin j → Fin n) → (Fin j → ℝ) → ℝ → Bool
def pay {n} (A : Stopper n) (x : Fin n → ℝ) (π : Equiv.Perm (Fin n)) (u : ℝ) :=
  let stops (i : Fin n) := A (i.val+1) (fun z => π ⟨z.val,by omega⟩)
    (fun z => x (π ⟨z.val,by omega⟩)) u
  match (List.finRange n).find? stops with | none => 0 | some i => x (π i)
def prophetGood (r : ℝ) := ∀ n : ℕ, 1 ≤ n → ∀ μ : Fin n → Measure ℝ,
  (∀ i, IsProbabilityMeasure (μ i) ∧ (μ i) (Set.Iio 0)=0) →
  Integrable (maxValue (n:=n)) (Measure.pi μ) → 0 < ∫ x, maxValue x ∂Measure.pi μ →
  ∀ ε : ℝ, 0 < ε → ∃ A : Stopper n,
    (∀ j ids, Measurable (fun v : (Fin j → ℝ) × ℝ => A j ids v.1 v.2)) ∧
    (r-ε)*(∫ x, maxValue x ∂Measure.pi μ) ≤ permAvg (fun π =>
      ∫ x, ∫ u, pay A x π u ∂unitLaw ∂Measure.pi μ)
def TCS7479 (a : ℝ) : Prop := |a-sSup {r : ℝ | prophetGood r}| ≤ 1/100

def normV {n} (v : Fin n → ℝ) := Real.sqrt (∑ i, (v i)^2)
def commonNum (b : ℕ) (x : ℝ) : ℤ := ⌊(2:ℝ)^b * max (-(2:ℝ)^b) (min x ((2:ℝ)^b))⌋
def tensorInput {k n} (ε : ℚ) (v : Fin n → ℝ) (Z : (Fin k → Fin n) → ℝ) :=
  let b := ⌈10*k*log₂ n⌉₊
  let tuples := (List.finRange n).map id
  let rows := List.ofFn (fun i : Fin k => i)
  let idx := rows.foldr (fun _ xs => tuples.flatMap (fun a => xs.map (a::·))) [[]]
  codeNat n ++ idx.flatMap (fun f => if h : f.length=k then
    let j (i : Fin k) := f[i.val]'(by omega)
    intBits (commonNum b ((n:ℝ)^((k:ℝ)/4-ε) * (∏ i, v (j i)) + Z j)) else [])
def TCS6657 : Prop := ∀ k : ℕ, 3 ≤ k → ∀ ε c : ℚ, 0 < ε → ε < (k-2:ℕ)/4 → 0 < c → c < 1 →
  ¬∃ (M : TM) (a b N : ℕ), ∀ n ≥ max N 2,
    let t := poly a b n
    let success (g : Fin n → ℝ) (Z : (Fin k → Fin n) → ℝ) :=
      let v (i : Fin n) := g i / normV g
      chance M (tensorInput ε v Z) t (fun r => ∃ w : Fin n → ℚ,
        r.output = listCode ratBits (List.ofFn w) ∧ 0 < normV (fun i => w i) ∧
        (c:ℝ)*normV (fun i => w i) ≤ |∑ i, (w i:ℝ)*v i|)
    (∀ v Z, everyRun M (tensorInput (k:=k) (n:=n) ε v Z) t (fun _ => True)) ∧
    (2/3:ℝ) ≤ ∫ g, ∫ Z, success g Z ∂independentLaw (gaussianReal 0 1) ∂independentLaw (gaussianReal 0 1)

def fieldChance (p : RealProgram) (w : ℕ) (x : List ℤ) (z : List ℝ) (t : ℕ) (ok : List ℕ → Prop) : ℝ := by
  classical exact avg (fun r : Cube t => if ∃ o, realRun p t r (realStart w x z)=some (o,[]) ∧ ok (o.map BitVec.toNat) then 1 else 0)
def permList {n} (p : Equiv.Perm (Fin n)) := List.ofFn fun i => (p i).val
def TCS7378 : Prop := ∃ (p : RealProgram) (B a b : ℕ) (η : ℕ → ℝ),
  (∀ i ∈ p, permitted .field true i) ∧ (∀ n, 0 ≤ η n) ∧ (∀ ζ : ℝ, 0 < ζ → ∃ N, ∀ n ≥ N, η n < ζ) ∧
  let experiment (n t : ℕ) (z : (Fin n × Fin n × Fin n) → ℝ) (ok : List ℕ → Prop) :=
    fieldChance p ((B+1)*WordRAM.clog (n+2)) [n] ((List.ofFn fun i => (List.ofFn fun j =>
      (List.ofFn fun k => z (i,j,k))).flatten).flatten) t ok
  (∀ n ≥ 1, ∀ z, (∀ e, 0 ≤ z e) → experiment n (poly a b n) z (fun o =>
    ∃ u v : Equiv.Perm (Fin n), o=permList u++permList v) = 1) ∧
  ∀ ζ : ℝ, 0 < ζ → ∃ N, ∀ n ≥ max N 1, (1-ζ) ≤ ∫ z,
    experiment n (poly a b n) z (fun o => ∃ u v : Equiv.Perm (Fin n), o=permList u++permList v ∧
      ∀ h j : Equiv.Perm (Fin n), (∑ i, z (i,u i,v i)) ≤ (1+η n)*(∑ i, z (i,h i,j i)))
    ∂independentLaw (volume.withDensity (fun x => if 0 ≤ x then ENNReal.ofReal (Real.exp (-x)) else 0))

def TCS7379 : Prop := ∃ (p : RealProgram) (B a b : ℕ), (∀ i ∈ p, permitted .field true i) ∧
  ∀ (n : ℕ) (hn : 2 ≤ n),
  let good (d : (Fin n × Fin n) → ℝ) (o : List ℕ) := ∃ u : Equiv.Perm (Fin n), o=permList u ∧
    ∀ v, tourCost (by omega : 0<n) (fun i j => d (i,j)) u ≤ tourCost (by omega : 0<n) (fun i j => d (i,j)) v
  let sample (d : (Fin n × Fin n) → ℝ) (t : ℕ) (ok : List ℕ → Prop) :=
    fieldChance p ((B+1)*WordRAM.clog (n+2)) [n] ((List.ofFn fun i =>
      (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten) t ok
  (∀ (d : (Fin n × Fin n) → ℝ) (t : ℕ) (r : Cube t) (out : List (BitVec ((B+1)*WordRAM.clog (n+2))) × List (Option ℝ)),
    let start := realStart ((B+1)*WordRAM.clog (n+2)) [n] ((List.ofFn fun i =>
      (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten)
    realRun p t r start = some out → out.2 = [] ∧ good d (out.1.map BitVec.toNat)) ∧
  (∀ ζ : ℝ, 0 < ζ → ∃ t, 1-ζ ≤ ∫ d, sample d t (good d) ∂independentLaw unitLaw) ∧
  (∀ ζ : ℝ, 0 < ζ → ∃ N : ℕ, ∀ m ≥ max 2 N, 1-ζ ≤
   ∫ d : (Fin m × Fin m) → ℝ, fieldChance p ((B+1)*WordRAM.clog (m+2)) [m]
      ((List.ofFn fun i => (List.ofFn fun j => if i=j then 0 else d (i,j))).flatten) (poly a b m)
      (fun _ => True) ∂independentLaw unitLaw)

abbrev Position (d : ℕ) := Fin d → ℝ
abbrev History (d T : ℕ) := Fin T → Position d × ℝ
abbrev Policy (d T : ℕ) := Fin T → History d T → Measure (Position d)
def normalized {d} (K : Set (Position d)) := body K ∧
  (∀ x, normV x ≤ 1 → x ∈ K) ∧ ∀ x ∈ K, normV x ≤ d
def lossOn {d} (K : Set (Position d)) (f : Position d → ℝ) := Measurable f ∧
  (∀ x ∈ K, 0 ≤ f x ∧ f x ≤ 1) ∧ ∀ x ∈ K, ∀ y ∈ K, ∀ a : ℝ, 0 ≤ a → a ≤ 1 →
    f (fun i => a*x i+(1-a)*y i) ≤ a*f x+(1-a)*f y
def played {d T} (A : Policy d T) (f : Fin T → Position d → ℝ) :
    List (Fin T) → History d T → ℝ
  | [],_ => 0
  | j::js,h => ∫ x, f j x + played A f js (Function.update h j (x,f j x)) ∂(A j h)
def TCS6577 : Prop := ∃ (C : ℝ) (a : ℕ), 0 < C ∧ ∀ d T : ℕ, 1 ≤ d → 1 ≤ T →
  ∀ K : Set (Position d), normalized K → ∀ ε : ℝ, 0 < ε → ∃ A : Policy d T,
  (∀ j h, IsProbabilityMeasure (A j h) ∧ (A j h) Kᶜ=0) ∧
  (∀ j E, MeasurableSet E → Measurable (fun h => (A j h) E)) ∧
  ∀ f : Fin T → Position d → ℝ, (∀ j, lossOn K (f j)) →
    ∀ y ∈ K, played A f (List.finRange T) (fun _ => (fun _ => 0,0)) - (∑ j, f j y)
      ≤ C*d*Real.sqrt T*(log₂ (d+T+2))^a + ε
end
end Atlas500.GroupC
