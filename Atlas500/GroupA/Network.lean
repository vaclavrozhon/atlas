import GroupA.Uniform

/-! A local transition may take arbitrarily many Turing steps, but always terminates.
Port positions determine which neighbor receives each message. Each invocation consumes
an independent tape of private fair bits. No input to the local program contains a global
topology. All previously received messages and all saved information travel in the state. -/
namespace AtlasA
attribute [local instance] Classical.propDecidable
structure NodeReply where
  state : Bits
  send : List Bits
  answer : Option Bits
def NodeReply.code (r : NodeReply) := pair r.state (pair (tuple r.send)
  (match r.answer with | none => [] | some b => true::b))
structure LocalProc where
  machine : TM
  act : Bits → List Bits → (Nat → Bool) → NodeReply
  computes : ∀ state incoming coins, ∃ t r, machine.exec (pair state (tuple incoming)) coins t (initial machine)=some r ∧
    r.output=(act state incoming coins).code
structure Net (n : Nat) where
  g : Graph n
  ports : Fin n → List (Fin n)
  valid : ∀ i, (ports i).Nodup ∧ ∀ j, j ∈ ports i ↔ g i j=true
abbrev Coins (n : Nat) := Nat → Fin n → Nat → Bool
def capMessage (width : Option Nat) (w : Bits) := match width with | none => w | some b => w.take b
def localAt {n} (A : LocalProc) (N : Net n) (init : Fin n → Bits) (w : Option Nat) (coins : Coins n) :
    Nat → Fin n → NodeReply
  | 0, i => A.act (init i) [] (coins 0 i)
  | t+1,i =>
    let last := localAt A N init w coins t
    match (last i).answer with
    | some y => ⟨[],[],some y⟩
    | none =>
      let inbox := (N.ports i).map fun j => capMessage w ((last j).send.getD ((N.ports j).idxOf i) [])
      A.act (last i).state inbox (coins (t+1) i)
def byRound {n} (A : LocalProc) (N : Net n) (init : Fin n → Bits) (w : Option Nat) (T : Nat)
    (ok : (Fin n → Bits) → Prop) (coins : Coins n) :=
  ∃ y, (∀ i, (localAt A N init w coins T i).answer=some (y i)) ∧ ok y
def probable {n} (T : Nat) (event : Coins n → Prop) (p : ℚ) := by
  classical
  exact ∃ q : Nat, let ext := fun (b : Fin (T+1) → Fin n → Fin q → Bool) =>
      fun (t : Nat) (i : Fin n) (j : Nat) => if h : t<T+1 ∧ j<q then b ⟨t,h.1⟩ i ⟨j,h.2⟩ else false
    (∀ (coins : Coins n), event coins ↔ event (ext (fun t i j => coins t.val i j.val))) ∧
    (Nat.card {b : Fin (T+1) → Fin n → Fin q → Bool // event (ext b)} : ℚ) ≥
      p * Nat.card (Fin (T+1) → Fin n → Fin q → Bool)
def protocol {n} (A : LocalProc) (N : Net n) (init : Fin n → Bits) (w : Option Nat) (T : Nat)
    (p : ℚ) (ok : (Fin n → Bits) → Prop) :=
  (∀ coins, byRound A N init w T (fun _ => True) coins) ∧ probable T (byRound A N init w T ok) p
def maxDeg {n} (N : Net n) := (List.ofFn fun i => (N.ports i).length).foldl max 0
def idOK {n} (id : Fin n → Nat) := Function.Injective id ∧ ∀ i, 1 ≤ id i ∧ id i ≤ n^2
def localInput {n} (N : Net n) (id : Fin n → Nat) (params : List Nat) (neighborIds : Bool) (i : Fin n) :=
  natListCode ([n,id i,(N.ports i).length]++params++(if neighborIds then (N.ports i).map id else []))
def independentMIS {n} (g : Graph n) (v : Fin n → Bits) :=
  (∀ i, v i=[true] ∨ v i=[false]) ∧ (∀ i j, g i j=true → ¬(v i=[true] ∧ v j=[true])) ∧
    ∀ i, v i=[false] → ∃ j, g i j=true ∧ v j=[true]
def TCS6506 := ∃ (A : LocalProc) (C : Nat), Deterministic A.machine ∧
  ∀ (n : Nat) (N : Net n) (id : Fin n → Nat), n≥1 → simple N.g → idOK id →
    byRound A N (localInput N id [maxDeg N] true) none (C*logSize n) (independentMIS N.g) (fun _ _ _ => false)
def littleLog (T : Nat → Nat) := ∀ e : ℝ, 0<e → ∃ n₀ : Nat, ∀ n ≥ n₀, (T n : ℝ) ≤ e*Real.logb 2 n
def TCS6499 := ∃ (A : LocalProc) (T : Nat → Nat → Nat), ∀ h ≥ 1, littleLog (T h) ∧
  ∀ (n : Nat) (N : Net n) (id : Fin n → Nat), n≥2 → simple N.g → idOK id →
    protocol A N (localInput N id [maxDeg N,h] true) none (T h n) (1-1/(n:ℚ)^h) (independentMIS N.g)
def logStarFuel : Nat → Nat → Nat
  | 0,_ => 0
  | f+1,n => if n≤1 then 0 else 1+logStarFuel f (n-1).log2.succ
def logStar (n : Nat) := logStarFuel n n
def TCS0524 := ∃ (A : LocalProc) (C : Nat) (e : ℝ), Deterministic A.machine ∧ 0<e ∧ e<1/2 ∧
  ∀ (n Δ : Nat) (N : Net n) (id : Fin n → Nat), n≥1 → 2≤Δ → maxDeg N≤Δ → simple N.g → idOK id →
    byRound A N (localInput N id [Δ] false) none ⌈C*((Δ:ℝ)^(1/2-e)+logStar n)⌉₊
      (fun y => ∃ color : Fin n → Fin (Δ+1), (∀ i, y i=bin ((color i).val+1)) ∧
        ∀ i j, N.g i j=true → color i≠color j) (fun _ _ _ => false)

noncomputable def diameter {n} (g : Graph n) := sSup {k : Nat | ∃ i j, k=distance g i j}
noncomputable def weightedDist {n} (g : Graph n) (w : Fin n → Fin n → Nat) (i j : Fin n) :=
  sInf {k : Nat | ∃ v, walk g i j v ∧ k=(((i::v).zip v).map fun (a,b) => w a b).sum}
def weightedInput {n} (N : Net n) (id : Fin n → Nat) (w : Fin n → Fin n → Nat) (params : List Nat) (i : Fin n) :=
  natListCode ([n,id i]++params++[(N.ports i).length]++(N.ports i).flatMap fun j => [id j,w i j])
def weightsOK {n} (b : Nat) (g : Graph n) (w : Fin n → Fin n → Nat) := ∀ i j, g i j=true → w i j=w j i ∧ w i j≤n^b
def TCS6555 := ∀ b ≥ 1, ∃ (A : LocalProc) (B K c : Nat), ∀ (n : Nat) (N : Net n) (id : Fin n → Nat)
    (w : Fin n → Fin n → Nat) (s : Fin n), 2≤n → simple N.g → connected N.g → idOK id → weightsOK b N.g w →
  protocol A N (weightedInput N id w [b,id s]) (some (B*logSize n)) (K*(Nat.sqrt n+diameter N.g)*logSize n^c)
    (1-1/(n:ℚ)^3) (fun y => ∀ i, y i=bin (weightedDist N.g w s i))
def TCS6080 := ∀ b ≥ 1, ∃ (A : LocalProc) (B K : Nat), ∀ (n : Nat) (N : Net n)
    (id : Equiv.Perm (Fin n)) (w : Fin n → Fin n → Nat), 2≤n → simple N.g → connected N.g → weightsOK b N.g w →
  protocol A N (weightedInput N (fun i => (id i).val+1) w [b]) (some (B*logSize n)) (K*n) (2/3)
    (fun y => ∀ i, y i=natListCode (List.ofFn fun j => weightedDist N.g w i (id.symm j)))

def cliqueNet (n : Nat) : Net n where
  g i j := decide (i≠j)
  ports i := (List.finRange n).filter (fun j => i≠j)
  valid i := by exact ⟨(List.nodup_finRange n).filter _, by simp⟩
def cliqueInit {n} (g : Graph n) (i : Fin n) := codeNat n ++ codeNat (i.val+1) ++ List.ofFn (g i)
def cliqueAnswer {n} (A : LocalProc) (g : Graph n) (i : Fin n) (t : Nat) :=
  (localAt A (cliqueNet n) (cliqueInit g) (some ((n-1).log2+1)) (fun _ _ _ => false) t i).answer
def TCS6557 := ∃ L, P L ∧ ∀ A : LocalProc, Deterministic A.machine →
  (∀ (n : Nat) (h : 2≤n) (g : Graph n), simple g → ∃ t, cliqueAnswer A g ⟨0,by omega⟩ t=some [decide (L (matrix g))]) →
  ∀ B ≥ 1, ∃ N : Nat, ∀ (n : Nat) (hn : max 2 N≤n), ∃ g : Graph n, simple g ∧ cliqueAnswer A g ⟨0,by have := Nat.le_max_left 2 N; omega⟩ B=none
end AtlasA
