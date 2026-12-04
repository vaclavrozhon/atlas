import GroupD.RandomUpdates
namespace TCS500.Full.D
open AtlasA.RAM
open scoped Classical
noncomputable section
def topoCalls {n w} (order : State w → Equiv.Perm (Fin n)) (K k : Nat) (G : UG n) (m : Nat) :
    List (GEvent n) → Option (List (Call w))
  | [] => some []
  | .put b i j :: ops => do
    if !b ∨ i=j ∨ G i j=true ∨ AtlasA.reachable G j i then none else
      let H := fun x y => if x=i ∧ y=j then true else G x y
      let cs ← topoCalls order K k H (m+1) ops
      return {data:=[1,i.val,j.val],space:=K*(n+m+1)*(clog (n+2))^k,correct:=fun s => ∀ x y, H x y=true → order s x < order s y}::cs
  | .query i j :: ops => do
    let cs ← topoCalls order K k G m ops
    return {data:=[2,i.val,j.val],space:=K*(n+m)*(clog (n+2))^k,clock:=some K,counted:=false,correct:=fun s => wordsOut s=[(decide (order s i < order s j)).toNat],links:=fun a b => order a=order b}::cs
def topologicalUpdates := ∃ (B K k : Nat) (p : Program), 3≤B ∧ restricted false true false true true p ∧
  ∃ ord : (n : Nat) → State (B*clog (n+2)) → Equiv.Perm (Fin n), ∀ η : ℝ, 0<η → ∃ C : Nat,
  ∀ n ≥ 2, let w := B*clog (n+2)
  let ini : Call w := {data:=[0,n],space:=K*n*(clog (n+2))^k,correct:=fun _ => True}
  ∀ ops (cs : List (Call w)), topoCalls (ord n) K k (fun _ _ => false) 0 ops=some cs →
    let m := ops.countP (fun o => match o with | .put .. => true | _ => false)
    guarded p (ini::cs) ∧ expected p (ini::cs) (C*((n+m:Nat):ℝ)^(1+η)) ∧ ∀ t r, (watch p (ini::cs) t r).correct=true

inductive StringOp (a : Nat) where | insert (i : Nat) (v : Fin a) | delete (i : Nat) | subst (i : Nat) (v : Fin a)
def StringOp.apply {a} (s : List (Fin a)) : StringOp a → Option (List (Fin a))
  | .insert i v => if i≤s.length ∧ s.length<a then some (s.take i++[v]++s.drop i) else none
  | .delete i => if i<s.length then some (s.take i++s.drop (i+1)) else none
  | .subst i v => if i<s.length then some (s.set i v) else none
def StringOp.data {a} : StringOp a → List Nat
  | .insert i v => [1,i,v.val+1] | .delete i => [2,i] | .subst i v => [3,i,v.val+1]
def editCalls {n w} (factor sp qt : Nat) (s t : List (Fin n)) :
    List (Option (Bool × StringOp n)) → Option (List (Call w))
  | [] => some []
  | none::ops => do
    let cs ← editCalls factor sp qt s t ops
    let d := chainCost Change s t
    return {data:=[1],space:=sp,clock:=some qt,counted:=false,correct:=fun st => ∃ z, wordsOut st=[z] ∧ d≤z ∧ z≤factor*d}::cs
  | some (b,o)::ops => do
    let u ← o.apply (if b then s else t)
    let cs ← editCalls factor sp qt (if b then u else s) (if b then t else u) ops
    return {data:=2::b.toNat::o.data,space:=sp,correct:=fun _ => True}::cs
def dynamicEdit := ∃ (p : Program) (B A K k : Nat), 1≤B ∧ 1≤A ∧ restricted false true false true true p ∧
  ∀ n ≥ 2, let w := B*clog (n+2)
  ∀ s t : List (Fin n), s.length≤n → t.length≤n →
  let ini : Call w := {data:=[0,n,s.length,t.length]++(s++t).map (fun z => z.val+1),space:=K*n^k,clock:=some (K*n^k),counted:=false,correct:=fun _ => True}
  ∀ ops (cs : List (Call w)), editCalls A (K*n^k) K s t ops=some cs →
    guarded p (ini::cs) ∧ expected p (ini::cs) (K*(ops.countP Option.isSome)*(clog (n+2))^k:Nat) ∧
    ∀ j : Fin cs.length, (ops[j.val]?.join).isNone →
      joint p (ini::(cs.zipIdx.map (fun (c,i) => if i=j.val then c else {c with correct:=fun _ => True}))) (2/3)
end
end TCS500.Full.D
