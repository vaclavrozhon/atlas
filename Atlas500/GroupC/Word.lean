import GroupC.Algorithms

/-! Finite instruction and state semantics adapted from the TCS-0557 pilot in ThreeSum/Card.lean.
This version accepts arbitrary finite word arrays and charges one step per emitted word. -/
namespace Atlas500.GroupC
namespace WordRAM
inductive Bin where
  | add | sub | mul | quot | rem | band | bor | bxor | shl | shr

def Bin.eval {w : Nat} (op : Bin) (a b : BitVec w) : BitVec w :=
  match op with
  | .add => a + b
  | .sub => a - b
  | .mul => a * b
  | .quot => if b = 0 then 0 else a.udiv b
  | .rem => if b = 0 then 0 else a.umod b
  | .band => a &&& b
  | .bor => a ||| b
  | .bxor => a ^^^ b
  | .shl => if b.toNat ≥ w then 0 else a.shiftLeft b.toNat
  | .shr => if b.toNat ≥ w then 0 else a.ushiftRight b.toNat

/-- Register and instruction numbers are fixed literals in a finite program.
Only words held in registers can address the input or working memory. -/
inductive Instr where
  | lit (dst value : Nat)
  | copy (dst src : Nat)
  | invert (dst src : Nat)
  | binary (op : Bin) (dst lhs rhs : Nat)
  | load (dst addr : Nat)
  | store (addr src : Nat)
  | jump (label : Nat)
  | ifEq (lhs rhs label : Nat)
  | ifLt (lhs rhs label : Nat)
  | readInput (dst addr : Nat)
  | wordWidth (dst : Nat)
  | random (dst : Nat)
  | emit (src : Nat)
  | halt (verdict : Bool)

abbrev Program := List Instr

/-- Local instruction policies are fixed by each card, independent of the input. -/
structure Policy where
  forbidZeroDiv : Bool := false
  shortShiftOnly : Bool := false
  hasRemainder : Bool := true
  bitCoins : Bool := false
  separateInput : Bool := false
  hasWidth : Bool := false

def integerPolicy : Policy := { forbidZeroDiv := true }
def matchingPolicy : Policy := { integerPolicy with separateInput := true, hasWidth := true }
def restrictedShift : Policy := { integerPolicy with shortShiftOnly := true }

structure State (w : Nat) where
  pc : Nat
  outRev : List (BitVec w)
  reg : Nat → BitVec w
  mem : BitVec w → BitVec w
  input : BitVec w → BitVec w := fun _ => 0
  policy : Policy := {}

inductive Action (w : Nat) where
  | halt (verdict : Bool)
  | go (next : State w)
  | draw (next : BitVec w → State w)

def step {w : Nat} (P : Program) (s : State w) : Action w :=
  let writeReg (i : Nat) (v : BitVec w) : State w :=
    { s with pc := s.pc + 1, reg := fun j => if j = i then v else s.reg j }
  let branch (condition : Bool) (label : Nat) : Action w :=
    .go { s with pc := if condition then label else s.pc + 1 }
  match P[s.pc]? with
  | none => .go s
  | some (.halt b) => .halt b
  | some (.emit j) => .go {s with pc := s.pc + 1, outRev := s.reg j :: s.outRev}
  | some (.lit d v) => .go (writeReg d (BitVec.ofNat w v))
  | some (.copy d i) => .go (writeReg d (s.reg i))
  | some (.invert d i) => .go (writeReg d (~~~(s.reg i)))
  | some (.binary op d i j) =>
      let illegal := match op with
        | .quot => s.policy.forbidZeroDiv && s.reg j == 0
        | .rem => !s.policy.hasRemainder || (s.policy.forbidZeroDiv && s.reg j == 0)
        | .shl | .shr => s.policy.shortShiftOnly && decide (w ≤ (s.reg j).toNat)
        | _ => false
      if illegal then .go s else .go (writeReg d (op.eval (s.reg i) (s.reg j)))
  | some (.readInput d i) =>
      if s.policy.separateInput then .go (writeReg d (s.input (s.reg i))) else .go s
  | some (.wordWidth d) =>
      if s.policy.hasWidth then .go (writeReg d (BitVec.ofNat w w)) else .go s
  | some (.load d i) => .go (writeReg d (s.mem (s.reg i)))
  | some (.store i j) =>
      .go { s with pc := s.pc + 1, mem := fun a => if a = s.reg i then s.reg j else s.mem a }
  | some (.jump l) => branch true l
  | some (.ifEq i j l) => branch (s.reg i == s.reg j) l
  | some (.ifLt i j l) => branch ((s.reg i).ult (s.reg j)) l
  | some (.random d) => .draw (fun u =>
      writeReg d (if s.policy.bitCoins then BitVec.ofNat w (u.toNat % 2) else u))

noncomputable section
def start (w : ℕ) (xs : List ℤ) : State w :=
  { pc := 0, outRev := [], reg := fun _ => 0, mem := fun i => BitVec.ofInt w (xs.getD i.toNat 0) }
def startWith (policy : Policy) (w : ℕ) (xs : List ℤ) : State w :=
  let initial := start w xs
  if policy.separateInput then { initial with mem := fun _ => 0, input := initial.mem, policy }
  else { initial with policy }
def funds (n : ℕ) (r : ℝ) := ⌈(n:ℝ)^r⌉₊
def width4 (n : ℕ) := ⌈4*log₂ (n+2)⌉₊
def clog (n : ℕ) := (n-1).log2+1

def run {w} (p : Program) : (t : ℕ) → (Fin t → Fin (2^w)) → State w → Option (Bool × List (BitVec w))
  | 0,_,_ => none
  | t+1,r,s => match step p s with
    | .halt b => some (b,s.outRev.reverse)
    | .go u => run p t (fun i => r i.succ) u
    | .draw f => run p t (fun i => r i.succ) (f (BitVec.ofNat w (r 0).val))
def runsWith (policy : Policy) (p : Program) (w t : ℕ) (x : List ℤ) (ok : Bool → List (BitVec w) → Prop) : Prop := by
  classical
  let good (r : Fin t → Fin (2^w)) := ∃ b y, run p t r (startWith policy w x) = some (b,y) ∧ ok b y
  exact (∀ r, (run p t r (startWith policy w x)).isSome) ∧
    2 * Fintype.card (Fin t → Fin (2^w)) ≤ 3 * (Finset.univ.filter good).card
def runs := runsWith {}
/-- A constant times a real-valued positive time bound permits exactly its integer floor. -/
def clock (C : ℕ) (base : ℕ) (exponent : ℝ) := ⌊(C:ℝ)*(base:ℝ)^exponent⌋₊
def yes (P : Prop) {w} (b : Bool) (_ : List (BitVec w)) := (b = true ↔ P)
def deterministic (p : Program) := ∀ i, Instr.random i ∉ p
def words {d} (w : ℕ) (x : Cube d) : List ℤ :=
  (List.range ((d+w-1)/w)).map fun j =>
    ((Finset.univ.filter (fun i : Fin d => i.val/w=j ∧ x i = true)).sum fun i => (2:ℤ)^(i.val%w))
def lists {n d} (w : ℕ) (A B : Fin n → Cube d) : List ℤ :=
  ([n,d] : List ℤ) ++ (List.ofFn fun i => words w (A i)).flatten ++ (List.ofFn fun i => words w (B i)).flatten

def TCS6596 : Prop := ∀ ε : ℝ, 0 < ε → ε < 1 → ∃ c : ℕ, 1 ≤ c ∧
  ¬ ∃ (p : Program) (scale C : ℕ), 2 ≤ scale ∧ ∀ n : ℕ, 2 ≤ n →
    let d := ⌈c*log₂ n⌉₊; let w := scale*clog (n+d+2)
    ∀ A B : Fin n → Cube d, runs p w ((C+1)*funds n (2-ε)) (lists w A B)
      (yes (∃ i j, ∀ z, A i z = false ∨ B j z = false))

def TCS6599 : Prop := ∀ ε : ℝ, 0 < ε → ε < 1 → ∃ c : ℕ, 1 ≤ c ∧
  ¬ ∃ (p : Program) (C : ℕ), ∀ n : ℕ, 2 ≤ n →
    let d := ⌈c*log₂ n⌉₊; let w := max (width4 n) (clog (2*n*d+n+d+8))
    ∀ A B : Fin n → Cube d, runs p w ((C+1)*funds n (2-ε)) (lists w A B)
      (yes (∃ i, ∀ j, ∃ z, A i z = true ∧ B j z = true))

def edit : List Bool → List Bool → Prop
  | x,y => ∃ a b : List Bool, ∃ v : Bool,
    (x = a++b ∧ y = a++v::b) ∨ (x = a++v::b ∧ y = a++b) ∨ (x = a++v::b ∧ y = a++(!v)::b)
def edits (x : List Bool) : ℕ → List Bool → Prop
  | 0,y => x=y
  | i+1,y => ∃ z, edits x i z ∧ edit z y
def TCS7179 : Prop := ∃ (ε : ℝ) (C : ℕ) (p : Program), 0 < ε ∧ ε ≤ 1 ∧ deterministic p ∧
  ∀ n, 1 ≤ n → ∀ x y : Cube n, let a := List.ofFn x; let b := List.ofFn y
  runsWith { restrictedShift with hasRemainder := false } p (width4 n) (clock (C+1) (n+1) (2-ε)) ((n:ℤ)::(a++b).map (fun v => (v.toNat:ℤ)))
    (fun _ z => z.map BitVec.toNat = [sInf {j | edits a j b}])

def TCS6598 : Prop := ∃ ε : ℝ, 0 < ε ∧ ε < 1 ∧ ∀ a : ℕ, 1 ≤ a →
  ∃ (p : Program) (b C : ℕ), 1 ≤ b ∧
  (∀ n ≥ 2, let w := b*clog (n+2); 2*n^a < 2^(w-1) ∧ 2*n+1 ≤ 2^w) ∧
  ∀ n : ℕ, 2 ≤ n → ∀ A B : Fin n → ℤ,
    (∀ i, (A i).natAbs ≤ n^a ∧ (B i).natAbs ≤ n^a) →
    let w := b*clog (n+2)
    runsWith integerPolicy p w (clock (C+1) n (2-ε)) ((n:ℤ)::List.ofFn A ++ List.ofFn B)
      (fun _ z => z.map BitVec.toInt = List.ofFn (fun k : Fin (2*n-1) =>
        sInf {v : ℤ | ∃ i j : Fin n, i.val+j.val = k.val ∧ v = A i + B j}))

def TCS6594 : Prop := ∀ ε : ℝ, 0 < ε → ε < 1 → ∃ d : ℕ, 1 ≤ d ∧
  ¬ ∃ (p : Program) (C r N₀ : ℕ), ∀ n : ℕ, 1 ≤ n → ∀ (F : List (Subsets n)) (k : ℕ),
    F.Nodup → (∀ S ∈ F, S.card ≤ d) → k ≤ n →
    let x : List ℤ := ([n,F.length,k] : List ℤ) ++ F.flatMap (fun S => (S.card:ℤ)::(S.sort (· ≤ ·)).map (fun i => ((i.val:ℤ)+1)))
    ∃ t : ℕ, (N₀ ≤ n → t ≤ ⌊(C+1:ℝ)*(2-ε)^n*(n+1)^r⌋₊) ∧
    runs p ⌈4*(n + log₂ (F.length+2)+1)⌉₊ t x
      (yes (∃ H : Finset (Subsets n), (∀ S ∈ H, S ∈ F) ∧ H.card ≤ k ∧ ∀ i : Fin n, ∃ S ∈ H, i ∈ S))

def csr {n} (rows : Fin n → List (Fin n)) (m : ℕ) : List ℤ :=
  let lens := List.ofFn fun i => (rows i).length
  ([n,m] : List ℤ) ++ (lens.scanl (·+·) 0).map Int.ofNat ++
    (List.ofFn fun i => (rows i).map (fun j => ((j.val:ℤ)+1))).flatten
def TCS6539 : Prop := ∃ p : Program, ∀ ε : ℝ, 0 < ε → ∃ S₀ : ℕ, ∀ n (G : Graph n),
  ∀ rows : Fin n → List (Fin n), (∀ i, (rows i).Nodup ∧ ∀ j, j ∈ rows i ↔ G.Adj i j) →
  let m := (List.ofFn fun i => (rows i).length).sum/2
  let S := n+m+2
  ∃ t : ℕ, (S₀ ≤ S → t ≤ clock 1 S (1+ε)) ∧
    runsWith integerPolicy p (width4 n) t (csr rows m) (yes (cyclic G.Adj 3))

end
end WordRAM
end Atlas500.GroupC
