import GroupB.Geometry
import GroupB.ArithmeticMachine
import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
inductive Arith | plus | minus | times | divide
inductive ROp where
  | halt
  | literal (dst : ℕ) (v : ℝ)
  | intLit (dst v : ℕ)
  | bin (dst l r : ℕ) (op : Arith)
  | sqrt (dst src : ℕ)
  | iadd (dst a b : ℕ)
  | isub (dst a b : ℕ)
  | imul (dst a b : ℕ)
  | intoReal (dst src : ℕ)
  | load (dst addr : ℕ)
  | store (addr src : ℕ)
  | readInput (dst addr : ℕ)
  | branch (l r yes no : ℕ)
  | ibranch (l r yes no : ℕ)
  | emit (src : ℕ)
  | coin (dst : ℕ)
  | jump (pc : ℕ)
structure RState where
  limit : ℕ := 0
  pc : ℕ := 0
  ints : ℕ → ℕ := fun _ => 0
  regs : ℕ → ℝ := fun _ => 0
  mem : ℕ → ℝ := fun _ => 0
  output : List ℝ := []

def rrun (prog : List ROp) (input : List ℝ) : ℕ → (ℕ→Bool) → RState → Option (List ℝ)
  | 0, _, _ => none
  | t+1, rand, s =>
    let next := {s with pc := s.pc+1}
    let cont := rrun prog input t (fun j => rand (j+1))
    let wr := fun i x => cont {next with regs:=Function.update s.regs i x}
    let wi := fun i x => if x ≤ s.limit then cont {next with ints:=Function.update s.ints i x} else none
    match prog[s.pc]? with
    | none => none | some .halt => some s.output.reverse
    | some (.literal d x) => wr d x | some (.intLit d n) => wi d n
    | some (.bin d a b op) => match op with
      | .plus => wr d (s.regs a+s.regs b) | .minus => wr d (s.regs a-s.regs b)
      | .times => wr d (s.regs a*s.regs b) | .divide => if s.regs b=0 then none else wr d (s.regs a/s.regs b)
    | some (.sqrt d a) => if s.regs a<0 then none else wr d (Real.sqrt (s.regs a))
    | some (.iadd d a b) => wi d (s.ints a+s.ints b) | some (.isub d a b) => wi d (s.ints a-s.ints b)
    | some (.imul d a b) => wi d (s.ints a*s.ints b) | some (.intoReal d a) => wr d (s.ints a)
    | some (.load d a) => wr d (s.mem (s.ints a)) | some (.store a d) => cont {next with mem:=Function.update s.mem (s.ints a) (s.regs d)}
    | some (.readInput d a) => wr d (input[s.ints a]?.getD 0)
    | some (.branch a b i j) => cont {s with pc:=if s.regs a < s.regs b then i else j}
    | some (.ibranch a b i j) => cont {s with pc:=if s.ints a < s.ints b then i else j}
    | some (.emit d) => cont {next with output:=s.regs d::s.output}
    | some (.coin d) => wi d (if rand 0 then 1 else 0) | some (.jump pc) => cont {s with pc:=pc}

def ratProg (P : List ROp) := ∀ i x, ROp.literal i x ∈ P → ∃ q : ℚ, x=(q:ℝ)
def noSqrt (P : List ROp) := ∀ i j, ROp.sqrt i j ∉ P
def realDet (P : List ROp) (input : List ℝ) (t : ℕ) := rrun P input t (fun _=>false) {limit := (input.length+t+2)^3}
def rlist {d n} (x : Fin n → Vec d) := (List.ofFn (fun i => List.ofFn (x i))).flatten
def energy {n} (p : Fin n → Vec 3) := -∑ i, ∑ j, if i=j then 0 else Real.log (distanceE (p i) (p j))
def spherePts {n} (p : Fin n → Vec 3) := Function.Injective p ∧ ∀ i, lengthE (p i) = 1

def tcs6578 : Prop := ∃ (P : List ArithmeticMachine.Instruction) (C : ℝ) (K k : ℕ), C>0 ∧ K ≥ 1 ∧ k ≥ 1 ∧ ∀ n ≥ 2,
  ∃ x : Fin n → Vec 3, spherePts x ∧ ArithmeticMachine.deterministic ⟨.real, .tape, false, false⟩ P n [(n:ℝ)] (K*n^k) = some (rlist x) ∧
  ∀ y : Fin n → Vec 3, spherePts y → energy x ≤ energy y+C*Real.log n

abbrev GraphEdges (n : ℕ) := Finset (Fin n × Fin n)
def spanning {n} (edges : GraphEdges n) := edges.card+1=n ∧ (∀ e ∈ edges, e.1 < e.2) ∧
  ∀ i j, Relation.ReflTransGen (fun a b => (a,b)∈edges ∨ (b,a)∈edges) i j
def edgeCost {n d} (p : Fin n → Vec d) (E : GraphEdges n) := ∑ e ∈ E, distanceE (p e.1) (p e.2)
def edgeOutput {n} (l : List (Fin n × Fin n)) : List ℝ := l.flatMap (fun (a,b) => [(a.val:ℝ),(b.val:ℝ)])
def matchEdges {n} (edges : GraphEdges n) := (∀ e ∈ edges, e.1 < e.2) ∧
  ∀ i, (edges.filter (fun p => i=p.1 ∨ i=p.2)).card=1

def tcs0403 : Prop := ∀ d : ℕ, d ≥ 3 → ∃ (P : List ArithmeticMachine.Instruction) (C : ℝ) (a w : ℕ), 0 < w ∧ C>0 ∧ a ≥ 1 ∧
  ∀ n : ℕ, n ≥ 2 → ∀ p : Fin n → Vec d, Function.Injective p → ∃ l : List (Fin n × Fin n), l.Nodup ∧
    spanning l.toFinset ∧ (∀ T, spanning T → edgeCost p l.toFinset ≤ edgeCost p T) ∧
    ArithmeticMachine.deterministic ⟨.rational, .sized w true false, true, false⟩ P n ((n:ℝ)::rlist p) ⌊C*n*(logtwo (n+2))^a⌋₊ = some (edgeOutput l)

def tcs0408 : Prop := ∃ (P : List ArithmeticMachine.Instruction) (C : ℝ) (a w : ℕ), 0 < w ∧ C>0 ∧ a ≥ 1 ∧ ∀ n : ℕ, n ≥ 1 →
  ∀ p : Fin (2*n) → Vec 2, Function.Injective p → ∃ l : List (Fin (2*n) × Fin (2*n)), l.Nodup ∧
    matchEdges l.toFinset ∧ (∀ S, matchEdges S → edgeCost p l.toFinset ≤ edgeCost p S) ∧
    ArithmeticMachine.deterministic ⟨.rational, .sized w true false, true, false⟩ P n ((n:ℝ)::rlist p) ⌊C*n*(logtwo (n+2))^a⌋₊ = some (edgeOutput l)

def permCost {n d} (r b : Fin n → Vec d) (σ : Equiv.Perm (Fin n)) := ∑ i, distanceE (r i) (b (σ i))
def tcs7377 : Prop := ∃ (P : List ArithmeticMachine.Instruction) (D C : ℝ), 0 < D ∧ C>0 ∧ ∀ n : ℕ, n ≥ 1 →
  ∀ r b : Fin n → Vec 2, let t := ⌊C*(n:ℝ)^(2-D)⌋₊
    let result := fun (coins : Cube t) => ArithmeticMachine.compute ⟨.rational, .ordinary, true, true⟩ P n ([(n:ℝ)]++rlist r++rlist b) t (fun j => atD coins j)
    (∀ coins, (result coins).isSome) ∧ frac (fun coins => ∃ σ : Equiv.Perm (Fin n),
      result coins=some (List.ofFn (fun i => ((σ i).val:ℝ))) ∧ ∀ τ, permCost r b σ ≤ permCost r b τ) ≥ 2/3
where atD {n : ℕ} (f : Cube n) (j : ℕ) : Bool := if h : j<n then f ⟨j,h⟩ else false

def tcs0398 : Prop := ∃ (M : TM) (C k : ℕ), ∀ n : ℕ, 3 ≤ n → ∀ p : Fin n → Fin 2 → ℚ,
  Function.Injective p → let w := matWord encRat p
    let len := fun σ : Equiv.Perm (Fin n) => ∑ i : Fin n, distanceE (fun j => (p (σ i) j : ℝ))
        (fun j => (p (σ ⟨(i.val+1)%n,Nat.mod_lt _ (Nat.zero_lt_of_lt i.isLt)⟩) j : ℝ))
    ∃ σ : Equiv.Perm (Fin n), det M w (polyBound C k w.length) = some (vector (fun j : Fin n => encNat j.val) σ) ∧ ∀ τ, len τ ≤ len σ

end
end Atlas500.B
