import GroupB.Numerical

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

/-- The controller returns a tagged command. For roots it explicitly emits every
coefficient and receives a framed list of all distinct ordered real roots. -/
def rootRun (P : List ROp) (w : List ℝ) (T : ℕ) (random : Fin T → ℝ) :
    ℕ → ℕ → List ℝ → Option (List ℝ)
 | 0, _, _ => none
 | fuel+1, i, h => match realDet P ([(w.length:ℝ)]++w++h) T with
   | some (tag::args) =>
     if tag=0 then some args else if tag=1 ∧ args.length≤T ∧ (∃ a∈args, a≠0) then
       let v := rootList args
       rootRun P w T random fuel (i+1) (h++[(v.length:ℝ)]++v)
     else if tag=2 ∧ args=[] then
       if hi : i<T then rootRun P w T random fuel (i+1) (h++[1,random ⟨i,hi⟩]) else none
     else none
   | _ => none

def kruskalTensor : Prop := ∃ (P : List ROp) (B d : ℕ), noSqrt P ∧
  (∀ i x, ROp.literal i x∈P → x=0 ∨ x=1) ∧ ∀ a b c : ℕ, 1≤a → 1≤b → 1≤c →
  ∀ T : Tensor a b c, ∀ r≥2, (∃ (A : Fin r → Vec a) (F : Fin r → Vec b) (G : Fin r → Vec c) (i j k : ℕ),
    expands T A F G ∧ kr A i ∧ kr F j ∧ kr G k ∧ 2*r+2 ≤ i+j+k) →
  let t := polyBound B d (a*b*c)
  let w := [(a:ℝ),b,c]++(List.ofFn (fun i => rlist (T i))).flatten
  let run := fun z => rootRun P w t z t 0 []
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
