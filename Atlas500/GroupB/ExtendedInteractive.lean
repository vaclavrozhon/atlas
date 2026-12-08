import GroupB.ProofSystems
import GroupB.ExtendedStatistics

namespace Atlas500.B.Extended
open Atlas500.B MeasureTheory ProbabilityTheory
open scoped BigOperators
noncomputable section
open Classical

/-- Following a fixed transcript, state vectors remain unnormalized. Their squared
norms are the probabilities of all previously announced measurement results. -/
def qHistory (m : ℕ) (F : Word → QC) (x : Word) :
    List Word → List Word → QState m → QState m
 | acc, q::y::rest, v =>
   let c := F (tuple [x,tuple (acc++[q]),unary y.length])
   let u := c.gates.foldl qgate v
   qHistory m F x (acc++[q,y]) rest (fun z => if (List.ofFn z).take y.length=y then u z else 0)
 | _, _, v => v

def efficientInteractiveQuantum (P : InteractiveP) (V : Verifier) :=
  ∃ (m : ℕ → ℕ) (F : Word → QC), efficient unary unary m ∧ efficient id (fun c => tuple (c.gates.map QGate.code)) F ∧
  (∀ x : Word, V.width x.length≤m x.length) ∧
  ∀ x pre q k (b : Cube k), k≤m x.length → ∀ c : QC, c=F (tuple [x,tuple (pre++[q]),unary k]) →
    (∀ g∈c.gates, g.valid (m x.length)) ∧
    let v := qHistory (m x.length) F x [] pre init0
    let u := c.gates.foldl qgate v
    (pre.length%2=0 ∧ normSqV v>0 → P x (pre++[q]) k b =
      (∑ z : Cube (m x.length), if (List.ofFn z).take k=List.ofFn b then Complex.normSq (u z) else 0)/normSqV v)

/-- The published circuit format uses a unary wire count and one-based wire names. -/
def verificationCircuitCode (c : QC) : Word :=
  let index := fun (i : ℕ) => frame (((List.range (i.log2+1)).reverse).map i.testBit)
  let gate : QGate → Word
    | .h i => [false,false] ++ index (i+1)
    | .t i => [false,true] ++ index (i+1)
    | .cx i j => [true,false] ++ index (i+1) ++ index (j+1)
  unary c.wires ++ [false] ++ index c.gates.length ++ index (c.out+1) ++ c.gates.flatMap gate

def classicalQuantumVerification : Prop := ∃ (V : Verifier) (P : InteractiveP),
  efficientInteractiveQuantum P V ∧
  proveLanguage V P
    (fun w => ∃ c : QC, w=verificationCircuitCode c ∧ c.valid ∧ qcAccept c vzero vzero≥2/3)
    (fun w => ∃ c : QC, w=verificationCircuitCode c ∧ c.valid ∧ qcAccept c vzero vzero≤1/3) (fun _=>1/3) ∧
  ∀ w, (¬ ∃ c : QC, c.valid ∧ verificationCircuitCode c = w) →
    ∀ C : InteractiveP, properP C → proofExp V C w [] (fun _ b => indicator (b=true)) = 0

abbrev Layers (H : ℕ) := Fin (H+1) → ℕ
abbrev PolicyF {H} (s : Layers H) := (i : Fin (H+1)) → Fin (s i) → Bool
abbrev Path {H} (s : Layers H) := (i : Fin (H+1)) → Fin (s i)
abbrev Visits {H} (s : Layers H) := Path s × Cube (H+1)
structure MDP {H} (s : Layers H) where
  trans : (i : Fin H) → Fin (s i.castSucc) → Bool → Fin (s i.succ) → ℝ
  reward : Fin (s (Fin.last H)) → Bool → Measure ℝ
def MDP.valid {H s} (M : @MDP H s) := (∀ i z a, distribution (M.trans i z a)) ∧
  ∀ z a, M.reward z a Set.univ=1 ∧ M.reward z a (Set.Icc 0 1)=1
def transitions {H s} (M : @MDP H s) (start : Fin (s 0)) (path : Path s) (a : Cube (H+1)) :=
  if path 0=start then ∏ i : Fin H, M.trans i (path i.castSucc) (a i.castSucc) (path i.succ) else 0
def value {H s} (M : @MDP H s) (start : Fin (s 0)) (π : PolicyF s) :=
  ∑ path : Path s, let a := fun i => π i (path i)
    transitions M start path a * ∫ r, r ∂(M.reward (path (Fin.last H)) (a (Fin.last H)))

abbrev Behavior {H} (s : Layers H) (t : ℕ) := Fin t → Fin (H+1) → (Fin t → Visits s) → Vec t → ℝ
def online {H s t} (A : @Behavior H s t) := (∀ j h e, Measurable (A j h e) ∧ ∀ r, 0≤A j h e r ∧ A j h e r≤1) ∧
  ∀ j h e e' r r', (∀ i, i<j → e i=e' i ∧ r i=r' i) →
    (∀ i, i≤h → (e j).1 i=(e' j).1 i) → (∀ i, i<h → (e j).2 i=(e' j).2 i) → A j h e r=A j h e' r'

/-- Existence of a proper online learner with a given budget of complete episodes. -/
def learnsInEpisodes {H s} (policies : Finset (@PolicyF H s)) (init : Fin (s 0)) (ε : ℝ) (t : ℕ) : Prop :=
  ∃ (A : Behavior s t) (O : (Fin t → Visits s) → Vec t → policies → ℝ),
    online A ∧ (∀ e, (∀ π, Measurable (fun z => O e z π)) ∧ ∀ z, distribution (O e z)) ∧
    ∀ M : MDP s, M.valid →
      (∑ e : Fin t → Visits s, let law := fun j : Fin t => M.reward ((e j).1 (Fin.last H)) ((e j).2 (Fin.last H))
        ∫ r : Vec t, (∏ j, transitions M init (e j).1 (e j).2 *
          ∏ h, (if (e j).2 h then A j h e r else 1-A j h e r))*
          (∑ π : policies, O e r π*indicator (∀ other∈policies, value M init other≤value M init π.val+ε))
          ∂(Measure.pi law)) ≥ 2/3

def episodesFull {H s} (policies : Finset (@PolicyF H s)) (init : Fin (s 0)) (ε : ℝ) :=
  sInf {t : ℕ | learnsInEpisodes policies init ε t}
/-- The submitted function sees the public horizon (number of state layers).
The episode evaluator uses H as the last zero-based index, hence has H+1 layers. -/
abbrev RLProfile := (H : ℕ) → (positive : 0<H) → (s : Fin H → ℕ) →
  Finset ((i : Fin H) → Fin (s i) → Bool) → Fin (s ⟨0,positive⟩) → ℝ → ℝ
def reinforcementLearning (guess : RLProfile) : Prop :=
  ∃ c C : ℝ, 0<c ∧ c≤C ∧ ∀ H s (policies : Finset (@PolicyF H s)) (init : Fin (s 0)) (ε : ℝ),
    (∀ i, 0<s i) → policies.Nonempty → 0<ε → ε<1/2 →
    let g := guess (H+1) (Nat.zero_lt_succ H) s policies init ε
    c*g ≤ (episodesFull policies init ε:ℝ)+1 ∧ (episodesFull policies init ε:ℝ)+1 ≤ C*g
end
end Atlas500.B.Extended
