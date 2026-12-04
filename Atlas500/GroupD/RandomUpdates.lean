import GroupD.Online
namespace TCS500.Full.D
noncomputable section
open AtlasA.RAM
open scoped BigOperators Classical

def mateOK {n w} (G : UG n) (ε : ℚ) (s : State w) :=
  let mate := fun (i : Fin n) => (s.mem (i.val+1)).toNat
  let size := (s.mem 0).toNat
  (∀ i, mate i=0 ∨ ∃ j : Fin n, mate i=j.val+1 ∧ G i j=true ∧ mate j=i.val+1) ∧
  2*size=countTrue (fun i => mate i ≠ 0) ∧
  ∀ E : Finset (Fin n × Fin n), (∀ e ∈ E, e.1<e.2 ∧ G e.1 e.2=true) →
    (∀ e ∈ E, ∀ f ∈ E, e≠f → e.1≠f.1 ∧ e.1≠f.2 ∧ e.2≠f.1 ∧ e.2≠f.2) → E.card≤(1+ε)*size
abbrev EdgeUpdate (n : Nat) := Bool × Fin n × Fin n
def matchingCalls {n w} (ε : ℚ) (G : UG n) : List (EdgeUpdate n) → Option (List (Call w))
  | [] => some []
  | (b,i,j)::ops => do
    if i=j ∨ G i j=b then none else
      let H := updG G b i j
      let cs ← matchingCalls ε H ops
      return {data:=[if b then 1 else 2,i.val+1,j.val+1],space:=2^w,correct:=mateOK H ε}::cs
def dynamicMatching := ∀ ε : ℚ, 0<ε → ε<1 → ∀ a ≥ 1, ∃ (B K d : Nat) (p : Program), 1≤B ∧
  restricted false true false true true p ∧ ∀ n ≥ 2, let w := B*clog (n+2)
  let ini : Call w := {data:=[0,n],space:=2^w,correct:=fun _ => True}
  ∀ (ops : List (EdgeUpdate n)) (cs : List (Call w)), ops.length≤n^a → matchingCalls ε (fun _ _ => false) ops=some cs →
    expected p (ini::cs) (K*(n+ops.length*(clog (n+2))^d):Nat) ∧ joint p (ini::cs) (1-1/(n:ℝ)^3)

def minCut {n} (G : UG n) : Nat := sInf {d | ∃ S : Finset (Fin n), S.Nonempty ∧ S≠Finset.univ ∧
  d=countTrue (fun e : Fin n × Fin n => e.1 ∈ S ∧ e.2 ∉ S ∧ G e.1 e.2=true)}
def minCutCalls {n w} (sp qt : Nat) (G : UG n) : List (GEvent n) → Option (List (Call w))
  | [] => some []
  | .put b i j :: ops => do
    if i=j ∨ G i j=b then none else
      let cs ← minCutCalls sp qt (updG G b i j) ops
      return {data:=[if b then 1 else 2,i.val,j.val],space:=sp,correct:=fun _ => True}::cs
  | .query _ _ :: ops => do
    let cs ← minCutCalls sp qt G ops
    return {data:=[3],space:=sp,clock:=some qt,counted:=false,correct:=fun s => wordsOut s=[minCut G]}::cs
def dynamicCut := ∃ (p : Program) (b c : Nat) (B : Nat → Nat), 1≤b ∧
  (∃ m : Machine, ∀ a, ∃ t, detRun m (bin a) t=some (true,bin (B a))) ∧ restricted false true false true true p ∧
  ∀ a ≥ 1, 1≤B a ∧ ∃ C : Nat, ∀ n ≥ 2, let L := clog (n+2)
  let w := B a*L
  let ini : Call w := {data:=[0,n,a],space:=C*n^b,correct:=fun _ => True}
  ∀ (ops : List (GEvent n)) (cs : List (Call w)), ops.length≤n^a → minCutCalls (C*n^b) (C*L^c) (fun _ _ => false) ops=some cs →
    let U := ops.countP (fun o => match o with | .put .. => true | _ => false)
    guarded p (ini::cs) ∧ expected p (ini::cs) (C*(n^b+U*L^c):Nat) ∧ joint p (ini::cs) (1-1/(n:ℝ)^3)

def kruskal {n} (G : WG n) :=
  let es := ((List.finRange n).flatMap (fun i => (List.finRange n).filterMap (fun j =>
    if i<j then (G i j).map (fun v => (v,i,j)) else none)))
  let sorted := es.mergeSort (fun (w,a,b) (v,c,d) => decide (w<v ∨ (w=v ∧ (a<c ∨ (a=c ∧ b≤d)))))
  sorted.foldl (fun (F : UG n) (_,i,j) => if AtlasA.reachable F i j then F else updG F true i j) (fun _ _ => false)
def changes {n} (G H : UG n) :=
  let es := (AtlasA.undirectedList G).filter (fun (i,j) => !(H i j))
  es.length::es.flatMap (fun (i,j) => [i.val+1,j.val+1])
def forestCalls {w n} (sp ut : Nat) (G : WG n) : List (Fin n × Fin n × Option Nat) → Option (List (Call w))
  | [] => some []
  | (i,j,v)::ops => do
    if i=j ∨ ((G i j).isSome=v.isSome) ∨ (∃ z, v=some z ∧ (z=0 ∨ n^4<z)) then none else
      let H := fun a b => if (i=a ∧ j=b) ∨ (i=b ∧ j=a) then v else G a b
      let cs ← forestCalls sp ut H ops
      return {data:=[if v.isSome then 1 else 2,i.val,j.val,v.getD 0],space:=sp,clock:=some ut,correct:=fun s =>
        wordsOut s=changes (kruskal G) (kruskal H)++changes (kruskal H) (kruskal G)}::cs
def dynamicForest := ∀ a ≥ 1, ∀ b ≥ 1, ∃ (B K d k : Nat) (p : Program), 1≤B ∧
  restricted false true false true true p ∧ ∀ n ≥ 2, let L := clog (n+2)
  let w := B*L
  let ini : Call w := {data:=[0,n],space:=K*n^d,clock:=some (K*n^d),correct:=fun _ => True}
  ∀ (ops : List (Fin n × Fin n × Option Nat)) (cs : List (Call w)), ops.length≤n^a → forestCalls (K*n^d) (K*L^k) (fun _ _ => none) ops=some cs →
    guarded p (ini::cs) ∧ joint p (ini::cs) (1-1/(n:ℝ)^b)
end
end TCS500.Full.D
