import GroupA.Uniform

/-! The finite word instruction interpreter extends the TCS-0557 pilot with a separate read-only input, a sequential word output, a high product word, and selectable randomness. -/
namespace AtlasA.RAM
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
  | random (dst : Nat)
  | loadWide (dst : Nat) (addr : List Nat)
  | storeWide (addr : List Nat) (src : Nat)
  | mulHigh (dst lhs rhs : Nat)
  | bit (dst : Nat)
  | input (dst addr : Nat)
  | emit (src : Nat)
  | halt (verdict : Bool)

abbrev Program := List Instr

structure State (w : Nat) where
  pc : Nat
  outRev : List (BitVec w)
  reg : Nat → BitVec w
  input : BitVec w → BitVec w
  limit : Nat
  mem : Nat → BitVec w

inductive Action (w : Nat) where
  | halt (verdict : Bool)
  | go (next : State w)
  | draw (next : BitVec w → State w)

def step {w : Nat} (P : Program) (s : State w) : Action w :=
  let writeReg (i : Nat) (v : BitVec w) : State w :=
    { s with pc := s.pc + 1, reg := fun j => if j = i then v else s.reg j }
  let branch (condition : Bool) (label : Nat) : Action w :=
    .go { s with pc := if condition then label else s.pc + 1 }
  let address (rs : List Nat) := rs.foldl (fun a i => a*2^w+(s.reg i).toNat) 0
  match P[s.pc]? with
  | none => .go s
  | some (.halt b) => .halt b
  | some (.emit j) => .go {s with pc := s.pc + 1, outRev := s.reg j :: s.outRev}
  | some (.lit d v) => .go (writeReg d (BitVec.ofNat w v))
  | some (.copy d i) => .go (writeReg d (s.reg i))
  | some (.invert d i) => .go (writeReg d (~~~(s.reg i)))
  | some (.binary op d i j) =>
    match op with
    | .quot | .rem => if s.reg j=0 then .go s else .go (writeReg d (op.eval (s.reg i) (s.reg j)))
    | _ => .go (writeReg d (op.eval (s.reg i) (s.reg j)))
  | some (.load d i) => if s.limit≠0 ∧ s.limit≤(s.reg i).toNat then .go s else .go (writeReg d (s.mem (s.reg i).toNat))
  | some (.store i j) => if s.limit≠0 ∧ s.limit≤(s.reg i).toNat then .go s else
      .go { s with pc := s.pc + 1, mem := fun a => if a = (s.reg i).toNat then s.reg j else s.mem a }
  | some (.jump l) => branch true l
  | some (.ifEq i j l) => branch (s.reg i == s.reg j) l
  | some (.ifLt i j l) => branch ((s.reg i).ult (s.reg j)) l
  | some (.loadWide d rs) => if address rs<s.limit then .go (writeReg d (s.mem (address rs))) else .go s
  | some (.storeWide rs j) => if address rs<s.limit then
      .go {s with pc := s.pc+1, mem := Function.update s.mem (address rs) (s.reg j)}
    else .go s
  | some (.input d i) => .go (writeReg d (s.input (s.reg i)))
  | some (.mulHigh d i j) => .go (writeReg d (BitVec.ofNat w (((s.reg i).toNat*(s.reg j).toNat)/2^w)))
  | some (.bit d) => .draw (fun v => writeReg d (BitVec.ofNat w (v.toNat%2)))
  | some (.random d) => .draw (writeReg d)

def init (w : Nat) (xs initRegs : List Nat) : State w :=
  ⟨0,[],fun i => BitVec.ofNat w (initRegs.getD i 0), fun i => BitVec.ofNat w (xs.getD i.toNat 0), 0, fun _ => 0⟩
def run {w} (p : Program) : (t : Nat) → (Fin t → BitVec w) → State w → Option (Bool × List Nat)
  | 0,_,_ => none
  | t+1,r,s => match step p s with
    | .halt b => some (b,s.outRev.reverse.map BitVec.toNat)
    | .go u => run p t (fun i => r i.succ) u
    | .draw f => run p t (fun i => r i.succ) (f (r 0))
noncomputable def tested {w} (p : Program) (t : Nat) (s : State w) (ok : Bool → List Nat → Prop) : Prop := by
  classical
  let good (r : Fin t → Fin (2^w)) := ∃ b y, run p t (fun i => BitVec.ofNat w (r i).val) s=some (b,y) ∧ ok b y
  exact (∀ r, (run p t r s).isSome) ∧ 2*Fintype.card (Fin t → Fin (2^w)) ≤ 3*(Finset.univ.filter good).card
/-- A bit-randomized RAM receives one independent fair bit at a draw.
Using bits at instruction times is equivalent to skipping unused fresh bits. -/
noncomputable def testedBits {w} (p : Program) (t : Nat) (s : State w)
    (ok : Bool → List Nat → Prop) : Prop := by
  classical
  let execute := fun (r : Fin t → Bool) => run p t (fun i => BitVec.ofNat w (r i).toNat) s
  let good := fun r => ∃ b y, execute r=some (b,y) ∧ ok b y
  exact (∀ r, (execute r).isSome) ∧
    2*Fintype.card (Fin t → Bool) ≤ 3*(Finset.univ.filter good).card
def restricted (allowWide allowWord allowBit allowDiv allowMul : Bool) (p : Program) :=
  ∀ i ∈ p, match i with
    | .mulHigh .. | .loadWide .. | .storeWide .. => allowWide=true | .random .. => allowWord=true | .bit .. => allowBit=true
    | .binary .quot .. | .binary .rem .. => allowDiv=true | .binary .mul .. => allowMul=true | _ => True
def clog (n : Nat) := if n≤1 then 0 else (n-1).log2+1
def packed (w : Nat) (xs : Bits) := (List.range ((xs.length+w-1)/w)).map fun j =>
  unsigned ((List.range w).map fun k => xs.getD (j*w+k) false)
def capped {w} (p : Program) : Nat → State w → Rat
  | 0,_ => 0
  | f+1,s => match step p s with
    | .halt _ => 1 | .go u => 1+capped p f u
    | .draw b => 1 + ((List.range (2^w)).map fun k => capped p f (b (BitVec.ofNat w k))).sum/(2^w : Nat)

def detOut {w} (p : Program) (t : Nat) (s : State w) (ok : List Nat → Prop) :=
  ∃ b y, run p t (fun _ => 0) s=some (b,y) ∧ ok y
def inv {n} (π : Equiv.Perm (Fin n)) :=
  (Finset.univ.filter (fun (e : Fin n × Fin n) => e.1<e.2 ∧ π e.2<π e.1)).card
def TCS7351 := ∃ (p : Program) (C d : Nat), d≥3 ∧ restricted false false false true true p ∧
  ∀ n ≥ 2, ∀ π : Equiv.Perm (Fin n), detOut p (C*n)
    (init (d*clog (n+2)) (n::List.ofFn fun i => (π i).val+1) []) (fun y => y=[inv π])
def dfaWords {a n} (D : DFA a n) := [n,D.initial.val] ++
  (List.ofFn fun i => List.ofFn fun j => (D.step i j).val).flatten ++ (List.ofFn fun i => (D.final i).toNat)
def TCS7261 := ∀ a ≥ 2, ∃ (p : Program) (C N : Nat), N≥a ∧ restricted false false false false true p ∧
  ∀ n ≥ N, ∀ D : DFA a n, detOut p (C*n) (init (clog ((n+2)^2)) (dfaWords D) []) fun y =>
    ∃ (m : Nat) (B : DFA a m), y=dfaWords B ∧ (∀ w, B.accepts w ↔ D.accepts w) ∧
      ∀ (l : Nat) (E : DFA a l), (∀ w, E.accepts w ↔ D.accepts w) → m≤l

def attainable (xs : List Nat) (t : Nat) := Finset.univ.filter (fun s : Fin (t+1) =>
  ∃ I : Finset (Fin xs.length), (∑ j ∈ I, xs[j])=s.val)
def TCS7350 := ∃ (p : Program) (d C k : Nat), 1≤d ∧ restricted false true false true true p ∧
  ∀ (xs : List Nat) (t : Nat), xs.length≥1 → 1≤t → (∀ v ∈ xs, 1≤v ∧ v≤t) →
    let w := d*clog (xs.length+t+2)
    let S := attainable xs t
    tested p (C*(xs.length+S.card)*clog (xs.length+t+2)^k) (init w ([xs.length,t]++xs) [w]) fun _ y =>
      y.Nodup ∧ ∀ j, j ∈ y ↔ ∃ z ∈ S, j=z.val
def TCS4790 := ∃ (p : Program) (d C k : Nat) (e : ℝ), 0<d ∧ 0<C ∧ 1≤k ∧ 0<e ∧ e<1/2 ∧ restricted false true false true true p ∧
  ∀ (xs : List Nat) (t : Nat), xs.length≥1 → (∀ v ∈ xs, 0<v) →
    let b := [xs.length,t].flatMap codeNat ++ xs.flatMap codeNat
    let w := d*(xs.length+clog (b.length+2))
    tested p ⌊C*(2:ℝ)^((1/2-e)*xs.length)*b.length^k⌋₊ (init w (b.map Bool.toNat) [b.length]) fun verdict _ =>
      (verdict=true ↔ ∃ I : Finset (Fin xs.length), ∑ i ∈ I, xs[i]=t)
def tour {n} (w : Fin n → Fin n → Nat) (π : Equiv.Perm (Fin n)) (hn : 0<n) :=
  ∑ i, w (π i) (π ⟨(i.val+1)%n,Nat.mod_lt _ hn⟩)
def TCS7233 := ∃ (p : Program) (B K k : Nat) (e : ℝ), B≥2 ∧ 0<K ∧ 1≤k ∧ 0<e ∧ e<1 ∧ restricted false false true true true p ∧
  ∀ (n : Nat) (hn : 0<n) (a : Fin n → Fin n → Nat), 3≤n → (∀ i j, a i j=a j i) →
    let b := codeNat n ++ ((List.finRange n).flatMap fun i => ((List.finRange n).filter (i<·)).flatMap fun j => codeNat (a i j))
    let w := B*(n+clog (b.length+2))
    testedBits p ⌊K*(2-e)^n*(n+b.length)^k⌋₊ (init w (packed w b) [b.length]) fun _ y =>
      ∃ π : Equiv.Perm (Fin n), y=packed w ((List.ofFn fun i => fixed n.log2.succ ((π i).val+1)).flatten) ∧
        ∀ σ, tour a π hn≤tour a σ hn

inductive BF | var (i : Nat) | const (b : Bool) | neg (p : BF) | both (p q : BF) | either (p q : BF)
def BF.enc : BF → Bits
  | .var i => codeNat 0 ++ codeNat i | .const b => codeNat 1 ++ [b]
  | .neg p => codeNat 2 ++ p.enc | .both p q => codeNat 3 ++ p.enc ++ q.enc | .either p q => codeNat 4 ++ p.enc ++ q.enc
def BF.vars : BF → List Nat
  | .var i => [i] | .const _ => [] | .neg p => p.vars | .both p q | .either p q => p.vars++q.vars
def BF.val (v : Nat → Bool) : BF → Bool
  | .var i => v i | .const b => b | .neg p => !(p.val v) | .both p q => p.val v && q.val v | .either p q => p.val v || q.val v
def TCS6977 := ¬ ∃ (p : Program) (B C k : Nat), B≥1 ∧ restricted false false false false false p ∧
  ∀ b : Bits, let w := B*clog (b.length+2)
    ∃ y out, run p (C*(b.length+1)*clog (b.length+2)^k) (fun _ => 0) (init w (packed w b) [b.length])=some (y,out) ∧
      (y=true ↔ ∃ f : BF, f.enc=b ∧ (∀ v ∈ f.vars, 1≤v ∧ v≤b.length) ∧ ∃ v, f.val v=true)
def TCS6537 := ∃ (p : Program) (C a : Nat), restricted true true false true true p ∧ ∀ n ≥ 2,
  ∀ w ≥ clog (n+1), ∀ xs : List Nat, xs.length=n → (∀ x ∈ xs, x<2^w) →
    let s := { init w xs [n,w] with limit := (n+1)^(a+1) }
    (∀ T coins b y, run p T coins s=some (b,y) → y.Perm xs ∧ y.Pairwise (·≤·)) ∧
      ∀ T, capped p T s≤(C*n : Nat)

def boundedRat (b : Nat) (r : RawQ) := 0<r.2 ∧ r.1.natAbs.log2+1≤b ∧ r.2.log2+1≤b
noncomputable def sqnorm {n} (x : Fin n → ℝ) := ∑ i, x i^2
abbrev Entry (n : Nat) := Fin n × Fin n × RawQ
noncomputable def sparseMat {n} (es : List (Entry n)) (i j : Fin n) :=
  (es.map fun e => if e.1=i ∧ e.2.1=j then rawQVal e.2.2 else 0).sum
noncomputable def product {n} (A : Fin n → Fin n → ℝ) (x : Fin n → ℝ) (i : Fin n) := ∑ j, A i j*x j
def TCS6585 := ∀ c ≥ 1, ∃ (alg : Program) (C K d : Nat), 0<C ∧ 0<K ∧ restricted false true false true true alg ∧
  ∀ (n p : Nat) (es : List (Entry n)) (b : Fin n → RawQ), 2≤n → 1≤p → p≤c*clog n →
  (es.map fun e => (e.1,e.2.1)).Nodup → (∀ e ∈ es, boundedRat (c*clog n) e.2.2 ∧ e.2.2.1≠0) →
  (∀ i, boundedRat (c*clog n) (b i)) → (∃ i, (b i).1≠0) →
  let A := sparseMat es
  (∃ l : ℝ, 0<l ∧ ∀ x : Fin n → ℝ, l^2*sqnorm x ≤ sqnorm (product A x) ∧
    sqnorm (product A x) ≤ ((n:ℝ)^c*l)^2*sqnorm x) →
  let input := [n,es.length,p].flatMap codeNat ++ (es.flatMap fun e => codeNat (e.1.val+1) ++ codeNat (e.2.1.val+1) ++ rawQCode e.2.2) ++
      (List.ofFn fun i => rawQCode (b i)).flatten
  let w := K*clog (n+2)
  tested alg (C*es.length*clog (n+2)^d) (init w (packed w input) [input.length]) fun _ y =>
    ∃ x : Fin n → RawQ, (∀ i, 0<(x i).2) ∧ y=packed w (codeNat n ++ (List.ofFn fun i => rawQCode (x i)).flatten) ∧
      4^p * sqnorm (fun i => product A (fun j => rawQVal (x j)) i - rawQVal (b i)) ≤ sqnorm (fun i => rawQVal (b i))
end AtlasA.RAM
