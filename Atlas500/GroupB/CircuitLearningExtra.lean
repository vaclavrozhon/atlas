import GroupA.Finite

/-! Adaptive membership-query machines have a persistent editable query tape. One move
updates one cell. A query consults the current string and keeps the tape for subsequent
queries. A submitted word of the wrong length is an invalid computation. -/
namespace TCS500.Full.B.CircuitLearning
open AtlasA
open scoped BigOperators
abbrev Cube (n : Nat) := Fin n → Bool
noncomputable section
open Classical

inductive Family where | ac | prime (p : Nat) | acc | tc | nc | formula | circuit
def legalFamily : Family → Prop | .prime p => Nat.Prime p | _ => True
structure Params where
  exponent : Nat
  depth : Nat
  modulus : Nat
def Params.ok (θ : Params) := 1≤θ.exponent ∧ 1≤θ.depth ∧ 2≤θ.modulus
def base : Family → Params → Basis
  | .ac,_ => .tc true | .prime p,_ => .acc p | .acc,θ => .acc θ.modulus | .tc,_ => .tc true
  | _,_ => .dm
def wires (c : Circuit) := (c.gates.map fun g => g.wires.length).sum
def classCircuit (F : Family) (θ : Params) (n : Nat) (c : Circuit) :=
  let b:=base F θ
  c.valid n b ∧ c.outs.length=1 ∧ wires c≤n^θ.exponent ∧
  match F with
  | .ac => (∀ g ∈ c.gates, match g.kind with | .and | .or | .neg => True | _ => False) ∧ c.depth b n ≤ θ.depth
  | .prime _ | .acc | .tc => c.depth b n ≤ θ.depth
  | .nc => c.depth b n ≤ θ.depth * n.log2.succ
  | .formula => ∀ i : Fin c.gates.length, (c.gates.flatMap Gate.wires ++ c.outs).count (n+2+i.val) ≤ 1
  | .circuit => True
def ordinary (c : Circuit) (n : Nat) := c.valid n .dm ∧ c.outs.length=1
def result (c : Circuit) (b : Basis) {n : Nat} (x : Cube n) := (c.eval b (List.ofFn x)).getD 0 false
def belongs (F : Family) (θ : Params) (n : Nat) (f : Cube n → Bool) :=
  ∃ c : Circuit, classCircuit F θ n c ∧ ∀ x, result c (base F θ) x=f x
def nums (xs : List Nat) := codeNat xs.length ++ xs.flatMap codeNat
def tag : Kind → List Nat
  | .and => [0] | .or => [1] | .neg => [2] | .majority => [3] | .mod m => [4,m]
  | .binary f => [5]++(List.ofFn f).map Bool.toNat | .const b => [6,b.toNat]
def circuitCode (c : Circuit) := codeNat c.gates.length ++ (c.gates.flatMap fun g => nums (tag g.kind) ++ nums g.wires) ++ nums c.outs

inductive Port where | idle | output (b : Bool) | queryCell (value : Option Bool) (direction : Motion)
inductive Command (Q Γ I : Type) where
  | halt (accept : Bool) | coin (no yes : Q) | ask (no yes : Q)
  | move (q : Q) (input : Motion) (write : I → Γ) (motion : I → Motion) (port : Port)
structure Machine where
  states : Nat
  symbols : Nat
  tapes : Nat
  table : Fin (states+1) → InSym → (Fin tapes → Fin (symbols+1)) → Option Bool →
    Command (Fin (states+1)) (Fin (symbols+1)) (Fin tapes)
structure State (M : Machine) where
  q : Fin (M.states+1)
  inp : Int
  head : Fin M.tapes → Int
  cells : Fin M.tapes → Int → Fin (M.symbols+1)
  queryHead : Nat
  queryBound : Nat
  queryCells : Nat → Option Bool
  outRev : Bits
def start (M : Machine) : State M := ⟨0,0,fun _ => 0,fun _ _ => 0,0,0,fun _ => none,[]⟩
def queryWord {M : Machine} (s : State M) : Bits :=
  (((List.range s.queryBound).map s.queryCells).takeWhile Option.isSome).filterMap id

inductive Step (S : Type) where | invalid | done (accept : Bool) (out : Bits) | go (s : S) | fork (p : ℝ) (a b : S)
def step (M : Machine) (x : Bits) (oracle : Bits → Option ℝ) (s : State M) : Step (State M) :=
  match M.table s.q (symbolAt x s.inp) (fun i => s.cells i (s.head i)) (s.queryCells s.queryHead) with
  | .halt b => .done b s.outRev.reverse
  | .coin no yes => .fork (1/2) {s with q:=no} {s with q:=yes}
  | .ask no yes => match oracle (queryWord s) with
    | none => .invalid | some p => .fork p {s with q:=no} {s with q:=yes}
  | .move q dir v motion port => .go {
      q, inp:=max 0 (min ((x.length+1:Nat):Int) (shift s.inp dir))
      head:=fun i => shift (s.head i) (motion i)
      cells:=fun i j => if j=s.head i then v i else s.cells i j
      queryHead:=match port with | .queryCell _ d => (shift s.queryHead d).toNat | _ => s.queryHead
      queryBound:=match port with | .queryCell _ _ => max s.queryBound (s.queryHead+1) | _ => s.queryBound
      queryCells:=match port with | .queryCell cell _ => Function.update s.queryCells s.queryHead cell | _ => s.queryCells
      outRev:=match port with | .output b=>b::s.outRev | _=>s.outRev }
def chance (M : Machine) (x : Bits) (O : Bits → Option ℝ) (accept : Bool → Bits → Prop) : Nat → State M → ℝ
  | 0,_ => 0
  | t+1,s => match step M x O s with
    | .invalid => 0
    | .done b y => if accept b y then 1 else 0
    | .go z => chance M x O accept t z
    | .fork p a b => (1-p)*chance M x O accept t a + p*chance M x O accept t b
def safe (M : Machine) (x : Bits) (O : Bits → Option ℝ) (terminal : Bits → Prop) : Nat → State M → Prop
  | 0,_ => False
  | t+1,s => match step M x O s with
    | .invalid => False
    | .done _ y => terminal y
    | .go z => safe M x O terminal t z
    | .fork p a b => (p<1 → safe M x O terminal t a) ∧ (0<p → safe M x O terminal t b)
def liftOracle {n} (p : Cube n → ℝ) (z : Bits) : Option ℝ :=
  if h : z.length=n then some (p (fun i=> z[i.val]'(h.symm ▸ i.isLt))) else none
def deterministic {n} (f : Cube n → Bool) := liftOracle (fun x => if f x then 1 else 0)
def average {α : Type} [Fintype α] (g : α → ℝ) := (∑ x, g x)/(Fintype.card α:ℝ)
def unary (n : Nat) := List.replicate n true
def validOut (n : Nat) (y : Bits) := ∃ h, ordinary h n ∧ circuitCode h=y
def learn (F : Family) := ∀ θ : Params, θ.ok → ∃ (A : Machine) (c k : Nat),
  ∀ n q : Nat, 2≤n → 2≤q → let inp:=pair (unary n) (unary q); let t:=poly c k (n+q)
    (∀ f : Cube n → Bool, safe A inp (deterministic f) (fun _=>True) t (start A)) ∧
    ∀ f : Cube n → Bool, belongs F θ n f →
      chance A inp (deterministic f) (fun _ y => ∃ h, ordinary h n ∧ circuitCode h=y ∧
        average (fun x => if result h .dm x≠f x then 1 else 0)≤1/(q:ℝ)) t (start A) ≥ 2/3

def prf (F : Family) := ∃ (θ : Params) (r : Nat) (a : Nat → Nat) (len S : Bits → Bits)
    (H : (n : Nat) → Cube (a n) → Circuit),
  θ.ok ∧ FP len ∧ FP S ∧
  (∀ n ≥ 2, len (unary n)=bin (a n) ∧ a n≤n^r ∧ ∀ s : Cube (a n),
    let c:=H n s
    ordinary c n ∧ S (pair (unary n) (List.ofFn s))=circuitCode c ∧
    belongs F θ n (result c .dm)) ∧
  ∀ (D : Machine) (c k : Nat), (∀ n ≥ 2, ∀ f : Cube n → Bool,
    safe D (unary n) (deterministic f) (fun _=>True) (poly c k n) (start D)) →
    ∀ j ≥ 1, ∃ n₀ : Nat, ∀ n ≥ max n₀ 2,
      let observe := fun f : Cube n → Bool => chance D (unary n) (deterministic f) (fun b _ => b=true) (poly c k n) (start D)
      |average (fun s : Cube (a n) => observe (result (H n s) .dm)) - average observe| ≤ 1/(n:ℝ)^j
def tcs5793 := ∀ F : Family, legalFamily F → (¬ learn F) → prf F

def corr {n} (p : Cube n → ℝ) (f : Cube n → Bool) :=
  average fun x => (if f x then 1 else -1)*(2*p x-1)
def tcs5434 := ∀ d m k : Nat, 1≤d → 2≤m → 1≤k →
  ∃ (A : Machine) (n₀ : Nat) (σ : Nat → ℝ) (T : Nat → Nat),
    (∀ n ≥ 2, 0≤σ n) ∧ (∀ b : ℝ, 0<b → ∃ N : Nat, ∀ n ≥ max 2 N, b*Real.logb 2 n≤σ n) ∧
    ∀ n ≥ max 2 n₀, (T n:ℝ)≤(2:ℝ)^((n:ℝ)-σ n) ∧
      ∀ p : Cube n → ℝ, (∀ x, 0≤p x ∧ p x≤1) →
        let oracle:=liftOracle p; let input:=unary n
        safe A input oracle (validOut n) (T n) (start A) ∧
        chance A input oracle (fun _ y=>∃ h, ordinary h n ∧ circuitCode h=y ∧
          ∀ g : Circuit, g.valid n (.acc m) → g.outs.length=1 → g.cost true ≤n^k → g.depth (.acc m) n≤d →
            corr p (result g (.acc m)) - (2:ℝ)^(-((n:ℝ)^((99:ℝ)/100))) ≤ corr p (result h .dm)) (T n) (start A) ≥ 1/3
end
end TCS500.Full.B.CircuitLearning
