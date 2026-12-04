import GroupD.Codes
namespace TCS500.Full.D
noncomputable section
open scoped Classical BigOperators
inductive ListOp where | insert (rank : Nat) | remove (id : Nat)
def ListOp.bits : ListOp → Bits | .insert j => false::code j | .remove i => true::code i
/-- An insertion's occurrence number is a stable, fresh item identifier. -/
def live (n : Nat) (l : List ListOp) : Option (List Nat) :=
  l.zipIdx.foldlM (fun xs (op,id) => match op with
    | .insert j => if j≤xs.length ∧ xs.length<n then some (xs.take j ++ [id] ++ xs.drop j) else none
    | .remove i => if i ∈ xs then some (xs.erase i) else none) []
def labels (x : Bits) (size width : Nat) := (List.range size).map (fun j =>
  ((x.drop (j*width)).take width).foldl (fun a b => 2*a+b.toNat) 0)
def labelCost (xs ys : List (Nat × Nat)) :=
  1 + (ys.filter (fun (i,v) => (xs.lookup i) ≠ some v)).length
def labelRun (m : Machine) (n : Nat) (ops : List ListOp) (t : Nat) (r : Fin t → Bool) :
    Option (List (List (Nat × Nat))) := (List.range ops.length).mapM fun j => do
  let os := ops.take (j+1)
  let xs ← live n os
  let (b,out) ← run m t r (initial m (code n ++ seqCode ListOp.bits os))
  let width := (2*n).log2+1
  let ys := labels out xs.length width
  if b=true ∧ out.length=xs.length*width ∧ ys.Pairwise (· < ·) ∧ (∀ v ∈ ys, 1≤v ∧ v≤2*n)
  then return xs.zip ys else none
def labelWork (trace : List (List (Nat × Nat))) := ((([]::trace).zip trace).map (fun (x,y) => labelCost x y)).sum
def onlineLabels := ∃ (m : Machine) (K : Nat), ∀ n ≥ 2, ∀ ops : List ListOp, (live n ops).isSome →
  (∀ ε : ℝ, 0<ε → ∃ t : Nat, (1-ε)*2^t ≤ (countTrue (fun r => (labelRun m n ops t r).isSome):ℝ)) ∧
  ∀ t : Nat, (∑ r : Fin t → Bool, (labelRun m n ops t r).elim 0 labelWork : Nat) ≤
    (2^t:ℝ)*K*(n+ops.length*lg (n+2))
end
end TCS500.Full.D
