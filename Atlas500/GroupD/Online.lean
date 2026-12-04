import GroupD.WordStrings
namespace TCS500.Full.D
noncomputable section
open AtlasA.RAM
open scoped BigOperators Classical
structure Call (w : Nat) where
  data : List Nat
  space : Nat
  correct : State w → Prop
  /-- The clock bound is per call when present. -/
  clock : Option Nat := none
  counted : Bool := true
  links : State w → State w → Prop := fun _ _ => True
structure View (w : Nat) where
  before : Option (State w) := none
  completed : Nat := 0
  cost : Nat := 0
  localCost : Nat := 0
  safe : Bool := true
  correct : Bool := true
def takeCall {w} (old : State w) (data : List Nat) : State w :=
  {old with pc:=0, outRev:=[], input:=fun i => BitVec.ofNat w (data.getD i.toNat 0)}
def observe {w} (p : Program) : (t : Nat) → (Fin t → BitVec w) → List (Call w) → State w → View w → View w
  | 0,_,_,_,v => v
  | _+1,_,[],_,v => v
  | t+1,r,c::cs,s,v =>
    let addrOK := match p[s.pc]? with
      | some (.load _ a) | some (.store a _) => (s.reg a).toNat < c.space
      | _ => True
    let ok := addrOK ∧ (∀ a, c.space≤a → s.mem a=0) ∧ ∀ z, c.clock=some z → v.localCost+1≤z
    let u := {v with safe := v.safe && decide ok, localCost:=v.localCost+1, cost:=v.cost+c.counted.toNat}
    let recu := observe p t (fun i => r i.succ)
    match step p s with
    | .go s' => recu (c::cs) s' u
    | .draw f => recu (c::cs) (f (r 0)) u
    | .halt _ => recu cs (takeCall s ((cs.head?.map Call.data).getD []))
        {u with correct:=u.correct && decide (c.correct s ∧ c.links (v.before.getD s) s), before:=some s, localCost:=0, completed:=u.completed+1}
def watch {w} (p : Program) (cs : List (Call w)) (t : Nat) (r : Fin t → Fin (2^w)) :=
  observe p t (fun i => BitVec.ofNat w (r i).val) cs (init w ((cs.head?.map Call.data).getD []) []) {}
def guarded {w} (p : Program) (cs : List (Call w)) := ∀ t r, (watch p cs t r).safe=true
def detSequence {w} (p : Program) (cs : List (Call w)) (budget : Nat) :=
  ∃ t : Nat, let v := watch p cs t (fun _ => 0)
             v.completed=cs.length ∧ v.safe=true ∧ v.correct=true ∧ v.cost≤budget
def expected {w} (p : Program) (cs : List (Call w)) (budget : ℝ) := ∀ t : Nat,
  (∑ r : Fin t → Fin (2^w), ((watch p cs t r).cost:ℝ)) ≤ budget*(Fintype.card (Fin t → Fin (2^w)):Nat)
def joint {w} (p : Program) (cs : List (Call w)) (prob : ℝ) := ∀ ε : ℝ, 0<ε → ∃ t : Nat,
  (prob-ε)*Fintype.card (Fin t → Fin (2^w)) ≤
    (countTrue (fun r => let v := watch p cs t r; v.completed=cs.length ∧ v.correct=true):ℝ)
def wordsOut {w} (s : State w) := s.outRev.reverse.map BitVec.toNat
inductive GEvent (n : Nat) where | put (b : Bool) (i j : Fin n) | query (i j : Fin n)
def updG {n} (G : UG n) (b : Bool) (i j : Fin n) : UG n :=
  fun x y => if (x=i ∧ y=j) ∨ (x=j ∧ y=i) then b else G x y
def dynCalls {n w} (planar : Bool) (S : Nat → Nat) (ut qt : Nat) (G : UG n) :
    List (GEvent n) → Option (List (Call w))
  | [] => some []
  | .put b i j :: xs => do
    if i=j ∨ G i j=b then none else
      let H := updG G b i j
      let rest ← dynCalls planar S ut qt H xs
      return {data:=[if b then 1 else 2,i.val,j.val], space:=max (S (AtlasA.edges H)) (S (AtlasA.edges G)), clock:=some ut, correct:=fun _ => True} :: rest
  | .query i j :: xs => do
    let rest ← dynCalls planar S ut qt G xs
    return {data:=if planar then [3] else [3,i.val,j.val], space:=S (AtlasA.edges G), clock:=some qt, correct:=fun s => wordsOut s=[(decide (if planar then AtlasA.plane G else AtlasA.reachable G i j)).toNat]} :: rest
def dynamicGraph (planar : Bool) := ∃ (p : Program) (B C d k : Nat), 0<B ∧ 0<C ∧ restricted false false false true true p ∧
  ∀ n ≥ 2, let w := if planar then B*clog (n+2) else ⌈B*lg n⌉₊
           let L := clog (n+2)
           let space := fun m => if planar then C*(n+m)*L^k else C*n^d
           let it := if planar then C*n*L^k else C*n^d
           let initCall : Call w := {data:=[0,n],space:=space 0,clock:=some it,correct:=fun _ => True}
           ∀ (ops : List (GEvent n)) (cs : List (Call w)), dynCalls planar space (C*L^k)
             (if planar then C else C*L^k) (fun _ _ => false) ops=some cs →
             detSequence p (initCall::cs) (it+ops.length*C*L^k)
def dynamicConnectivity := dynamicGraph false
def dynamicPlanarity := dynamicGraph true

inductive WEvent (n : Nat) where | change (i j : Fin n) (val : Option Nat) | query (i j : Fin n)
abbrev WG (n : Nat) := Fin n → Fin n → Option Nat
def pathWeight {n} (G : WG n) (s : Fin n) (p : List (Fin n)) : Option Nat :=
  ((s::p).zip p).foldlM (fun a (u,v) => (G u v).map (·+a)) 0
def optDist {n} (G : WG n) (s t : Fin n) := {z : Nat | ∃ p, (s::p).getLast?=some t ∧ pathWeight G s p=some z}
def dagInput {n} (es : List (Fin n × Fin n × Nat)) := es.flatMap (fun (i,j,u) => [i.val,j.val,u])
def weightedCalls {n w} (cap maxWeight space qt : Nat) (G : WG n) : List (WEvent n) → Option (List (Call w))
  | [] => some []
  | .change i j v :: ops => do
    if i=j ∨ (v=none ∧ G i j=none) ∨ (∃ z, v=some z ∧ (z=0 ∨ maxWeight<z)) then none else
      let H := fun x y => if x=i ∧ y=j then v else G x y
      if cap < countTrue (fun e : Fin n × Fin n => (H e.1 e.2).isSome) then none else
        let cs ← weightedCalls cap maxWeight space qt H ops
        return {data:=[if v.isNone then 2 else if (G i j).isNone then 1 else 3,i.val,j.val,v.getD 0],space,correct:=fun _ => True} :: cs
  | .query i j :: ops => do
    let cs ← weightedCalls cap maxWeight space qt G ops
    let d := optDist G i j
    return {data:=[4,i.val,j.val],space,clock:=some qt,correct:=fun s =>
      wordsOut s=(if d.Nonempty then [1,sInf d] else [0])} :: cs
def dynamicAPSP := ∀ c ≥ 1, ∃ (p : Program) (B K a d : Nat), c+3≤B ∧ restricted false false false true true p ∧
  ∀ n ≥ 2, ∀ m ≥ n, m≤n^2 → ∀ es : List (Fin n × Fin n × Nat), es.length≤m →
  (es.map (fun (i,j,_) => (i,j))).Nodup → (∀ e ∈ es, e.1≠e.2.1 ∧ 1≤e.2.2 ∧ e.2.2≤n^c) →
  let w := B*clog (n+2)
  let G := fun i j => (es.find? (fun e => e.1=i ∧ e.2.1=j)).map (fun e => e.2.2)
  let qt := K*(clog (n+2))^a
  let ini : Call w := {data:=[0,n,m,es.length]++dagInput es,space:=K*n^d,clock:=some (K*n^d),counted:=false,correct:=fun _ => True}
  ∀ (ops : List (WEvent n)) cs, weightedCalls m (n^c) (K*n^d) qt G ops=some cs →
    let Q := ops.countP (fun o => match o with | .query .. => true | _ => false)
    detSequence p (ini::cs) (qt*(Q+(ops.length-Q)*m))
end
end TCS500.Full.D
