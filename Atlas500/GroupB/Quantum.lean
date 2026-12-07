import GroupB.Circuits
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Matrix.Basic

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

inductive QGate | h (i : ℕ) | t (i : ℕ) | cx (i j : ℕ)
def QGate.code : QGate → Word
  | .h i => [false,false] ++ encNat i | .t i => [false,true] ++ encNat i | .cx i j => [true] ++ encNat i ++ encNat j

def QGate.valid (m : ℕ) : QGate → Prop | .h i | .t i => i<m | .cx i j => i<m ∧ j<m ∧ i≠j
abbrev QState (n : ℕ) := Cube n → ℂ
def unitState {n} (v : QState n) := ∑ x, Complex.normSq (v x) = 1

def atBit {n} (x : Cube n) (i : ℕ) := if h : i < n then x ⟨i,h⟩ else false
def setBit {n} (x : Cube n) (i : ℕ) (b : Bool) : Cube n := fun j => if j.val=i then b else x j

def qgate {n} (v : QState n) (g : QGate) (x : Cube n) : ℂ := match g with
  | .h i => (v (setBit x i false) + (if atBit x i then -1 else 1)*v (setBit x i true))/(Real.sqrt 2 : ℝ)
  | .t i => if atBit x i then Complex.exp ((Real.pi : ℂ)*Complex.I/4)*v x else v x
  | .cx i j => if atBit x i then v (setBit x j (!(atBit x j))) else v x
structure QC where
  wires : ℕ
  gates : List QGate
  out : ℕ

def QC.valid (c : QC) := c.out < c.wires ∧ ∀ g ∈ c.gates, g.valid c.wires
def QC.code (c : QC) := encNat c.wires ++ encNat c.out ++ encNat c.gates.length ++ c.gates.flatMap QGate.code
def qcAccept (c : QC) {p q : ℕ} (a : QState p) (b : QState q) : ℝ :=
  let start : QState c.wires := fun x =>
    if ∀ j : Fin c.wires, p+q ≤ j.val → x j=false then
      a (fun i => atBit x i.val)*b (fun i => atBit x (p+i.val)) else 0
  let v := c.gates.foldl qgate start
  ∑ x, if atBit x c.out then Complex.normSq (v x) else 0

def uniformQC (p q : ℕ → ℕ) (F : Word → QC) : Prop := efficient id QC.code F ∧
  efficient unary unary p ∧ efficient unary unary q ∧ ∃ B k : ℕ, ∀ x,
  (F x).valid ∧ p x.length+q x.length ≤ (F x).wires ∧ (F x).wires ≤ polyBound B k x.length

def basis {n} (w : Cube n) (x : Cube n) : ℂ := if x=w then 1 else 0
def vzero : QState 0 := fun _ => 1

def bqp (L : Language) := ∃ F, uniformQC (fun _ => 0) (fun _ => 0) F ∧ ∀ x,
  (L x → qcAccept (F x) vzero vzero ≥ 2/3) ∧ (¬ L x → qcAccept (F x) vzero vzero ≤ 1/3)

/-- A single generator seeing only the input length prints a circuit. The data
bits themselves initialize its first n wires in the computational basis. -/
def lengthBQP (L : Language) : Prop :=
  ∃ (F : ℕ → QC) (B k : ℕ), efficient unary QC.code F ∧ ∀ n, let c := F n
    c.valid ∧ n+1 ≤ c.wires ∧ c.wires ≤ polyBound B k n ∧ c.gates.length ≤ polyBound B k n ∧
    ∀ x : Cube n, (L (List.ofFn x) → 2/3 ≤ qcAccept c (basis x) vzero) ∧
      (¬L (List.ofFn x) → qcAccept c (basis x) vzero ≤ 1/3)

def tcs0036 : Prop := ∃ L, lengthBQP L ∧ ¬ InBPP L
def tcs0037 : Prop := ∃ L, InNP L ∧ ¬ lengthBQP L

def witOK (classicalOnly : Bool) {n} (a : QState n) := unitState a ∧ (classicalOnly=true → ∃ x, a=basis x)
def qma (classicalOnly two : Bool) (Y N : Language) : Prop :=
  ∃ p q F, uniformQC p q F ∧ (two=false → ∀ n, q n = 0) ∧ ∀ x,
  (Y x → ∃ (a : QState (p x.length)) (b : QState (q x.length)), witOK classicalOnly a ∧ witOK classicalOnly b ∧ qcAccept (F x) a b ≥ 2/3) ∧
  (N x → ∀ (a : QState (p x.length)) (b : QState (q x.length)), witOK classicalOnly a → witOK classicalOnly b → qcAccept (F x) a b ≤ 1/3)

def tcs6448 : Prop := ∀ Y N, (∀ x, ¬(Y x ∧ N x)) → qma false false Y N → qma true false Y N
def tcs2229 : Prop := ∀ Y N, (∀ x, ¬(Y x ∧ N x)) → qma false true Y N → qma false false Y N

def adviceBQP (classicalOnly : Bool) (L : Language) : Prop :=
  ∃ p F, uniformQC p (fun _ => 0) F ∧ ∃ a : (n : ℕ) → QState (p n), (∀ n, witOK classicalOnly (a n)) ∧
  ∀ x, (L x → 2/3 ≤ qcAccept (F x) (a x.length) vzero) ∧ (¬L x → qcAccept (F x) (a x.length) vzero ≤ 1/3)
def tcs6449 : Prop := ∀ L, adviceBQP false L → adviceBQP true L

def graphWord {n} (G : Fin n → Fin n → Bool) :=
  frame (((List.range (n.log2+1)).reverse).map n.testBit) ++ (List.ofFn (fun i => List.ofFn (G i))).flatten
def simpleGraph {n} (G : Fin n → Fin n → Bool) := (∀ i, G i i=false) ∧ ∀ i j, G i j = G j i
def gi (w : Word) := ∃ (n : ℕ) (G H : Fin n → Fin n → Bool), simpleGraph G ∧ simpleGraph H ∧
  w=graphWord G ++ graphWord H ∧ ∃ σ : Equiv.Perm (Fin n), ∀ i j, G i j = H (σ i) (σ j)
def tcs6522 : Prop := bqp gi

abbrev QM (α : Type) := Matrix α α ℂ

def herm {α : Type} (A : QM α) := ∀ i j, A i j=star (A j i)
def form {α : Type} [Fintype α] (A : QM α) (x : α → ℂ) := (∑ i, ∑ j, star (x i) * A i j * x j).re
def psd {α : Type} [Fintype α] (A : QM α) := herm A ∧ ∀ x, 0 ≤ form A x
def state {α : Type} [Fintype α] (A : QM α) := psd A ∧ ∑ i, A i i = 1

def tcs6518 : Prop := ∃ a b : ℕ, 2 ≤ a ∧ 2 ≤ b ∧ ∃ ρ : QM (Fin a × Fin b), state ρ ∧
  (let pt : QM (Fin a × Fin b) := fun (i,j) (k,l) => ρ (i,l) (k,j)
   (∃ x, form pt x < 0) ∧ ∀ k ≥ 1, ∀ (u v : (Fin k → Fin a) → ℂ) (w z : (Fin k → Fin b) → ℂ),
     let vec := fun (p : (Fin k → Fin a) × (Fin k → Fin b)) => u p.1 * w p.2 + v p.1 * z p.2
     form (fun p q => ∏ i, pt (p.1 i,p.2 i) (q.1 i,q.2 i)) vec ≥ 0)

abbrev Obs (answers : Type) (h : ℕ) := answers → QM (Fin h)
def povm {A : Type} [Fintype A] {h : ℕ} (P : Obs A h) := (∀ a, psd (P a)) ∧ ∀ i j, ∑ a, P a i j = if i=j then 1 else 0
structure Game (X Y A B : Type) where
  prob : X → Y → ℝ
  win : X → Y → A → B → Bool

def gameVal {X Y A B : Type} [Fintype X] [Fintype Y] [Fintype A] [Fintype B] (G : Game X Y A B) :=
  sSup {s : ℝ | ∃ h k : ℕ, 0 < h ∧ 0 < k ∧ ∃ v : Fin h × Fin k → ℂ, ∑ i, Complex.normSq (v i) = 1 ∧
    ∃ (M : X → Obs A h) (N : Y → Obs B k), (∀ x, povm (M x)) ∧ (∀ y, povm (N y)) ∧
    s=∑ x, ∑ y, G.prob x y * ∑ a, ∑ b, if G.win x y a b then
      form (fun i j => M x a i.1 j.1 * N y b i.2 j.2) v else 0}

def repGame {X Y A B : Type} (G : Game X Y A B) (n : ℕ) : Game (Fin n → X) (Fin n → Y) (Fin n → A) (Fin n → B) where
  prob x y := ∏ i, G.prob (x i) (y i)
  win x y a b := decide (∀ i, G.win (x i) (y i) (a i) (b i) = true)

def tcs5077 : Prop := ∀ x y a b : ℕ, 0<x → 0<y → 0<a → 0<b → ∀ G : Game (Fin x) (Fin y) (Fin a) (Fin b),
  (∀ i j, 0 ≤ G.prob i j) → ∑ i, ∑ j, G.prob i j = 1 → gameVal G < 1 → ∃ c : ℝ, 0<c ∧
  ∀ n : ℕ, 1 ≤ n → gameVal (repGame G n) ≤ Real.exp (-c*n)
end
end Atlas500.B
