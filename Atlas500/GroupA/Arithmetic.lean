import GroupA.More
import GroupA.RAM

namespace AtlasA.Arith
inductive Instr where
  | icon (dst : Nat) (z : Int) | rcon (dst : Nat) (z : ℚ)
  | ibin (op : RAM.Bin) (dst a b : Nat) | rbin (op : Fin 4) (dst a b : Nat)
  | sqrt (dst a : Nat) | cast (dst a : Nat) | inputReal (dst addr : Nat)
  | icopy (dst a : Nat) | rcopy (dst a : Nat)
  | iload (dst addr : Nat) | rload (dst addr : Nat)
  | istore (addr src : Nat) | rstore (addr src : Nat)
  | rlt (target a b : Nat) | ilt (target a b : Nat) | jump (target : Nat)
  | coin (dst : Nat) | oracle (dst i j : Nat) | emitI (src : Nat) | emitR (src : Nat) | halt
abbrev Prog := List Instr
abbrev Val := Int ⊕ ℝ
structure State where
  pc : Nat
  ir : Nat → Int
  rr : Nat → ℝ
  im : Int → Int
  rm : Int → ℝ
  out : List Val
  stopped : Bool
  queries : Nat
  readOnly : Int → ℝ := fun _ => 0
def init (ids : List Int) (is : List Int) (rs : List ℝ) : State :=
  ⟨0,fun i => ids.getD i 0,fun _ => 0,fun i => if i<0 then 0 else is.getD i.toNat 0,
   fun i => if i<0 then 0 else rs.getD i.toNat 0,[],false,0,fun _=>0⟩
def narrow (width : Option Nat) (v : Int) : Int := width.elim v (fun w => v%((2:Int)^w))
def ialu (width : Option Nat) (op : RAM.Bin) (a b : Int) : Int :=
  match width with
  | some w => (op.eval (BitVec.ofInt w a) (BitVec.ofInt w b)).toNat
  | none => match op with | .add => a+b | .sub => a-b | .mul => a*b | .quot => a/b | .rem => a%b | _ => 0
noncomputable def step (P : Prog) (width : Option Nat) (d : Int → Int → ℝ) (coin : Bool) (s : State) : State := Id.run do
  if s.stopped then return s
  let u := {s with pc := s.pc+1}
  let ri := fun dst v => {u with ir := Function.update u.ir dst (narrow width v)}
  let rr := fun dst (v : ℝ) => {u with rr := Function.update u.rr dst v}
  match P[s.pc]? with
  | none => return s
  | some op => match op with
    | .halt => return {s with stopped := true}
    | .icon k z => return ri k z | .rcon k z => return rr k z
    | .icopy k a => return ri k (s.ir a) | .rcopy k a => return rr k (s.rr a)
    | .cast k a => return rr k (s.ir a)
    | .ibin op k a b => match op with
      | .quot | .rem => if s.ir b=0 then return s else return ri k (ialu width op (s.ir a) (s.ir b))
      | _ => return ri k (ialu width op (s.ir a) (s.ir b))
    | .rbin o k a b =>
      if o=3 ∧ s.rr b=0 then return s
      return rr k (match o.val with | 0 => s.rr a+s.rr b | 1 => s.rr a-s.rr b | 2 => s.rr a*s.rr b | _ => s.rr a/s.rr b)
    | .sqrt k a => if 0≤s.rr a then return rr k (Real.sqrt (s.rr a)) else return s
    | .inputReal k a => return rr k (s.readOnly (s.ir a))
    | .iload k a => return ri k (s.im (s.ir a)) | .rload k a => return rr k (s.rm (s.ir a))
    | .istore a k => return {u with im := Function.update s.im (s.ir a) (s.ir k)}
    | .rstore a k => return {u with rm := Function.update s.rm (s.ir a) (s.rr k)}
    | .ilt l a b => return {u with pc := if s.ir a<s.ir b then l else u.pc}
    | .rlt l a b => return {u with pc := if s.rr a<s.rr b then l else u.pc}
    | .jump l => return {u with pc := l}
    | .coin k => return ri k coin.toNat
    | .oracle k a b => return {(rr k (d (s.ir a) (s.ir b))) with queries := s.queries+1}
    | .emitI k => return {u with out := Sum.inl (s.ir k)::s.out}
    | .emitR k => return {u with out := Sum.inr (s.rr k)::s.out}
noncomputable def run (p : Prog) (w : Option Nat) (s : State) (d : Int → Int → ℝ) (coin : Nat → Bool) : Nat → State
  | 0 => s | t+1 => step p w d (coin t) (run p w s d coin t)
def allowed (realMul zeroOne cast root random query limitedIndex : Bool) (p : Prog) (readOnly := false) : Prop :=
  ∀ op ∈ p, match op with
  | .rbin b .. => b.val<2 ∨ realMul=true | .rcon _ z => zeroOne=false ∨ z=0 ∨ z=1
  | .inputReal .. => readOnly=true
  | .cast .. => cast=true | .sqrt .. => root=true | .coin .. => random=true | .oracle .. => query=true
  | .ibin op .. => limitedIndex=false ∨ (match op with | .add | .sub => True | _ => False)
  | _ => True
noncomputable def deterministic (p : Prog) (w : Option Nat) (s : State) (T : Nat) := run p w s (fun _ _ => 0) (fun _ => false) T
def TCS0388 := ∃ (p : Prog) (d C : Nat), 3≤d ∧ allowed true false true false false false false p ∧
  ∀ n ≥ 2, ∀ X Y : Fin n → ℝ, let s:=init [n] [] (List.ofFn X++List.ofFn Y)
    let r:=deterministic p (some (d*RAM.clog (n+2))) s (C*n^2)
    r.stopped=true ∧ ∃ pairs : List (Fin n × Fin n),
      pairs.Perm ((List.finRange n).flatMap fun i => (List.finRange n).map fun j => (i,j)) ∧
      r.out.reverse=pairs.flatMap (fun (i,j) => [Sum.inl ((i.val : Int)+1),Sum.inl ((j.val : Int)+1)]) ∧
      (pairs.map fun (i,j) => X i+Y j).Pairwise (·≤·)
def realWeight {n} (d : Fin n → Fin n → ℝ) (i : Fin n) (vs : List (Fin n)) := ((i::vs).zip vs).map (fun (u,v) => d u v) |>.sum
def TCS6510 := ∃ (p : Prog) (a C : Nat) (e : ℚ), 4≤a ∧ 0<e ∧ e≤1 ∧ allowed false true false false true false false p ∧
  ∀ n ≥ 2, ∀ (g : Graph n) (d : Fin n → Fin n → ℝ), (∀ i vs, walk g i i vs → 0≤realWeight d i vs) →
    let s:=init [n] ((matrix g).map fun b => (b.toNat:Int)) (List.ofFn fun i => List.ofFn fun j => if g i j then d i j else 0).flatten
    let w:=some (RAM.clog ((n+1)^a)); let budget:=⌈C*(n:ℝ)^(3-(e:ℝ))⌉₊
    let endState:=fun ω => run p w s (fun _ _ => 0) ω budget
    let good:=fun cs : Bits => let t:=endState (fun i => cs.getD i false)
      ∃ ans : Fin n → Fin n → Val, t.out.reverse=(List.ofFn fun i => List.ofFn (ans i)).flatten ∧
        ∀ i j, (ans i j=Sum.inl 0 ∧ ¬reachable g i j) ∨ ∃ vs, walk g i j vs ∧ ans i j=Sum.inr (realWeight d i vs) ∧
          ∀ us, walk g i j us → realWeight d i vs≤realWeight d i us
    (∀ ω, (endState ω).stopped=true) ∧ 3*Nat.card {v : Fin budget → Bool // good (List.ofFn v)} ≥ 2*2^budget

def numerical {n} (A : Fin n → ℝ) : List Val := (List.ofFn A).map Sum.inr
def TCS0984 := ∃ (p : Prog) (C B a k₀ : Nat), C≥1 ∧ B≥1 ∧ allowed true false false true false false false p true ∧
  (∀ op ∈ p, match op with
    | .ibin op .. => match op with | .add | .sub | .mul | .quot | .rem => True | _ => False
    | _ => True) ∧
  ∀ (n k : Nat), 1≤k → k≤n → ∃ (m : Nat) (A : Fin m → Fin n → ℝ) (advice : List ℝ),
    (m:ℝ)≤B*k*Real.logb 2 (Real.exp 1*n/k) ∧ m*n+advice.length≤(n+1)^k₀ ∧
    ∀ x : Fin n → ℝ, let y:=List.ofFn fun i => ∑ j, A i j*x j
      let data:=y++(List.ofFn fun i => List.ofFn (A i)).flatten++advice
      let s:={init [n,k,m] [] [] with readOnly:=fun i => if i<0 then 0 else data.getD i.toNat 0}
      let r:=deterministic p none s (B*n*logSize n^a)
      r.stopped=true ∧ ∃ z : Fin n → ℝ, r.out.reverse=numerical z ∧ ∀ v : Fin n → ℝ,
        (Finset.univ.filter (fun i => v i≠0)).card≤k →
        Real.sqrt (∑ i, (x i-z i)^2) ≤ (C:ℝ)/Real.sqrt k * ∑ i, |x i-v i|

def sizeQ (q : ℚ) := q.num.natAbs.log2 + q.den.log2 + 3
def smallState (s : State) (B : Nat) := (∀ i, (s.ir i).natAbs.log2+1≤B ∧ ∃ z : ℚ, z=s.rr i ∧ sizeQ z≤B) ∧
  (∀ i, (s.im i).natAbs.log2+1≤B ∧ ∃ z : ℚ, z=s.rm i ∧ sizeQ z≤B) ∧
  ∀ v ∈ s.out, match v with | .inl i => i.natAbs.log2+1≤B | .inr x => ∃ z : ℚ, z=x ∧ sizeQ z≤B
def TCS0008 := ∃ (p : Prog) (C d D e : Nat), allowed true false false false false false true p ∧
  ∀ (m n : Nat) (A : Fin m → Fin n → ℚ) (b : Fin m → ℚ) (c : Fin n → ℚ), 1≤m → 1≤n →
    let vals:=(List.ofFn fun i => List.ofFn (A i)).flatten++List.ofFn b++List.ofFn c
    let N:= (bin m).length+(bin n).length+(vals.map sizeQ).sum
    let s:=init [m,n] [] (vals.map fun z => (z : ℝ)); let T:=C*(m+n+1)^d
    let r:=deterministic p none s T
    let feasible:= fun x : Fin n → ℝ => (∀ j, 0≤x j) ∧ ∀ i, ∑ j, (A i j:ℝ)*x j=b i
    let cost:= fun x : Fin n → ℝ => ∑ j, (c j:ℝ)*x j
    r.stopped=true ∧ (∀ j≤T, smallState (deterministic p none s j) (D*(N+1)^e)) ∧
      ((r.out.reverse=[.inl 0] ∧ ¬∃ x, feasible x) ∨
       (r.out.reverse=[.inl 1] ∧ (∃ x, feasible x) ∧ ∀ M : ℝ, ∃ x, feasible x ∧ cost x<M) ∨
       ∃ x : Fin n → ℚ, r.out.reverse=Sum.inl 2 :: numerical (fun i => (x i:ℝ)) ∧
         feasible (fun i => x i) ∧ ∀ z, feasible z → cost (fun i => x i)≤cost z)
def metric {n} (d : Fin n → Fin n → ℝ) := (∀ i j, 0≤d i j ∧ (d i j=0 ↔ i=j) ∧ d i j=d j i) ∧
  ∀ i j k, d i k≤d i j+d j k
noncomputable def optTour {n} (hn : 0<n) (d : Fin n → Fin n → ℝ) := sInf {cost : ℝ | ∃ π : Equiv.Perm (Fin n),
  cost=∑ i, d (π i) (π ⟨(i.val+1)%n,Nat.mod_lt _ hn⟩)}
noncomputable def haltProb (p : Prog) (s : State) (oracle : Int → Int → ℝ) (ok : State → Prop) : ℝ :=
  sSup (Set.range fun t : Nat => (Nat.card {v : Fin t → Bool //
    let endState:=run p none s oracle (fun i => if h:i<t then v ⟨_,h⟩ else false) t
    endState.stopped=true ∧ ok endState} : ℝ)/2^t)
def TCS0954 := ∃ (p : Prog) (q : Nat → Nat) (e : ℝ), 0<e ∧ e<1 ∧ allowed true false false false true true true p ∧
  (∀ δ : ℝ, 0<δ → ∃ N : Nat, ∀ n ≥ N, (q n:ℝ)≤δ*n^2) ∧
  ∀ (n : Nat) (hn : 0<n) (d : Fin n → Fin n → ℝ), 3≤n → metric d →
    let oracle:=fun i j : Int => if h : 0 ≤ i ∧ i.toNat<n ∧ 0≤j ∧ j.toNat<n then d ⟨_,h.2.1⟩ ⟨_,h.2.2.2⟩ else 0
    let s:=init [n] [] []
    haltProb p s oracle (fun r => r.queries≤q n)=1 ∧
    haltProb p s oracle (fun r => ∃ z : ℝ, r.out.reverse=[.inr z] ∧ optTour hn d≤z ∧ z≤(2-e)*optTour hn d)≥2/3
def undirected {n} (g : Graph n) := fun i j => g i j || g j i
def rotationOK {n} (g : Graph n) (ports : Fin n → List (Fin n)) := ∀ i,
  (ports i).Nodup ∧ ∀ j, j ∈ ports i ↔ undirected g i j=true
def faceNext {n} (ports : Fin n → List (Fin n)) (d : Fin n × Fin n) :=
  let order := ports d.2
  (d.2,order.getD ((order.idxOf d.1+1)%order.length) d.1)
noncomputable def spherical {n} (g : Graph n) (ports : Fin n → List (Fin n)) : Prop := by
  classical
  let h := undirected g
  let darts := arcList h
  let faces := darts.countP fun d => decide (∀ e ∈ darts, (e.1.val*n+e.2.val)<(d.1.val*n+d.2.val) →
    ¬∃ k : Nat, (faceNext ports)^[k] d=e)
  let components := (List.finRange n).countP fun v => decide (∀ u, u<v → ¬reachable h u v)
  let isolated := (List.finRange n).countP fun i => (ports i).isEmpty
  exact rotationOK g ports ∧ n+faces+isolated=edges h+2*components
def TCS0809 := ∃ (p : Prog) (T : Nat → Nat) (B e : Nat), allowed true false false false false false true p ∧
  (∀ δ : ℝ, 0<δ → ∃ N : Nat, ∀ n ≥ N, (T n:ℝ)≤δ*n^2*Real.log (n+2)) ∧
  ∀ (n : Nat) (g : Graph n) (es : List (Fin n × Fin n)) (ports : Fin n → List (Fin n))
    (cap cost : Fin n → Fin n → ℚ) (b : Fin n → ℚ), (∀ i, g i i=false) → es.Perm (arcList g) → spherical g ports →
    (∀ e ∈ es, 0≤cap e.1 e.2) → (∑ i,b i)=0 →
    let ints := [n,es.length] ++ es.flatMap (fun (i,j) => [i.val+1,j.val+1]) ++
      (List.ofFn fun i => (ports i).length::(ports i).map fun j => j.val+1).flatten
    let vals := es.flatMap (fun (i,j) => [cap i j,cost i j]) ++ List.ofFn b
    let N := (ints.map (fun x => (bin x).length+1)).sum + (vals.map sizeQ).sum
    let s := init [] (ints.map Int.ofNat) (vals.map Rat.cast)
    let r := deterministic p none s (T n)
    let feasible := fun (f : Fin n → Fin n → ℚ) =>
      (∀ i j, (g i j=false → f i j=0) ∧ (g i j=true → 0≤f i j ∧ f i j≤cap i j)) ∧
        ∀ i, (∑ j, f i j) - (∑ j, f j i)=b i
    let obj := fun (f : Fin n → Fin n → ℚ) => (es.map fun (i,j) => cost i j*f i j).sum
    r.stopped=true ∧ (∀ t≤T n, smallState (deterministic p none s t) (B*(N+1)^e)) ∧
    ((r.out.reverse=[.inl 0] ∧ ¬ ∃ f, feasible f) ∨ ∃ f, feasible f ∧
      (∀ h, feasible h → obj f≤obj h) ∧ r.out.reverse=Sum.inl 1 :: es.map (fun (i,j) => Sum.inr ((f i j):ℝ)))
end AtlasA.Arith
