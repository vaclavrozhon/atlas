import GroupD.ContinuousTests
import GroupD.WordStrings
namespace TCS500.Full.D
noncomputable section
open scoped Classical BigOperators
def valueRun {n} (p : List Atlas500.B.ROp) (ε : ℚ) (f : Finset (Fin n) → ℝ) (time : Nat) :
    (fuel : Nat) → (Fin fuel → Bool) → List ℝ → Nat → Option (Bool × Nat)
  | 0,_,_,_ => none
  | k+1,r,h,c => do
    let out ← Atlas500.B.realDet p ([(n:ℝ),ε.num,ε.den,h.length]++h) time
    if out=[0] then return (false,c)
    if out=[1] then return (true,c)
    if out=[2] then valueRun p ε f time k (fun i => r i.succ) (h++[if r 0 then 1 else 0]) c
    else
      let S := Finset.univ.filter (fun i : Fin n => out.getD (i.val+1) 0=1)
      if out=3::List.ofFn (fun i : Fin n => if i ∈ S then (1:ℝ) else 0) then
        valueRun p ε f time k (fun i => r i.succ) (h++[f S]) (c+1)
      else none
def submod {n} (f : Finset (Fin n) → ℝ) := ∀ S T, f (S∩T)+f (S∪T) ≤ f S+f T
def submodTest := ∃ (p : List Atlas500.B.ROp) (C k : Nat), Atlas500.B.ratProg p ∧ Atlas500.B.noSqrt p ∧
  ∀ n ≥ 1, ∀ ε : ℚ, 0<ε → ε<1 → ∀ f : Finset (Fin n) → ℝ, ∃ t : Nat,
  let rr := fun r => valueRun p ε f t t r [] 0
  (∀ r, ∃ b q, rr r=some (b,q) ∧ (q:ℚ)≤C*(((n+1:Nat):ℚ)/ε)^k ∧ (submod f → b=true)) ∧
  ((∀ g, submod g → ε*2^n ≤ (countTrue (fun S => f S≠g S):ℚ)) →
    2*2^t ≤ 3*countTrue (fun r => ∃ q, rr r=some (false,q)))
end
end TCS500.Full.D
