import GroupC.Derandomization
import GroupC.Word
namespace Atlas500.GroupC
open AtlasA
noncomputable section
inductive Op where | conj | disj | neg | parity deriving DecidableEq
structure WireGate where
  kind : Op
  preds : List ℕ
def evalG (L : List WireGate) (start : Bits) := L.foldl (fun xs g =>
  let args := g.preds.map (fun j => xs.getD j false)
  xs ++ [match g.kind with | .conj => args.all id | .disj => args.any id | .neg => !(args.getD 0 false) | .parity => args.count true % 2 = 1]) start
def validG (initial : ℕ) (L : List WireGate) (o : ℕ) :=
  o < initial+L.length ∧ ∀ i : Fin L.length, ∀ j ∈ L[i.val].preds, j < initial+i.val
def depthG (tally : WireGate → ℕ) (initial : ℕ) (L : List WireGate) (o : ℕ) :=
  (L.foldl (fun prev g => prev ++ [tally g + (g.preds.map fun j => prev.getD j 0).foldl max 0])
    (List.replicate initial 0)).getD o 0
def generatorCircuit {n} (L : List WireGate) (o : ℕ) (u : Cube n) :=
  (evalG L (List.ofFn u ++ (List.ofFn u).map Bool.not ++ [false,true])).getD o false
def TCS6693 : Prop := ∀ k : ℕ, 1 ≤ k → ∃ (d : ℕ → ℕ) (G : (m : ℕ) → Cube (d m) → Cube m)
    (A B : TM) (c a : ℕ), Deterministic A ∧ Deterministic B ∧
    (∀ ε : ℝ, 0 < ε → ∃ M : ℕ, ∀ m ≥ M, (d m:ℝ) ≤ (m:ℝ)^ε) ∧
    ∀ m ≥ 1, let bound := poly c a (m+2^(d m))
    writes A (unary m) bound (bin (d m)) ∧ (∀ z, writes B (pair (unary m) (List.ofFn z)) bound (List.ofFn (G m z))) ∧
    ∀ (L : List WireGate) (o : ℕ), validG (2*m+2) L o → (∀ g ∈ L, g.kind ≠ .neg) →
    L.length ≤ m → depthG (fun _ => 1) (2*m+2) L o ≤ k →
    |avg (fun z => if generatorCircuit L o (G m z) then 1 else 0) -
     avg (fun u : Cube m => if generatorCircuit L o u then 1 else 0)| ≤ 1/4

def pInput (x : Bits) (k : ℕ) := pair x (bin k)
def computableParam (f : ℕ → ℕ) := ∃ F, Computed F ∧ ∀ k, F (bin k) = bin (f k)
def pReduce (R S : Bits → ℕ → Prop) := ∃ (M : TM) (f g : ℕ → ℕ) (d : ℕ),
  Deterministic M ∧ computableParam f ∧ computableParam g ∧ ∀ x k, ∃ y j, j ≤ g k ∧
    writes M (pInput x k) ((f k+1)*((pInput x k).length+1)^d) (pInput y j) ∧ (R x k ↔ S y j)
def wcs (t d : ℕ) (x : Bits) (k : ℕ) := ∃ (n o : ℕ) (L : List WireGate),
  validG n L o ∧ (∀ g ∈ L, g.preds.Nodup ∧ g.kind ≠ .parity ∧ (g.kind=.neg → g.preds.length=1)) ∧
  x=codeNat n++codeNat o++listCode (fun g : WireGate => codeNat (match g.kind with
    | .neg => 1 | .conj => 2 | .disj => 3 | .parity => 4) ++ listCode codeNat g.preds) L ∧
    depthG (fun _ => 1) n L o ≤ d ∧ depthG (fun g => if 2<g.preds.length then 1 else 0) n L o ≤ t ∧
    ∃ a : Cube n, (List.ofFn a).count true = k ∧ (evalG L (List.ofFn a)).getD o false=true
def wclass (t : ℕ) (L : Bits → ℕ → Prop) := ∃ d ≥ 1, pReduce L (wcs t d)
def TCS6731 : Prop := ∀ t ≥ 1, ∃ L, wclass (t+1) L ∧ ¬wclass t L

inductive RingOp where | add | sub | mul
structure ArithGate where
  op : RingOp
  u : ℕ
  v : ℕ
def productCost (n : ℕ) (budget : ℕ) := ∃ (constants : List ℂ) (gates : List ArithGate)
  (out : Fin n → Fin n → ℕ), gates.length ≤ budget ∧
  (∀ i : Fin gates.length, gates[i.val].u < 2*n*n+constants.length+i.val ∧ gates[i.val].v < 2*n*n+constants.length+i.val) ∧
  (∀ i j, out i j < 2*n*n + constants.length + gates.length) ∧
  ∀ A B : Fin n → Fin n → ℂ, let initialValues :=
    (List.ofFn (fun i => List.ofFn (A i))).flatten ++ (List.ofFn fun i => List.ofFn (B i)).flatten ++ constants
  let values := gates.foldl (fun xs g =>
    let u := xs.getD g.u 0; let v := xs.getD g.v 0
    xs ++ [match g.op with | .add => u+v | .sub => u-v | .mul => u*v]) initialValues
  ∀ i j, values.getD (out i j) 0 = ∑ f, A i f * B f j
def omegaMatrix := sInf {e : ℝ | 0 ≤ e ∧ ∃ (C N : ℕ), ∀ n ≥ max 1 N, productCost n ((C+1)*WordRAM.funds n e)}
def cliqueRate (k : ℕ) : ℝ := by
  classical
  exact sInf {e : ℝ | 0 ≤ e ∧ ∃ (p : WordRAM.Program) (B C : ℕ), 3 ≤ B ∧
    ∀ n ≥ k, ∀ G : Graph n,
    WordRAM.runs p (B*WordRAM.clog (n+2)) ((C+1)*WordRAM.funds n e)
      ((n:ℤ)::((List.ofFn (fun i => List.ofFn (fun j => (decide (G.Adj i j)).toNat))).flatten.map Int.ofNat))
      (WordRAM.yes (k ≤ G.cliqueNum))}
def TCS6597 : Prop :=
  sSup {r : ℝ | ∀ ε : ℝ, 0 < ε → ∃ K, ∀ k ≥ max 3 K, r-ε ≤ cliqueRate k/k} = omegaMatrix/3
end
end Atlas500.GroupC
