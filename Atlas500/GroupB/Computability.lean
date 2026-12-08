import GroupB.Models
import Mathlib.Tactic.FinCases

namespace Atlas500.B
noncomputable section
open Classical
abbrev BBTable := Fin 6 → Bool → Bool × Bool × Option (Fin 6)
structure BBCfg where
  q : Option (Fin 6)
  head : ℤ
  cells : ℤ → Bool

def bbStep (M : BBTable) (c : BBCfg) : BBCfg := match c.q with
  | none => c
  | some q => let (bit,right,next) := M q (c.cells c.head)
              ⟨next, if right then c.head+1 else c.head-1, fun j => if j=c.head then bit else c.cells j⟩
def bbRun (M : BBTable) (t : ℕ) := (bbStep M)^[t] ⟨some 0,0,fun _ => false⟩
def haltAt (M : BBTable) (t : ℕ) := (bbRun M t).q = none ∧ ∀ s<t, (bbRun M s).q ≠ none
abbrev BBTransition := Bool × Bool × Option (Fin 6)

/-- Six explicit rows in state order A through F. Each pair gives the
zero-symbol and one-symbol transitions, respectively. -/
structure BBWitness where
  A : BBTransition × BBTransition
  B : BBTransition × BBTransition
  C : BBTransition × BBTransition
  D : BBTransition × BBTransition
  E : BBTransition × BBTransition
  F : BBTransition × BBTransition

def BBWitness.table (w : BBWitness) : BBTable := fun q b =>
  let r := match q with
    | 0 => w.A | 1 => w.B | 2 => w.C | 3 => w.D | 4 => w.E | 5 => w.F
  if b then r.2 else r.1

def BBWitness.ofTable (M : BBTable) : BBWitness :=
  let row := fun i => (M i false, M i true)
  ⟨row 0, row 1, row 2, row 3, row 4, row 5⟩

theorem BBWitness.ofTable_table (M : BBTable) : (BBWitness.ofTable M).table = M := by
  funext q b
  fin_cases q <;> cases b <;> rfl

def tcs6685 (candidate : BBWitness) : Prop :=
  ∃ t, haltAt candidate.table t ∧ ∀ M s, haltAt M s → s ≤ t

abbrev Cantor := ℕ → Bool
inductive CounterOp where
  | halt
  | inc (r target : ℕ)
  | dec (r ifZero ifPos : ℕ)
  | oracle (r no yes : ℕ)
/-- Unbounded natural counters, inc/zero-test/dec, and one membership-query instruction. -/
def counterRun (P : List CounterOp) (B : Cantor) : ℕ → ℕ → (ℕ → ℕ) → Option ℕ
  | 0, _, _ => none
  | t+1, q, R => match P[q]? with
    | none => none
    | some .halt => some (R 0)
    | some (.inc r next) => counterRun P B t next (Function.update R r (R r+1))
    | some (.dec r ifZero ifPos) => if R r=0 then counterRun P B t ifZero R else counterRun P B t ifPos (Function.update R r (R r-1))
    | some (.oracle r no yes) => counterRun P B t (if B (R r) then yes else no) R

def turingLE (A B : Cantor) := ∃ P, ∀ n, ∃ t, counterRun P B t 0 (Function.update (fun _ => 0) 0 n) = some (if A n then 1 else 0)
def degreeEq (A B : Cantor) := turingLE A B ∧ turingLE B A
/-- Automorphisms are represented by functions on representatives, respecting and reflecting the order. -/
def tcs6647 : Prop := ∀ F : Cantor → Cantor, (∀ X Y, turingLE X Y ↔ turingLE (F X) (F Y)) →
  (∀ Y, ∃ X, degreeEq (F X) Y) → ∀ X, degreeEq (F X) X

def enumerated (M : TM) (k : ℕ) (w : Word) := ∃ t, det M (encNat k ++ frame w) t = some [true]
def MLtest (M : TM) := ∀ k : ℕ, 1 ≤ k → ∀ n : ℕ,
  let count := (Finset.univ.filter (fun w : Cube n => ∃ s ≤ n, enumerated M k ((List.ofFn w).take s))).card
  count*2^k ≤ 2^n

def mlRandom (x : Cantor) := ∀ M, MLtest M → ∃ k ≥ 1, ∀ n, ¬enumerated M k ((List.range n).map x)
abbrev Hist := List (ℕ × Bool)
def history (h : Hist) := encNat h.length ++ h.flatMap (fun e => encNat e.1 ++ [e.2])
def bet (M : TM) (h : Hist) (j : ℕ) (q : ℚ) := ∃ t, det M (history h) t = some (encNat j ++ encRat q)
def legalBets (M : TM) := ∀ h : Hist, (h.map Prod.fst).Nodup → ∀ t out, det M (history h) t = some out →
  ∃ j q, out = encNat j ++ encRat q ∧ j ∉ h.map Prod.fst ∧ 0 ≤ q ∧ q ≤ 2
inductive Play (M : TM) (x : Cantor) : Hist → ℚ → Prop where
  | start : Play M x [] 1
  | move {h c j q} : Play M x h c → bet M h j q → Play M x (h++[(j,x j)]) (c*(if x j then 2-q else q))
def klRandom (x : Cantor) := ∀ M, legalBets M → ∃ C : ℚ, ∀ h c, Play M x h c → c ≤ C

def tcs6648 : Prop := ∀ x, klRandom x → mlRandom x
end
end Atlas500.B
