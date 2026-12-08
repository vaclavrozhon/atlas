import GroupB.Statistical
import Mathlib.Probability.Kernel.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Probability.Kernel.Composition.MeasureCompProd
import Mathlib.MeasureTheory.Function.ConditionalExpectation.Basic

namespace Atlas500.B.Extended
open Atlas500.B MeasureTheory ProbabilityTheory
open scoped BigOperators ENNReal
noncomputable section
open Classical

abbrev Supersample (X : Type) (n : ℕ) := Fin n × Bool → X × Bool

def selectorBranch {X W : Type} [MeasurableSpace X] [MeasurableSpace W] {n : ℕ}
    (P : Measure (X × Bool)) [IsProbabilityMeasure P] (A : Kernel (Fin n → X × Bool) W) (b : Cube n) :
    Measure (Supersample X n × Cube n × W) :=
  let selector := fun (z : Supersample X n) (i : Fin n) => z (i,b i)
  let K := A.comap selector (measurable_pi_lambda _ (fun i => measurable_pi_apply (i,b i)))
  (Measure.compProd (Measure.pi (fun _ : Fin n × Bool => P)) K).map (fun (z,w) => (z,b,w))

def experimentCMI {X W : Type} [MeasurableSpace X] [MeasurableSpace W] {n : ℕ}
    (P : Measure (X × Bool)) [IsProbabilityMeasure P] (A : Kernel (Fin n → X × Bool) W) :
    Measure (Supersample X n × Cube n × W) :=
  (1/(2:ℝ≥0∞)^n) • ∑ b : Cube n, selectorBranch P A b

theorem experimentCMI_probability {X W : Type} [MeasurableSpace X] [MeasurableSpace W] {n : ℕ}
    (P : Measure (X × Bool)) [IsProbabilityMeasure P] (A : Kernel (Fin n → X × Bool) W) [IsMarkovKernel A] :
    IsProbabilityMeasure (experimentCMI P A) := by
  unfold experimentCMI
  constructor
  have hb (b : Cube n) : (selectorBranch P A b) Set.univ=1 := by
    unfold selectorBranch
    dsimp only
    rw [Measure.map_apply (measurable_fst.prodMk (measurable_const.prodMk measurable_snd)) MeasurableSet.univ]
    simp
  simp only [Measure.smul_apply, Measure.finsetSum_apply, hb, Finset.sum_const, Finset.card_univ,
    Fintype.card_fun, Fintype.card_bool, Fintype.card_fin, nsmul_eq_mul, mul_one, smul_eq_mul, one_div]
  push_cast
  apply ENNReal.inv_mul_cancel <;> simp

theorem experimentCMI_selector {X W : Type} [MeasurableSpace X] [MeasurableSpace W] {n : ℕ}
    (P : Measure (X × Bool)) [IsProbabilityMeasure P] (A : Kernel (Fin n → X × Bool) W) [IsMarkovKernel A] (a : Cube n) :
    experimentCMI P A {s | s.2.1=a}=1/(2:ℝ≥0∞)^n := by
  let E := {s : Supersample X n × Cube n × W | s.2.1=a}
  have hE : MeasurableSet E := (measurable_fst.comp measurable_snd) (measurableSet_singleton a)
  have hb (b : Cube n) : selectorBranch P A b E=if b=a then 1 else 0 := by
    unfold selectorBranch
    dsimp only
    rw [Measure.map_apply (measurable_fst.prodMk (measurable_const.prodMk measurable_snd)) hE]
    by_cases h : b=a
    · have hpre : (fun (v : Supersample X n × W) => (v.1,b,v.2)) ⁻¹' E=Set.univ := by ext s; simp [E,h]
      rw [hpre]; simp [h]
    · have hpre : (fun (v : Supersample X n × W) => (v.1,b,v.2)) ⁻¹' E=∅ := by ext s; simp [E,h]
      rw [hpre]; simp [h]
  change experimentCMI P A E=_
  simp [experimentCMI,Measure.finsetSum_apply,hb]

def fullCMI {X W : Type} [MeasurableSpace X] [MeasurableSpace W] {n : ℕ}
    (P : Measure (X × Bool)) [IsProbabilityMeasure P] (A : Kernel (Fin n → X × Bool) W) :=
  let μ := experimentCMI P A
  let obs := MeasurableSpace.comap (fun s : Supersample X n × Cube n × W => (s.1,s.2.2)) inferInstance
  (n:ℝ)+(∫ s, ∑ b : Cube n, let p := condExp obs μ (fun v => indicator (v.2.1=b)) s
                            p*logtwo p ∂μ)

def conditionalInformation : Prop := ∃ c : ℝ, 0<c ∧ ∀ (X : Type) [MeasurableSpace X] (H : Set (X → Bool)), H.Nonempty →
  ∀ mH : MeasurableSpace H, letI : MeasurableSpace H := mH
  Measurable (fun z : H × X => z.1.val z.2) →
  ∀ n d : ℕ, 1≤d → d≤n → vc H d → ∃ A : Kernel (Fin n → X × Bool) H, IsMarkovKernel A ∧
    (∀ (P : Measure (X × Bool)) [IsProbabilityMeasure P], fullCMI P A≤c*d) ∧
    ∀ s : Fin n → X × Bool, ∀ h : H, (∫ w : H, loss s w.val ∂(A s))≤loss s h.val+c*Real.sqrt ((d:ℝ)/n)

abbrev Other {n : ℕ} (i : Fin n) := {j : Fin n // j ≠ i}

def without {n : ℕ} {Z : Type} (i : Fin n) (s : Fin n → Z) : Other i → Z := fun j => s j.val

def coordinateVersion {Z : Type} [MeasurableSpace Z] {n : ℕ} (P : Measure (Fin n → Z)) (i : Fin n)
    (K : Kernel (Other i → Z) Z) :=
  IsMarkovKernel K ∧ ∀ E : Set (Other i → Z), MeasurableSet E →
    ∀ F : Set Z, MeasurableSet F → (∫⁻ s in (without i ⁻¹' E), K (without i s) F ∂P) =
      P {s | without i s ∈ E ∧ s i ∈ F}
def dobrushin {Z : Type} [MeasurableSpace Z] {n : ℕ} (P : Measure (Fin n → Z)) (a : ℝ) :=
  ∃ (K : (i : Fin n) → Kernel (Other i → Z) Z) (c : Fin n → Fin n → ℝ),
  (∀ i, coordinateVersion P i (K i) ∧ c i i=0 ∧ (∑ j, c i j)≤a) ∧
  ∀ i j, i≠j → 0 ≤ c i j ∧ ∀ s t : Other i → Z, (∀ k, k.val≠j → s k=t k) →
    ∀ E : Set Z, MeasurableSet E → |((K i s) E).toReal-((K i t) E).toReal| ≤ c i j
def dobrushinGeneralization : Prop := ∀ a : ℝ, 0≤a → a<1 → ∃ C : ℝ, 0≤C ∧
  ∀ (X : Type) [MeasurableSpace X] (H : Set (X → Bool)) (m d : ℕ), 1≤m → H.Nonempty → vc H d →
    (∀ h∈H, Measurable h) → ∀ (D : Measure (X × Bool)) [IsProbabilityMeasure D],
    ∀ (P : Measure (Fin m → X × Bool)) [IsProbabilityMeasure P],
    (∀ i : Fin m, P.map (fun s => s i)=D) → dobrushin P a →
    let dev := fun s : Fin m → X × Bool => sSup {v : ℝ | ∃ h∈H, v=|loss s h - ∫ z, indicator (h z.1≠z.2) ∂D|}
    Measurable dev → ∀ δ : ℝ, 0<δ → δ<1 →
    P.real {s | dev s>C*Real.sqrt ((d+Real.log (2/δ))/m)} ≤ δ
end
end Atlas500.B.Extended
