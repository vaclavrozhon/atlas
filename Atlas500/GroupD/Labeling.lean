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
def readLabelWord (bits : Bits) : Nat := bits.foldl (fun a b => 2*a+b.toNat) 0

/-- The output for each update is a chronological sequence of (item, new label) writes.
The identifier is the time of the insertion, never the item's current rank. -/
def writesFor (out : Bits) (idWidth labelWidth : Nat) : Option (List (Nat × Nat)) := do
  let width := idWidth + labelWidth
  guard (0 < width ∧ out.length % width = 0)
  return (List.range (out.length / width)).map fun j =>
    let rest := out.drop (j*width)
    (readLabelWord (rest.take idWidth), readLabelWord ((rest.drop idWidth).take labelWidth))

def labelUpdate (xs : List Nat) (old : List (Nat × Nat)) (writes : List (Nat × Nat)) (n : Nat) :
    Option (List (Nat × Nat) × Nat) := do
  let (table,cost) ← writes.foldlM (fun (state : List (Nat × Nat) × Nat) (i,v) => do
    guard (i ∈ xs)
    let previous := state.1.lookup i
    return ((i,v) :: state.1, state.2 + (if previous = some v then 0 else 1)))
    (old.filter (fun e => decide (e.1 ∈ xs)), 1)
  let finalLabels ← xs.mapM (fun i => table.lookup i)
  guard (finalLabels.Pairwise (· < ·) ∧ ∀ v ∈ finalLabels, 1 ≤ v ∧ v ≤ 2*n)
  return (xs.zip finalLabels, cost)

def labelRun (m : Machine) (n : Nat) (ops : List ListOp) (t : Nat) (r : Fin t → Bool) :
    Option Nat := do
  let (_,cost) ← (List.range ops.length).foldlM (fun (state : List (Nat × Nat) × Nat) j => do
    let os := ops.take (j+1)
    let xs ← live n os
    let (b,out) ← run m t r (initial m (code n ++ seqCode ListOp.bits os))
    guard b
    let writes ← writesFor out (j.log2+1) ((2*n).log2+1)
    let (table,delta) ← labelUpdate xs state.1 writes n
    return (table,state.2+delta)) ([],0)
  return cost
def onlineLabels := ∃ (m : Machine) (K : Nat), ∀ n ≥ 2, ∀ ops : List ListOp, (live n ops).isSome →
  (∀ ε : ℝ, 0<ε → ∃ t : Nat, (1-ε)*2^t ≤ (countTrue (fun r => (labelRun m n ops t r).isSome):ℝ)) ∧
  ∀ t : Nat, (∑ r : Fin t → Bool, (labelRun m n ops t r).getD 0 : Nat) ≤
    (2^t:ℝ)*K*(n+ops.length*lg (n+2))
end
end TCS500.Full.D
