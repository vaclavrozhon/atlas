import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Card
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace Atlas500.B
open scoped BigOperators
abbrev Word := List Bool
abbrev Cube (n : ℕ) := Fin n → Bool

def natBits (n : ℕ) : Word :=
  ((List.range ((n+1).log2+1)).reverse.map (n+1).testBit)
def frame (x : Word) : Word := List.replicate x.length true ++ [false] ++ x
def encNat (n : ℕ) : Word := frame (natBits n)
def encInt (z : ℤ) : Word := decide (z < 0) :: encNat z.natAbs
def encRat (r : ℚ) : Word := encInt r.num ++ encNat r.den
def tuple (xs : List Word) : Word := xs.flatMap frame
def vector {n : ℕ} {α : Type} (enc : α → Word) (x : Fin n → α) : Word :=
  (List.ofFn x).flatMap enc
def unary (n : ℕ) : Word := List.replicate n true

def polyBound (B k t : ℕ) := B*(t+1)^k
inductive Move | left | stay | right
inductive Action (state cell tapes : Type) where
  | halt
  | step (next : state) (write : tapes → cell) (move : tapes → Move) (out : Option Bool)
/-- Finite, time-invariant transition table. Each step may read one independent fair coin
and append at most one output bit. Deterministic computations use the zero coin sequence. -/
structure TM where
  states : ℕ
  symbols : ℕ
  tapes : ℕ
  table : Fin (states+1) → (Fin (tapes+1) → Fin (symbols+3)) → Bool →
    Action (Fin (states+1)) (Fin (symbols+3)) (Fin (tapes+1))
structure Config (M : TM) where
  q : Fin (M.states+1)
  head : Fin (M.tapes+1) → ℤ
  cells : Fin (M.tapes+1) → ℤ → Fin (M.symbols+3)
  revOutput : Word

def initial (M : TM) (w : Word) : Config M :=
  ⟨0, fun _ => 0, fun i pos => if i = 0 ∧ pos ≥ 0 then
    match w[pos.toNat]? with | none => 0 | some false => 1 | some true => 2
    else 0, []⟩
def sim (M : TM) : ℕ → (ℕ → Bool) → Config M → Option Word
  | 0, _, _ => none
  | t+1, r, s => match M.table s.q (fun i => s.cells i (s.head i)) (r 0) with
    | .halt => some s.revOutput.reverse
    | .step next wr mv out => sim M t (fun j => r (j+1)) {
        q := next
        head := fun i => match mv i with | .left => s.head i-1 | .stay => s.head i | .right => s.head i+1
        cells := fun i j => if j = s.head i then wr i else s.cells i j
        revOutput := out.toList ++ s.revOutput }
def det (M : TM) (w : Word) (t : ℕ) := sim M t (fun _ => false) (initial M w)
def clocked (M : TM) (B k : ℕ) (w : Word) (r : Cube (polyBound B k w.length)) : Option Word :=
  sim M (polyBound B k w.length) (fun j => if h : j < polyBound B k w.length then r ⟨j,h⟩ else false) (initial M w)
noncomputable def frac {α : Type} [Fintype α] (p : α → Prop) : ℝ := by
  classical exact ((Finset.univ.filter p).card : ℝ) / Fintype.card α

def FP (f : Word → Word) : Prop := ∃ M : TM, ∃ B k : ℕ, ∀ w, det M w (polyBound B k w.length) = some (f w)
abbrev Language := Word → Prop
noncomputable def InP (L : Language) : Prop := ∃ M : TM, ∃ B k : ℕ, ∀ w,
  ∃ b : Bool, det M w (polyBound B k w.length) = some [b] ∧ (b = true ↔ L w)
noncomputable def InNP (L : Language) : Prop := ∃ (V : Language) (B k : ℕ), InP V ∧ ∀ w,
  L w ↔ ∃ cert : Word, cert.length ≤ polyBound B k w.length ∧ V (tuple [w,cert])
noncomputable def InBPP (L : Language) : Prop := ∃ M : TM, ∃ B k : ℕ, ∀ w,
  (∀ r, ∃ b : Bool, clocked M B k w r = some [b]) ∧ frac (fun r => ∃ b : Bool, clocked M B k w r = some [b] ∧ (b = true ↔ L w)) ≥ 2/3

def negligible (p : ℕ → ℝ) : Prop := ∀ d : ℕ, d ≥ 1 → ∃ N : ℕ, ∀ n ≥ N, p n ≤ 1 / (n : ℝ)^d

inductive Tree (Q A V : Type) : ℕ → Type where
  | ret {t} (v : V) : Tree Q A V t
  | ask {t} (q : Q) (next : A → Tree Q A V t) : Tree Q A V (t+1)
def answer {Q A V t} (f : Q → A) : Tree Q A V t → V
  | .ret v => v
  | .ask q k => answer f (k (f q))

noncomputable def logtwo (r : ℝ) := Real.log r / Real.log 2
end Atlas500.B
