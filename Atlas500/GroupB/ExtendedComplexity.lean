import GroupB.Query

namespace Atlas500.B.Extended
open Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def Ucode (n : ℕ) := frame (((List.range (n.log2+1)).reverse).map n.testBit)
def savedGate (g : Gate) := List.ofFn (fun j : Fin 3 => g.tag.testBit (2-j.val))++g.refs.flatMap Ucode
def savedBC (c : BC) := unary c.inputs++[false]++Ucode c.gates.length++Ucode c.outputs.length++
  c.gates.flatMap savedGate++c.outputs.flatMap Ucode
def residue {q : ℕ} (j : Fin q) := List.ofFn (fun i : Fin ((q-1).log2+1) => j.val.testBit ((q-1).log2-i.val))
def lweIOExp (m : ℕ → ℕ) (real : Bool) : Experiment := fun n f =>
  let q := leastPrime (n^4)
  let enc := fun (A : Fin (m n) → Fin n → Fin q) (y : Fin (m n) → Fin q) =>
    tuple [Ucode n,Ucode (m n),Ucode q,(List.ofFn (fun i => (List.ofFn (A i)).flatMap residue)).flatten,(List.ofFn y).flatMap residue]
  meanFin (fun A => if real then meanFin (fun s : Fin n → Fin q => ∑ y : Fin (m n) → Fin q,
    (∏ i, modNoise q ((n:ℝ)^2) ((y i).val-(∑ j, ((A i j).val:ℤ)*(s j).val)))*f (enc A y)) else meanFin (fun y => f (enc A y)))

def lweObfuscation : Prop := (∀ m : ℕ → ℕ, polynomialN m → (∀ n, m n≥1) → indist true (lweIOExp m true) (lweIOExp m false)) →
  ∃ O : Sampler (ℕ × BC) BC, let enc := fun (p : ℕ × BC) => tuple [unary p.1,savedBC p.2]
  fastSampler enc savedBC O ∧ (∀ n≥2, ∀ c : BC, c.valid → c.outputs.length≥1 → ∀ r : Cube (randLen O enc (n,c)),
    let d := O.sample (n,c) (List.ofFn r); d.valid ∧ d.inputs=c.inputs ∧ d.outputs.length=c.outputs.length) ∧
  (∀ F : ℕ → BC, polynomialN (fun n => (savedBC (F n)).length) → (∀ n≥2, (F n).valid ∧ (F n).outputs.length≥1) →
    negligible (fun n => mean O enc (n,F n) (fun d => indicator (¬eqCircuit (F n) d)))) ∧
  ∀ F G : ℕ → BC, polynomialN (fun n => (savedBC (F n)).length) →
    (∀ n≥2, (F n).valid ∧ (F n).outputs.length≥1 ∧ (G n).valid ∧ (savedBC (F n)).length=(savedBC (G n)).length ∧ eqCircuit (F n) (G n)) →
    indist true (fun n f => mean O enc (n,F n) (fun d => f (savedBC d))) (fun n f => mean O enc (n,G n) (fun d => f (savedBC d)))

abbrev BitsOn {w : ℕ} (S : Finset (Fin w)) := S → Bool
structure LocalTurn (X Y : Type) {w : ℕ} (S : Finset (Fin w)) where
  A : X → QM (BitsOn S)
  B : Y → QM (BitsOn Sᶜ)
def LocalTurn.valid {X Y w S} (u : @LocalTurn X Y w S) := (∀ x, unitaryM (u.A x)) ∧ (∀ y, unitaryM (u.B y))
def LocalTurn.move {X Y w S} (u : @LocalTurn X Y w S) (x : X) (y : Y) (v : QState w) : QState w :=
  matVecQ (fun z z' => u.A x (fun i => z i.val) (fun i => z' i.val)*u.B y (fun i => z i.val) (fun i => z' i.val)) v
def transfer {w} (S : Finset (Fin w)) (wire : Fin w) := if wire∈S then S.erase wire else insert wire S

/-- S lists the qubits currently held by Alice. A quantum transfer changes owner.
A classical transfer broadcasts its measured bit and costs the same single qubit.
Both parties may coherently retain all their private outcomes and work registers. -/
inductive Comm (X Y : Type) (w : ℕ) : ℕ → Finset (Fin w) → Type
 | done {t S} (answer : Y → QM (BitsOn Sᶜ)) : Comm X Y w t S
 | quantum {t S} (u : LocalTurn X Y S) (i : Fin w) (after : Comm X Y w t (transfer S i)) : Comm X Y w (t+1) S
 | classicalBit {t S} (u : LocalTurn X Y S) (i : Fin w) (after : Bool → Comm X Y w t S) : Comm X Y w (t+1) S
def Comm.valid {X Y w} : {t : ℕ} → {S : Finset (Fin w)} → Comm X Y w t S → Prop
 | _, _, .done E => ∀ y, effect (E y)
 | _, _, .quantum u _ next => u.valid ∧ next.valid
 | _, _, .classicalBit u _ next => u.valid ∧ ∀ b, (next b).valid
def Comm.accept {X Y w} (x : X) (y : Y) : {t : ℕ} → {S : Finset (Fin w)} → Comm X Y w t S → QState w → ℝ
 | _, S, .done E, v => form (fun z z' => if ∀ i : S, z i.val=z' i.val then
     E y (fun i => z i.val) (fun i => z' i.val) else 0) v
 | _, _, .quantum u _ next, v => next.accept x y (u.move x y v)
 | _, _, .classicalBit u i next, v => let u' := u.move x y v
   ∑ b : Bool, (next b).accept x y (fun z => if z i=b then u' z else 0)

def commComplexity {X Y : Type} (D : X → Y → Prop) (f : X → Y → Bool) := sInf {t : ℕ |
  ∃ w S, ∃ c : Comm X Y w t S, c.valid ∧ ∃ v : QState w, unitState v ∧ ∀ x y, D x y → goodProb (f x y) (c.accept x y v)}
def noDummy {n} (D : Set (Cube n)) (f : Cube n → Bool) := sInf {t : ℕ | ∃ w : ℕ, 0<w ∧
  let reg := Fin n × Bool × Fin w
  ∃ (v : reg → ℂ) (U : Fin t → QM reg) (E : QM reg), normSqV v=1 ∧ (∀ i, unitaryM (U i)) ∧ effect E ∧
  ∀ x∈D, goodProb (f x) (form E ((List.finRange t).foldl (fun a i => matVecQ (U i)
    (fun (j,b,z) => a (j,xor b (x j),z))) v))}
def lifting : Prop := ∃ (C : ℝ) (k : ℕ), C≥1 ∧ ∀ n≥2, ∃ a b : ℕ, a≥1 ∧ b≥1 ∧ ∃ g : Cube a → Cube b → Bool,
  (∃ x y u v, g x y≠g u v) ∧ ∀ D : Set (Cube n), ∀ f : Cube n → Bool,
    let z := fun (x : Fin n → Cube a) (y : Fin n → Cube b) i => g (x i) (y i)
    let cost := commComplexity (fun x y => z x y∈D) (fun x y => f (z x y))
    let q := noDummy D f
    (q:ℝ)/(C*(logtwo n)^k)≤cost ∧ (cost:ℝ)≤C*(logtwo n)^k*q
end
end Atlas500.B.Extended
