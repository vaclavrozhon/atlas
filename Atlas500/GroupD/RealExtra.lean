import GroupB.Numerical
import GroupD.BitMachine

namespace TCS500.Full.D.RealExtra
open Atlas500.B MeasureTheory
open scoped BigOperators
noncomputable section
open Classical
abbrev Tensor (a b c : ℕ) := Fin a → Fin b → Fin c → ℝ
def expands {a b c r} (T : Tensor a b c) (A : Fin r → Vec a) (B : Fin r → Vec b) (C : Fin r → Vec c) :=
  ∀ i j k, T i j k=∑ s, A s i*B s j*C s k
def kr {r n} (A : Fin r → Vec n) (k : ℕ) := k≤r ∧ ∀ I : Finset (Fin r), I.card=k →
  ∀ u : Vec r, (∀ s, s∉I → u s=0) → (∀ i, (∑ s, u s*A s i)=0) → u=0
def polyVal (c : List ℝ) (x : ℝ) := c.foldr (fun a t => a+x*t) 0
def rootList (c : List ℝ) : List ℝ := Classical.epsilon (fun roots : List ℝ =>
  roots.Pairwise (· < ·) ∧ ∀ x, x∈roots ↔ polyVal c x=0)

/-- Exact algebraic operations, binary control, uniform draws and sorted real roots. -/
inductive RootInstruction where
  | stop | jump (pc : Nat)
  | literal (dst : Nat) (v : Bool) | copy (dst src : Nat)
  | arithmetic (dst a b : Nat) (op : Arith) | compare (a b yes no : Nat)
  | intLit (dst value : Nat) | intAdd (dst a b : Nat) | intSub (dst a b : Nat)
  | intMul (dst a b : Nat) | intDiv (dst a b : Nat) | intRem (dst a b : Nat)
  | intCompare (a b yes no : Nat)
  | input (dst address : Nat) | load (dst address : Nat) | store (address src : Nat)
  | realOfNat (dst src : Nat) | emit (src : Nat) | sample (dst : Nat)
  /-- At inputBase read count coefficients; at outputBase write all roots, saving their count. -/
  | roots (inputBase count outputBase resultCount : Nat)

structure RootState where
  pc : Nat := 0
  index : Nat → Nat := fun _ => 0
  real : Nat → ℝ := fun _ => 0
  mem : Nat → ℝ := fun _ => 0
  out : List ℝ := []
  draws : Nat := 0
  busy : Nat := 0

/-- Every extra bit/word operation is paid with fuel. The bound for binary
multiplication and division is the elementary quadratic schoolbook bound.
Replacing one polynomial bit cost by another preserves polynomial time. -/
def rootRun (P : List RootInstruction) (input : List ℝ) (random : Nat → ℝ) :
    Nat → RootState → Option (List ℝ)
  | 0, _ => none
  | t+1, s => do
    let go := rootRun P input random t
    if s.busy>0 then return ←go {s with busy:=s.busy-1}
    let next := {s with pc:=s.pc+1}
    let real := fun i x => go {next with real:=Function.update s.real i x}
    let integer := fun i x effort => go {next with index:=Function.update s.index i x, busy:=effort}
    let bitLength := fun i => (s.index i).log2+1
    let bitCost := fun a b => bitLength a + bitLength b
    match ←P[s.pc]? with
    | .stop => return s.out.reverse
    | .jump pc => go {s with pc}
    | .literal d v => real d (if v then 1 else 0)
    | .copy d a => real d (s.real a)
    | .arithmetic d a b op => match op with
      | .plus => real d (s.real a+s.real b) | .minus => real d (s.real a-s.real b)
      | .times => real d (s.real a*s.real b)
      | .divide => if s.real b=0 then none else real d (s.real a/s.real b)
    | .compare a b yes no => go {s with pc:=if s.real a < s.real b then yes else no}
    | .intLit d v => integer d v (v.log2+1)
    | .intAdd d a b => integer d (s.index a+s.index b) (bitCost a b)
    | .intSub d a b => integer d (s.index a-s.index b) (bitCost a b)
    | .intMul d a b => integer d (s.index a*s.index b) ((bitCost a b)^2)
    | .intDiv d a b => if s.index b=0 then none else integer d (s.index a/s.index b) ((bitCost a b)^2)
    | .intRem d a b => if s.index b=0 then none else integer d (s.index a%s.index b) ((bitCost a b)^2)
    | .intCompare a b yes no => go {s with pc:=if s.index a<s.index b then yes else no, busy:=bitCost a b}
    | .input d a => real d (input[s.index a]?.getD 0)
    | .load d a => real d (s.mem (s.index a))
    | .store a d => go {next with mem:=Function.update s.mem (s.index a) (s.real d)}
    | .realOfNat d a => go {next with real:=Function.update s.real d (s.index a : ℝ),busy:=bitLength a}
    | .emit a => go {next with out:=s.real a::s.out}
    | .sample d => go {next with real:=Function.update s.real d (random s.draws),draws:=s.draws+1}
    | .roots base count dst size =>
      let n := s.index count
      guard (n ≤ t)
      let coeff := (List.range n).map (fun i => s.mem (s.index base+i))
      guard (∃ z ∈ coeff, z≠0)
      let roots := rootList coeff
      let address := s.index dst
      go {next with
        index:=Function.update s.index size roots.length
        mem:=fun i => if address ≤ i then roots[i-address]?.getD (s.mem i) else s.mem i
        busy:=n+roots.length}

def kruskalTensor : Prop := ∃ (P : List RootInstruction) (B d : ℕ),
  ∀ a b c : ℕ, 1≤a → 1≤b → 1≤c →
  ∀ T : Tensor a b c, ∀ r≥2, (∃ (A : Fin r → Vec a) (F : Fin r → Vec b) (G : Fin r → Vec c) (i j k : ℕ),
    expands T A F G ∧ kr A i ∧ kr F j ∧ kr G k ∧ 2*r+2 ≤ i+j+k) →
  let t := polyBound B d (a*b*c)
  let w := ((code a ++ code b ++ code c).map (fun b => (b.toNat : ℝ))) ++
    (List.ofFn (fun i => rlist (T i))).flatten
  let run := fun (z : Fin t → ℝ) => rootRun P w (fun j => if h : j<t then z ⟨j,h⟩ else 0) t {}
  let unit := {z : Fin t → ℝ | ∀ i, 0≤z i ∧ z i≤1}
  (∀ z∈unit, (run z).isSome) ∧
  (leb (Fin t) {z ∈ unit | ∃ (A : Fin r → Vec a) (F : Fin r → Vec b) (G : Fin r → Vec c),
    expands T A F G ∧ run z=some ([(r:ℝ)]++rlist A++rlist F++rlist G)}).toReal ≥ 2/3

def valuation (μ : Measure ℝ) := μ (Set.Icc 0 1)=1 ∧ μ (Set.Icc 0 1)ᶜ=0 ∧ ∀ x : ℝ, μ {x}=0
def interval (μ : Measure ℝ) (x y : ℝ) := (μ (Set.Icc x y)).toReal
def divideOK {n} (μ : Fin n → Measure ℝ) (marks : Finset ℝ) (out : List ℝ) :=
  ∃ k : ℕ, ∃ (v : Fin (k+1) → ℝ) (owner : Fin k → Fin n), v 0=0 ∧ v (Fin.last k)=1 ∧ StrictMono v ∧
  (∀ j, v j∈marks) ∧ out=List.ofFn v++List.ofFn (fun j => ((owner j).val:ℝ)) ∧ ∀ i j : Fin n,
  (∑ h, if owner h=j then interval (μ i) (v h.castSucc) (v h.succ) else 0) ≤
  (∑ h, if owner h=i then interval (μ i) (v h.castSucc) (v h.succ) else 0)

/-- Legal moves must terminate after finite ordinary arithmetic work, including
at histories where the oracle adversarially chose a cut on a zero-value plateau. -/
inductive RW {n : ℕ} (μ : Fin n → Measure ℝ) (P : List ROp) : ℕ → List ℝ → Finset ℝ → Prop where
 | done {t hist marks} (out : List ℝ) (s : ℕ)
    (hstep : realDet P ((n:ℝ)::hist) s=some (0::out)) (ok : divideOK μ marks out) : RW μ P t hist marks
 | eval {t hist marks} (i : Fin n) (x y : ℝ) (s : ℕ) (hx : x∈marks) (hy : y∈marks) (hxy : x≤y)
    (hstep : realDet P ((n:ℝ)::hist) s=some [1,(i.val:ℝ),x,y])
    (next : RW μ P t (hist++[interval (μ i) x y]) marks) : RW μ P (t+1) hist marks
 | cut {t hist marks} (i : Fin n) (x α : ℝ) (s : ℕ) (hx : x∈marks) (hα : 0≤α ∧ α ≤ interval (μ i) x 1)
    (hstep : realDet P ((n:ℝ)::hist) s=some [2,(i.val:ℝ),x,α])
    (next : ∀ y, x≤y → y≤1 → interval (μ i) x y=α → RW μ P t (hist++[y]) (insert y marks)) :
    RW μ P (t+1) hist marks

def robertsonWebb : Prop := ∃ (P : List ROp) (C d : ℕ), C≥1 ∧ d≥1 ∧ ratProg P ∧ noSqrt P ∧
  ∀ n≥1, ∀ μ : Fin n → Measure ℝ, (∀ i, valuation (μ i)) → RW μ P (C*n^d) [] {0,1}

inductive Cell | nil | num (v : ℝ) | ptr (address : ℕ) | index (v : ℕ)
  deriving DecidableEq
inductive PointerOp where
  | halt
  | literal (dst : ℕ) (q : ℚ)
  | readArg (dst i : ℕ)
  | copy (dst src : ℕ)
  | alloc (dst : ℕ)
  | free (p : ℕ)
  | indexLiteral (dst value : ℕ)
  | indexAdd (dst a b : ℕ) | indexSub (dst a b : ℕ) | indexMul (dst a b : ℕ)
  | indexQuot (dst a b : ℕ) | indexRem (dst a b : ℕ)
  | addressOf (dst ptr : ℕ) | pointerAt (dst index : ℕ)
  | reserveAt (dst index : ℕ)
  | load (dst p : ℕ)
  | store (p src : ℕ)
  | linkLoad (dst p : ℕ)
  | linkStore (p src : ℕ)
  | plus (dst a b : ℕ) | minus (dst a b : ℕ) | times (dst a b : ℕ) | divide (dst a b : ℕ)
  | lt (a b left right : ℕ)
  | eq (a b left right : ℕ)
  | emit (reg : ℕ)
  | jump (pc : ℕ)
structure Storage where
  regs : ℕ → Cell := fun _ => .nil
  heap : ℕ → Option (Cell × Cell) := fun _ => none
def slots (S : Storage) (m : ℕ) :=
  ∃ live regs : Finset ℕ, 2*live.card+regs.card≤m ∧
    (∀ i, i∈live ↔ (S.heap i).isSome) ∧ ∀ i, i∈regs ↔ S.regs i≠.nil
def cellBin (v w : Cell) (f : ℝ → ℝ → Option ℝ) : Option Cell := do
  let .num a := v | none
  let .num b := w | none
  return .num (←f a b)
/-- Indexed addressing and opaque stable handles share the allocated record array.
Ordinary offsets have logarithmic width in the current memory capacity, with a
fixed coefficient. No instruction converts a real coordinate into an index. -/
def pointerRun (P : List PointerOp) (args : List Cell) (limit indexExponent : ℕ) :
  ℕ → ℕ → Storage → List Cell → Option (Storage × List Cell)
 | 0, _, _, _ => none
 | t+1, pc, S, out => do
   guard (slots S limit)
   let go := pointerRun P args limit indexExponent t
   let next := fun S' => go (pc+1) S' out
   let reg := fun dst value => next {S with regs:=Function.update S.regs dst value}
   let bin := fun dst a b f => do reg dst (←cellBin (S.regs a) (S.regs b) f)
   let asIndex := fun r => match S.regs r with | .index k => some k | _ => none
   let small := fun dst x => if x < (limit+2)^indexExponent then reg dst (.index x) else none
   let idxBin := fun d a b (f : ℕ → ℕ → Option ℕ) => do small d (← f (← asIndex a) (← asIndex b))
   let follow := fun p => match S.regs p with | .ptr i => (S.heap i).map (fun v => (i,v)) | _ => none
   match ←P[pc]? with
   | .halt => some (S,out.reverse)
   | .readArg d i => reg d (←args[i]?)
   | .copy d s => reg d (S.regs s)
   | .literal d q => reg d (.num q)
   | .indexLiteral d k => small d k
   | .indexAdd d a b => idxBin d a b (fun x y=>some (x+y))
   | .indexSub d a b => idxBin d a b (fun x y=>if x<y then none else some (x-y))
   | .indexMul d a b => idxBin d a b (fun x y=>some (x*y))
   | .indexQuot d a b => idxBin d a b (fun x y=>if y=0 then none else some (x/y))
   | .indexRem d a b => idxBin d a b (fun x y=>if y=0 then none else some (x%y))
   | .addressOf d r => let (i,_) ← follow r; small d i
   | .pointerAt d r => let i ← asIndex r; guard ((S.heap i).isSome); reg d (.ptr i)
   | .reserveAt d r =>
     let i ← asIndex r
     guard ((S.heap i).isNone)
     next {regs:=Function.update S.regs d (.ptr i),heap:=Function.update S.heap i (some (.nil,.nil))}
   | .alloc d =>
     let i := sInf {j : ℕ | S.heap j=none}
     next {regs:=Function.update S.regs d (.ptr i),heap:=Function.update S.heap i (some (.nil,.nil))}
   | .free p => let (i,_) ← follow p; next {S with heap:=Function.update S.heap i none}
   | .load d p => let (_,v) ← follow p; reg d v.1
   | .linkLoad d p => let (_,v) ← follow p; reg d v.2
   | .store p s => let (i,v) ← follow p; next {S with heap:=Function.update S.heap i (some (S.regs s,v.2))}
   | .linkStore p s => let (i,v) ← follow p; next {S with heap:=Function.update S.heap i (some (v.1,S.regs s))}
   | .plus d a b => bin d a b (fun x y => some (x+y))
   | .minus d a b => bin d a b (fun x y => some (x-y))
   | .times d a b => bin d a b (fun x y => some (x*y))
   | .divide d a b => bin d a b (fun x y => if y=0 then none else some (x/y))
   | .eq a b left right => go (if S.regs a=S.regs b then left else right) S out
   | .lt a b left right => match S.regs a,S.regs b with
     | .num x,.num y => go (if x<y then left else right) S out
     | .index x,.index y => go (if x<y then left else right) S out
     | _,_ => none
   | .emit d => go (pc+1) S (S.regs d::out)
   | .jump j => go j S out

abbrev Handles := Finset (ℕ × Vec 2)
def pointCells (x : Vec 2) := [Cell.num (x 0),.num (x 1)]
def dynamicHull : Prop := ∃ (P : List PointerOp) (K : ℕ) (inv : Handles → Storage → Prop), 1≤K ∧
  (∃ S, pointerRun P [.num 0] K K K 0 {} []=some (S,[]) ∧ inv ∅ S) ∧
  ∀ (H : Handles) S, inv H S → slots S (K*(1+H.card)) ∧ (∀ e ∈ H, (S.heap e.1).isSome) ∧
  let run := fun (n : ℕ) (args : List Cell) => pointerRun P args (K*(1+n)) K ⌊K*logtwo (n+2)⌋₊ 0 S []
  (∀ x : Vec 2, (∀ e∈H, e.2≠x) → ∃ h S', (∀ e∈H, e.1≠h) ∧
    run (H.card+1) (.num 1::pointCells x)=some (S',[.ptr h]) ∧ inv (insert (h,x) H) S') ∧
  (∀ e∈H, ∃ S', run H.card [.num 2,.ptr e.1]=some (S',[]) ∧ inv (H.erase e) S') ∧
  ∀ u : Vec 2, u≠0 → ∃ S', inv H S' ∧
    if H=∅ then run H.card (.num 3::pointCells u)=some (S',[]) else
    ∃ e∈H, run H.card (.num 3::pointCells u)=some (S',pointCells e.2) ∧ ∀ v∈H, dot u v.2 ≤ dot u e.2
end
end TCS500.Full.D.RealExtra
