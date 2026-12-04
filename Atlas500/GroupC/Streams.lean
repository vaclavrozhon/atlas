import GroupC.Games
import GroupC.ProofSystems
namespace Atlas500.GroupC
open AtlasA
noncomputable section
/-! Machine with register-indirect addressing and unbounded natural registers.
The finite execution trace records both bit-cost clocks and all emitted bits. -/
inductive RegOp where
  | set (i a : ℕ) | load (i ptr : ℕ) | store (ptr j : ℕ)
  | add (i j k : ℕ) | sub (i j k : ℕ) | mul (i j k : ℕ)
  | branch (j k dst : ℕ) | jump (dst : ℕ) | emit (j : ℕ) | halt
structure RegState where
  pc : ℕ
  r : ℕ → ℕ
  used : Finset ℕ
  clock : ℕ
  out : Bits
  stopped : Bool
def rbits (a : ℕ) := a.log2+1
def RegState.space (s : RegState) := ∑ i ∈ s.used, (rbits i+rbits (s.r i))
def regStart (x : Bits) : RegState :=
  ⟨0,fun i => if i=0 then x.length else (x[i-1]?.getD false).toNat, Finset.range (x.length+1),0,[],false⟩
def regStep (P : List RegOp) (unitIndex : Bool) (s : RegState) : RegState := Id.run do
  if s.stopped then return s
  let next := {s with pc:=s.pc+1,clock:=s.clock+1}
  let write (i v cost : ℕ) := {next with r:=Function.update s.r i v, used:=(if v=0 then s.used.erase i else insert i s.used), clock:=next.clock+cost}
  let addr (i : ℕ) := if unitIndex then 0 else rbits i + rbits (s.r i)
  match P[s.pc]? with
  | none => return next
  | some .halt => return {next with stopped:=true}
  | some (.jump q) => return {next with pc:=q}
  | some (.branch j k q) => return {next with pc:=(if s.r j ≤ s.r k then q else next.pc), clock:=next.clock+rbits (s.r j)+rbits (s.r k)}
  | some (.emit j) => return {next with out:=s.out++[decide (s.r j ≠ 0)]}
  | some (.set i v) => return write i v (rbits v)
  | some (.load i j) => return write i (s.r (s.r j)) (addr (s.r j))
  | some (.store j k) => return write (s.r j) (s.r k) (addr (s.r j))
  | some (.add i j k) => return write i (s.r j+s.r k) (rbits (s.r j)+rbits (s.r k))
  | some (.sub i j k) => return write i (s.r j-s.r k) (rbits (s.r j)+rbits (s.r k))
  | some (.mul i j k) => return write i (s.r j*s.r k) (if unitIndex then rbits (s.r j)+rbits (s.r k) else rbits (s.r j)*rbits (s.r k))
def regRun (P : List RegOp) (unitIndex : Bool) (x : Bits) (t : ℕ) := (regStep P unitIndex)^[t] (regStart x)
/-! Bit-cost RAM. A local instruction's arithmetic or string operation is an
actual finite deterministic multitape program on explicitly framed operands.
Its transition count, input reads, and produced bits are charged. Random-access
instructions charge the pointer and the datum that crosses the memory interface.
No fixed schoolbook implementation is imposed on multiplication or division. -/
inductive BitInstr where
  | lit (dst : ℕ) (value : Bits)
  | localOp (dst : ℕ) (src : List ℕ) (algorithm : TM)
  | load (dst ptr : ℕ) | store (ptr src : ℕ)
  | branch (src ifEmpty ifNonempty : ℕ)
  | output (src : ℕ) | halt
structure BitState where
  pc : ℕ
  regs : ℕ → Bits
  mem : ℕ → Bits
  printed : Bits
  time : ℕ

def address (x : Bits) := x.foldl (fun a b => 2*a+b.toNat) 0
def bitStart (x : Bits) : BitState := ⟨0,fun i => if i=0 then x else [],fun _ => [],[],0⟩
def bitStep (P : List BitInstr) (s z : BitState) : Prop :=
  let next (cost : ℕ) := {s with pc:=s.pc+1,time:=s.time+1+cost}
  let written (i : ℕ) (w : Bits) (cost : ℕ) :=
    {(next (cost+w.length)) with regs:=Function.update s.regs i w}
  match P[s.pc]? with
  | none | some .halt => False
  | some (.lit i w) => z=written i w 0
  | some (.localOp i js M) =>
    let x := tuple (js.map s.regs)
    ∃ fuel r, Deterministic M ∧ execD M x fuel=some r ∧ z=written i r.output (x.length+fuel)
  | some (.load i j) =>
    let a := s.regs j; let w := s.mem (address a)
    z=written i w (a.length+w.length)
  | some (.store j k) =>
    let a := s.regs j; let w := s.regs k
    z={(next (a.length+2*w.length)) with mem:=Function.update s.mem (address a) w}
  | some (.branch j l r) => z={(next (s.regs j).length) with pc:=if (s.regs j).isEmpty then l else r}
  | some (.output j) => z={(next (2*(s.regs j).length)) with printed:=s.printed++s.regs j}

def TCS0805 : Prop := by
  classical exact ∃ (P : List BitInstr) (K c : ℝ) (N : ℕ), 0 < K ∧ 1 < c ∧ c < 2 ∧
    ∀ n (R : Fin n → Fin n → Bool), (∀ i, R i i=true) → (∀ i j, R i j=true → R j i=true → i=j) →
    (∀ i j k, R i j=true → R j k=true → R i k=true) →
    let x := codeNat n++table (fun b => [b]) R
    let count := (Finset.univ.filter (fun p : Equiv.Perm (Fin n) => ∀ i j, R i j=true → p i ≤ p j)).card
    ∃ s, Relation.ReflTransGen (bitStep P) (bitStart x) s ∧ P[s.pc]?=some .halt ∧
         s.printed=bin count ∧ (N ≤ n → ((s.time+1:ℕ):ℝ) ≤ K*c^n)

def TCS7086 : Prop := ∃ (P : List RegOp) (C a b d : ℕ), ∀ n m (M : Fin n → Fin m → Bool),
  let zeroSum (S : Subsets m) := S.Nonempty ∧ ∀ i, (S.filter (fun j => M i j)).card % 2 = 0
  let x := unary n++unary m++table (fun b => [b]) M
  ∃ (L : List (Subsets m)) (t : ℕ), enumeration (minimal zeroSum) L ∧
  (∀ j ≤ t, (regRun P true x j).space ≤ (C+1)*(x.length+1)^d) ∧
  (let s := regRun P true x t; s.stopped=true ∧ s.out=L.flatMap setBits ∧
     s.clock ≤ (C+1)*(x.length+1)^b*(L.length+1)^a) ∧
  ∀ j, j ≤ L.length → ∃ u ≤ t, let s := regRun P true x u
    ((L.take j).flatMap setBits).IsPrefix s.out ∧ s.clock ≤ (C+1)*(x.length+1)^b*(j+1)^a

structure DigitMachine (b : ℕ) where
  q : ℕ
  alphabet : ℕ
  tapes : ℕ
  step : Fin (q+1) → (Fin tapes → Fin (alphabet+1)) →
    Fin (q+1) × (Fin tapes → Fin (alphabet+1)) × (Fin tapes → Motion) × Option (Fin b)
structure DState {b} (M : DigitMachine b) where
  q : Fin (M.q+1)
  h : Fin M.tapes → ℤ
  mem : Fin M.tapes → ℤ → Fin (M.alphabet+1)
  out : List (Fin b)
def dStep {b} (M : DigitMachine b) (s : DState M) : DState M :=
  let a := M.step s.q (fun i => s.mem i (s.h i))
  ⟨a.1,fun i => shift (s.h i) (a.2.2.1 i),fun i => Function.update (s.mem i) (s.h i) (a.2.1 i),
    s.out ++ a.2.2.2.toList⟩
def TCS7159 : Prop := ∀ b : ℕ, 2 ≤ b → ∀ (x : ℝ) (dig : ℕ → Fin b), 0 ≤ x → x < 1 →
  x = ∑' i : ℕ, (dig i).val / (b:ℝ)^(i+1) → (∀ N, ∃ i ≥ N, (dig i).val+1 < b) →
  (∃ (M : DigitMachine b) (C : ℕ) (t : ℕ → ℕ), t 0=0 ∧ ∀ i,
    t i < t (i+1) ∧ t (i+1) ≤ t i+C ∧
    (((dStep M)^[t (i+1)]) ⟨0,fun _ => 0,fun _ _ => 0,[]⟩).out = List.ofFn (fun j : Fin (i+1) => dig j.val)) →
  (∃ q : ℚ, (q:ℝ)=x) ∨ ¬∃ a : List ℤ, (∃ c ∈ a, c≠0) ∧
    (∑ i : Fin a.length, (a[i.val]:ℝ)*x^i.val)=0
end
end Atlas500.GroupC
