import GroupB.Oracles
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

namespace Atlas500.B
open scoped BigOperators ENNReal
open MeasureTheory
noncomputable section
open Classical

/-- The finite product of the standard one-dimensional Lebesgue measures. -/
def leb (ι : Type) [Fintype ι] : Measure (ι → ℝ) :=
  Measure.pi fun _ : ι => (volume : Measure ℝ)

abbrev ColBasis (m n : ℕ) := Fin m → Fin n
def bWord {m n : ℕ} (B : ColBasis m n) := vector (fun j : Fin n => encNat (j.val+1)) B
def coord {m n : ℕ} (A : Entries m n ℚ) (B : ColBasis m n) (u v : Fin m → ℚ) := ∀ i, (∑ j, A i (B j)*u j) = v i
def legalB {m n} (A : Entries m n ℚ) (B : ColBasis m n) := Function.Injective B ∧
  ∀ v, ∃! u, coord A B u v
def rc {m n} (A : Entries m n ℚ) (c : Fin n → ℚ) (B : ColBasis m n) (j : Fin n) (a : Fin m → ℚ) :=
  coord A B a (fun i => A i j) ∧ (∑ i, c (B i)*a i)<c j
def pivot {m n} (A : Entries m n ℚ) (b : Fin m → ℚ) (c : Fin n → ℚ) (B D : ColBasis m n) :=
  ∃ j : Fin n, j ∉ Set.range B ∧ ∃ i : Fin m, ∃ u a : Fin m → ℚ, coord A B u b ∧ rc A c B j a ∧
    0<a i ∧ (∀ l, 0<a l → u i/a i ≤ u l/a l) ∧ Set.range D=insert j (Set.range B \ {B i})

def tcs6572 : Prop := ∃ M : TM, ∃ C k : ℕ, 1 ≤ C ∧ 1 ≤ k ∧ ∀ m n, 1≤m → m≤n →
  ∀ (rawA : Entries m n Fraction) (rawB : Fin m → Fraction) (rawC : Fin n → Fraction) (B : ColBasis m n),
  let A := fun i j => (rawA i j).val
  let b := fun i => (rawB i).val
  let c := fun j => (rawC j).val
  legalB A B → (∃ u, coord A B u b ∧ ∀ i, 0≤u i) →
  (∃ V : ℚ, ∀ x : Fin n → ℚ, (∀ j, 0≤x j) → (∀ i, (∑ j, A i j*x j)=b i) → (∑ j, c j*x j)≤V) →
  let w := matWord Fraction.encode rawA ++ vector Fraction.encode rawB ++ vector Fraction.encode rawC ++ bWord B
  ∃ t : ℕ, ∃ S : Fin (t+1) → ColBasis m n, S 0=B ∧
    det M w (polyBound C k w.length) = some (encNat (t+1)++vector bWord S) ∧
    (∀ i, legalB A (S i) ∧ ∃ u, coord A (S i) u b ∧ ∀ h, 0≤u h) ∧
    (∀ i : Fin t, pivot A b c (S i.castSucc) (S i.succ)) ∧
    ∀ j, j ∉ Set.range (S (Fin.last t)) → ∀ a, ¬rc A c (S (Fin.last t)) j a

def volumeHistory {n} (ask : Word → Vec n) (K : Set (Vec n)) : Nat → Word
  | 0 => [] | t+1 => let h := volumeHistory ask K t; h++[decide (ask h ∈ K)]
def tcs7389 : Prop := ∀ a : ℝ, 1≤a → ∃ C b : ℝ, 0<C ∧ 0≤b ∧ ∀ n : ℕ, 2≤n →
  ∃ (Ω : Type) (ms : MeasurableSpace Ω) (μ : @Measure Ω ms), μ Set.univ=1 ∧
  ∃ (ask : Ω → Word → Vec n) (stop : Ω → Word → Bool) (value : Ω → Word → ℝ),
    (∀ h, Measurable (fun r => ask r h)) ∧ (∀ h, Measurable (fun r => stop r h)) ∧ (∀ h, Measurable (fun r => value r h)) ∧
    ∀ K : Set (Vec n), IsCompact K → Convex ℝ K → (∀ x, lengthE x ≤ 1 → x∈K) →
    (∀ x∈K, lengthE x ≤ (n:ℝ)^a) →
      let result := fun r i => let h := volumeHistory (ask r) K i; if stop r h then some (value r h) else none
      let waiting := fun t => {r | ∀ j ≤ t, result r j=none}
      let vol := (leb (Fin n) K).toReal
      (∑' t, μ (waiting t)) ≤ ENNReal.ofReal (C*n^2*(Real.log (2+n))^b) ∧
      μ.real {r | ∃ (t : Nat) (v : ℝ), (∀ j<t, result r j=none) ∧ result r t=some v ∧ |v-vol|≤vol/10} ≥ 2/3

def rmat {m n} (A : Entries m n ℝ) (x : Vec n) (i : Fin m) := ∑ j, A i j*x j
def spectral {m n} (A : Entries m n ℝ) := sSup {r : ℝ | ∃ x : Vec n, lengthE x=1 ∧ r=lengthE (rmat A x)}
def prodR {a b c} (A : Entries a b ℝ) (B : Entries b c ℝ) (i : Fin a) (j : Fin c) := ∑ k, A i k*B k j
def runR (P : List ROp) (w : List ℝ) (t : ℕ) (r : Cube t) := rrun P w t
  (fun j => if h : j<t then r ⟨j,h⟩ else false) {limit:=(w.length+t+2)^3}

def tcs7007 : Prop := ∃ (P : List ROp) (C b : ℝ), ratProg P ∧ 0<C ∧ 0<b ∧
  ∀ n k : ℕ, 1≤k → k<n → ∀ ε : ℚ, 0<ε → ε≤1/2 → ∀ A : Entries n n ℝ, ∀ l : List (Fin n × Fin n),
  l.Nodup → (∀ i j, (i,j)∈l ↔ A i j ≠ 0) →
  let w := [(n:ℝ),k,ε,l.length]++l.flatMap (fun (i,j)=>[(i.val:ℝ),j.val,A i j])
  let t := ⌊C*l.length+C*n*((k:ℝ)/ε)^b⌋₊
  (∀ r, (runR P w t r).isSome) ∧ frac (fun r => ∃ Z : Entries n k ℝ, runR P w t r=some (rlist Z) ∧
    (∀ i j, (∑ h, Z h i*Z h j)=if i=j then 1 else 0) ∧ ∀ U : Entries n k ℝ, ∀ V : Entries k n ℝ,
      spectral (A-prodR Z (prodR (fun i j => Z j i) A)) ≤ (1+(ε:ℝ))*spectral (A-prodR U V)) ≥ 2/3

def tcs0970 : Prop := ∃ (P S : List ROp) (C D : ℝ) (a b q : ℕ), ratProg P ∧ ratProg S ∧ 0<C ∧ 0<D ∧
  ∀ d : ℕ, 1≤d → ∀ ε δ : ℝ, 0<ε → ε<1/2 → 0<δ → δ<1/2 →
    ∃ k : ℕ, 1≤k ∧ k≤d ∧ k≤⌈C*ε^(-2:ℤ)*logtwo (1/δ)⌉₊ ∧
    let T := polyBound a b (d+⌈1/ε⌉₊+⌈logtwo (1/δ)⌉₊)
    ∃ (A : Cube T → Entries k d ℝ) (rep : Cube T → List ℝ), (∀ r, runR S [d,ε,δ] T r=some (rep r)) ∧
    (∀ x : Vec d, frac (fun r => (1-ε)*lengthE x ≤ lengthE (rmat (A r) x) ∧ lengthE (rmat (A r) x) ≤ (1+ε)*lengthE x) ≥ 1-δ) ∧
    ∀ r (x : Vec d) (l : List (Fin d)), l.Nodup → (∀ i, i∈l ↔ x i≠0) →
      let w := [(d:ℝ),k,l.length,(rep r).length]++l.flatMap (fun i => [(i.val:ℝ),x i])++rep r
      realDet P w ⌊D*(l.length+k)*(logtwo (d+2))^q⌋₊ = some (List.ofFn (rmat (A r) x))

def knotSet {n} (v : Fin (n+1) → Vec 3) := {x | ∃ i : Fin (n+1), ∃ t : ℝ, 0≤t ∧ t<1 ∧ x=(1-t) • v i+t • v ⟨(i.val+1)%(n+1),Nat.mod_lt _ (by omega)⟩}
def knotSimple {n} (v : Fin (n+1) → Vec 3) :=
  Function.Injective (fun (p : Fin (n+1) × {t : ℝ // 0≤t ∧ t<1}) =>
    (1-p.2.val) • v p.1+p.2.val • v ⟨(p.1.val+1)%(n+1),Nat.mod_lt _ (by omega)⟩)
def ambientEq (K L : Set (Vec 3)) := ∃ F G : Set.Icc (0:ℝ) 1 → Vec 3 → Vec 3,
  Continuous (Function.uncurry F) ∧ Continuous (Function.uncurry G) ∧
  (∀ t x, F t (G t x)=x ∧ G t (F t x)=x) ∧ (∀ x, F ⟨0,by norm_num⟩ x=x) ∧ F ⟨1,by norm_num⟩ '' K = L

def tcs6528 : Prop := ∃ M : TM, ∃ C k : ℕ, ∀ n ≥ 2, ∀ p : Fin (n+1) → Fin 3 → ℚ,
  let v := fun i j => (p i j : ℝ)
  knotSimple v → let w := matWord encRat p
    ∃ b : Bool, det M w (polyBound C k w.length)=some [b] ∧ (b=true ↔
      ambientEq (knotSet v) {x | x 2=0 ∧ x 0^2+x 1^2=1})

end
end Atlas500.B
