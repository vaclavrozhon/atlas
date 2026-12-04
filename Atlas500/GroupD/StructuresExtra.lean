import GroupA.RAM

namespace TCS500.Full.D.Extra
open AtlasA
inductive HTree (K : Type) where | node (key : K) (id : Nat) (kids : List (HTree K))
def HTree.id {K} : HTree K → Nat | .node _ i _ => i
def link {K} [LinearOrder K] : HTree K → HTree K → HTree K
  | a@(.node ka i xs),b@(.node kb j ys) =>
    if ka<kb ∨ ka=kb ∧ i≤j then .node ka i (b::xs) else .node kb j (a::ys)
def meld {K} [LinearOrder K] : Option (HTree K) → Option (HTree K) → Option (HTree K)
  | none,b => b | a,none => a | some a,some b => some (link a b)
def pairPass {K} [LinearOrder K] : List (HTree K) → List (HTree K)
  | a::b::xs => link a b :: pairPass xs | xs => xs
def twoPass {K} [LinearOrder K] (xs : List (HTree K)) := (pairPass xs).foldr (fun a b => meld (some a) b) none
inductive Cut {K : Type} : HTree K → HTree K → HTree K → Prop where
  | direct (key i pre t post) : Cut (.node key i (pre++t::post)) (.node key i (pre++post)) t
  | deeper (key i pre post) {v v' t} : Cut v v' t →
    Cut (.node key i (pre++v::post)) (.node key i (pre++v'::post)) t
structure Heaps (K : Type) where
  get : Nat → Option (Option (HTree K))
  used : Finset Nat
  live : Nat
def setHeap {K} (s : Heaps K) (h : Nat) (v : Option (HTree K)) := {s with get:=Function.update s.get h (some v)}
inductive HeapStep {K : Type} [LinearOrder K] : Heaps K → Heaps K → Nat → Nat → Nat → Nat → Prop where
  | make (s h) : s.get h=none → HeapStep s (setHeap s h none) 1 0 0 0
  | find (s h v) : s.get h=some v → HeapStep s s 1 0 0 0
  | insert (s h root k i) : s.get h=some root → i ∉ s.used →
    HeapStep s {(setHeap s h (meld root (some (.node k i [])))) with used:=insert i s.used,live:=s.live+1} 1 0 0 (if root.isSome then 1 else 0)
  | merge (s a b h u v) : a≠b → s.get a=some u → s.get b=some v → s.get h=none →
    HeapStep s {(setHeap s h (meld u v)) with get:=Function.update (Function.update (setHeap s h (meld u v)).get a none) b none} 1 0 0
      (if u.isSome && v.isSome then 1 else 0)
  | decreaseRoot (s h old i kids k) : s.get h=some (some (.node old i kids)) → k≤old →
    HeapStep s (setHeap s h (some (.node k i kids))) 0 0 1 0
  | decrease (s h tree rest old i kids k) : s.get h=some (some tree) → Cut tree rest (.node old i kids) → k≤old →
    HeapStep s (setHeap s h (some (link rest (.node k i kids)))) 0 0 1 2
  | deleteMin (s h k i kids) : s.get h=some (some (.node k i kids)) →
    HeapStep s {(setHeap s h (twoPass kids)) with live:=s.live-1} 0 1 0 (kids.length+(kids.length-1))
inductive HeapRun {K : Type} [LinearOrder K] (N : Nat) : Heaps K → Nat → Nat → Nat → Nat → Prop where
  | start (H : Finset Nat) : HeapRun N ⟨fun h => if h ∈ H then some none else none,∅,0⟩ 0 0 0 0
  | step {s t a b c w da db dc dw} : HeapRun N s a b c w → HeapStep s t da db dc dw → t.live≤N →
    HeapRun N t (a+da) (b+db) (c+dc) (w+dw)
def pairingHeap := ∃ C : ℝ, 0<C ∧ ∀ (K : Type) [LinearOrder K] (N : Nat) (s : Heaps K) (a b c w : Nat),
  0<N → HeapRun N s a b c w →
    ((a+b+c+w : Nat):ℝ) ≤ C*(a+b*Real.logb 2 (N+2)+c*Real.logb 2 (Real.logb 2 (N+4)))

abbrev Label := List Nat
abbrev Interval := Nat × Nat
def validText (t : Label) := 2≤t.length ∧ t.getLast?=some 0 ∧ ∀ i : Fin (t.length-1), t[i.val]?=some 1 ∨ t[i.val]?=some 2
def suffixArray (t : Label) := (List.range t.length).mergeSort (fun i j => decide (t.drop i≤t.drop j))
def bwt (t : Label) := (suffixArray t).map fun i => t.getD ((i+t.length-1)%t.length) 0
def runs (t : Label) := let b:=bwt t; if b.isEmpty then 0 else 1+(b.zip b.tail).countP (fun e => e.1!=e.2)
def suffixes (t : Label) := (suffixArray t).map t.drop
def explicitNode (t path : Label) := path=[] ∨ path ∈ suffixes t ∨ ∃ (a b : Nat), a≠b ∧
  (∃ s ∈ suffixes t, (path++[a]).IsPrefix s) ∧ ∃ s ∈ suffixes t, (path++[b]).IsPrefix s
noncomputable def labels (t : Label) : List Label := by
  classical exact (((suffixes t).flatMap List.inits).eraseDups.filter fun p => decide (explicitNode t p)).mergeSort
def interval (t p : Label) : Interval :=
  let ids := (List.range t.length).filter fun j => p.isPrefixOf ((suffixes t).getD j [])
  (ids.head?.getD 0,ids.getLast?.getD 0)
noncomputable def properAnc (t p : Label) := (labels t).filter fun x => x≠p ∧ x.isPrefixOf p
noncomputable def children (t p : Label) := (labels t).filter fun x => (properAnc t x).getLast?=some p
def ivals (p : Interval) := [p.1,p.2]
def nodeOut (t : Label) (p : Option Label) := p.elim [0] (fun q => 1::ivals (interval t q))
inductive Query (t : Label) : List Nat → List Nat → Prop where
  | root : Query t [0] (nodeOut t (some []))
  | leaf (i : Fin t.length) : Query t [1,i.val] [1,i.val,i.val]
  | parent {p} : explicitNode t p → Query t (2::ivals (interval t p)) (nodeOut t (properAnc t p).getLast?)
  | first {p} : explicitNode t p → Query t (3::ivals (interval t p)) (nodeOut t (children t p).head?)
  | sibling {p} : explicitNode t p → Query t (4::ivals (interval t p)) (nodeOut t
      ((properAnc t p).getLast?.bind fun parent => let ks:=children t parent; ks[(ks.idxOf p)+1]?))
  | child {p} (a : Fin 3) : explicitNode t p → Query t (5::a.val::ivals (interval t p))
      (nodeOut t ((children t p).find? fun x => x[p.length]?=some a.val))
  | depth {p} : explicitNode t p → Query t (6::ivals (interval t p)) [(properAnc t p).length]
  | stringDepth {p} : explicitNode t p → Query t (7::ivals (interval t p)) [p.length]
  | lca {p q} : explicitNode t p → explicitNode t q → Query t (8::(ivals (interval t p)++ivals (interval t q)))
      (nodeOut t (((labels t).filter fun x=> x.isPrefixOf p && x.isPrefixOf q).getLast?))
  | suffixLink {p} : explicitNode t p → p≠[] → p ∉ suffixes t → Query t (9::ivals (interval t p)) (nodeOut t (some p.tail))
  | sa (j : Fin t.length) : Query t [10,j.val] [(suffixArray t).getD j.val 0]
  | isa (i : Fin t.length) : Query t [11,i.val] [(suffixArray t).idxOf i.val]
  | atText (i : Fin t.length) : Query t [12,i.val] [t[i]]
def suffixTree := ∃ (build query : RAM.Program) (B C K p c : Nat),
  8≤B ∧ 1≤p ∧ 1≤C ∧ 1≤K ∧ RAM.restricted false false false true true build ∧ RAM.restricted false false false true true query ∧
  ∀ t : Label, validText t → let n:=t.length; let w:=B*RAM.clog (n+2); let R:=runs t
    ∃ rep : List Nat, rep.length≤C*R ∧ RAM.detOut build (K*n^p) (RAM.init w t [n]) (·=rep) ∧
    ∀ x y, Query t x y →
      let s : RAM.State w := {RAM.init w [] (n::x) with limit:=C*R,mem:=fun i=>BitVec.ofNat w (rep.getD i 0)}
      RAM.detOut query (K*(RAM.clog (n+2))^c) s (·=y)

/-! An aligned single-disk machine for the BFS card. Flat field addresses below
`M × F` are the only internal mutable store. Keys can only be copied or compared.
Numeric cells have a polynomial magnitude bound, fixed uniformly by the program.
Block transfers charge one I/O even if their tail is outside the logical disk.
`M` and `B` are available saturated at that polynomial bound; a larger value
already exceeds every usable disk address. CPU steps have no deadline. -/
namespace External
inductive Cell where | blank | key (v : Nat) | num (v : Int) deriving DecidableEq, Inhabited
inductive CPU where
  | literal (dst k : Nat) | capacity (dst : Nat) (blockSize : Bool)
  | move (dst src : Nat) | get (dst pointer : Nat) | put (pointer src : Nat)
  | add (dst a b : Nat) | sub (dst a b : Nat) | mul (dst a b : Nat) | quo (dst a b : Nat)
  | eqv (a b label : Nat) | lt (a b label : Nat) | jump (label : Nat)
  | transfer (writeDisk : Bool) (diskBlock internalRecord : Nat) | halt
structure State where
  pc : Nat
  internal : Nat → Cell
  disk : Nat → Cell
  ios : Nat
def number : Cell → Option Int | .num z => some z | _ => none
def index (c : Cell) : Option Nat := do
  let z ← number c
  if 0≤z then some z.toNat else none
def smaller : Cell → Cell → Option Bool
  | .key a,.key b => some (a<b) | .num a,.num b => some (a<b) | _,_ => none

def step (P : List CPU) (F M B cap : Nat) (s : State) : Option State := do
  let instr ← P[s.pc]?
  let get := fun i => if i<M*F then some (s.internal i) else none
  let put := fun i c => if i<M*F then some {s with pc:=s.pc+1,internal:=Function.update s.internal i c} else none
  let bounded := fun (i : Nat) (z : Int) => if z.natAbs≤cap then put i (.num z) else none
  let arith := fun d i j (f : Int → Int → Option Int) => do
    let x ← number (← get i)
    let y ← number (← get j)
    bounded d (← f x y)
  let branch := fun (b : Bool) l => some {s with pc:=if b then l else s.pc+1}
  match instr with
  | .halt => none
  | .literal d k => bounded d k
  | .capacity d b => bounded d (min cap (if b then B else M))
  | .move d i => put d (← get i)
  | .get d i => put d (← get (← index (← get i)))
  | .put i j => put (← index (← get i)) (← get j)
  | .add d i j => arith d i j fun x y => some (x+y)
  | .sub d i j => arith d i j fun x y => some (x-y)
  | .mul d i j => arith d i j fun x y => some (x*y)
  | .quo d i j => arith d i j fun x y => if y=0 then none else some (x/y)
  | .eqv i j l => branch ((← get i)=(← get j)) l
  | .lt i j l => branch (← smaller (← get i) (← get j)) l
  | .jump l => branch true l
  | .transfer writeDisk i j =>
    let block ← index (← get i)
    let dst ← index (← get j)
    if dst+B>M ∨ cap≤block*B then none else
      let ext:=block*B*F
      let buf:=dst*F
      let span:=B*F
      if writeDisk then
        some {s with pc:=s.pc+1,ios:=s.ios+1,disk:=fun k =>
          if ext≤k ∧ k<ext+span ∧ k<cap*F then s.internal (buf+k-ext) else s.disk k}
      else
        some {s with pc:=s.pc+1,ios:=s.ios+1,internal:=fun k =>
          if buf≤k ∧ k<buf+span then s.disk (ext+k-buf) else s.internal k}

def run (P : List CPU) (F M B cap : Nat) : Nat → State → Option State
  | 0,s => match P[s.pc]? with | some .halt => some s | _ => none
  | t+1,s => match P[s.pc]? with
    | some .halt => some s
    | _ => (step P F M B cap s).bind (run P F M B cap t)

def input {n} (s : Fin n) (vs : List (Fin n)) (es : List (Fin n × Fin n)) : List (List Cell) :=
  [[.num n,.num es.length,.key s.val]] ++ vs.map (fun v => [.key v.val]) ++ es.map (fun (u,v) => [.key u.val,.key v.val])

def init (F : Nat) (rows : List (List Cell)) : State :=
  ⟨0,fun _ => .blank,fun k => (rows.getD (k/F) []).getD (k%F) .blank,0⟩

def edgeRecords {n} (g : Graph n) (es : List (Fin n × Fin n)) :=
  ∀ u v, u≤v → (es.count (u,v)+(if u=v then 0 else es.count (v,u))) = (if g u v then 1 else 0)

noncomputable def answer {n} (g : Graph n) (s v : Fin n) : Cell := by
  classical exact if reachable g s v then .num (distance g s v) else .blank

noncomputable def sorting (N M B : Nat) : ℝ :=
  let q:=max 1 ((N:ℝ)/B)
  q*max 1 (Real.logb ((M:ℝ)/B) q)

def bfs := ∃ (P : List CPU) (F D : Nat) (C : ℝ), 3≤F ∧ 1≤D ∧ 0<C ∧
  ∀ (n M B : Nat) (g : Graph n) (s : Fin n) (vs : List (Fin n)) (es : List (Fin n × Fin n)),
    1≤B → 2*B≤M → simple g → vs.Perm (List.finRange n) → edgeRecords g es →
    let N:=n+es.length; let rows:=input s vs es; let cap:=(N+2)^D
    ∃ (fuel : Nat) (final : State) (order : Equiv.Perm (Fin n)),
      run P F M B cap fuel (init F rows)=some final ∧ final.ios≤C*sorting N M B ∧
      ∀ i : Fin n, final.disk ((rows.length+i.val)*F)=.key (order i).val ∧
        final.disk ((rows.length+i.val)*F+1)=answer g s (order i)
end External
end TCS500.Full.D.Extra
