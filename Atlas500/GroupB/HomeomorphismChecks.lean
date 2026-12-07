import GroupB.Homeomorphism
import Mathlib.Tactic.FinCases
import Mathlib.Data.Fintype.Perm
namespace Atlas500.B.ThreeManifold.Checks
open Atlas500.B Atlas500.B.ThreeManifold

def loose (n : Nat) : Triangulation := ⟨n, fun _ => none⟩

example : encode (loose 1) = [true,false,false,false,false,false] := by decide
example : (encode (loose 1) ++ encode (loose 2)).length = 17 := by decide
example : ¬Promised (loose 0) := by intro h; exact Nat.lt_irrefl _ h.1
example (n : Nat) : Reciprocal (loose n) := by intro _ _ h; cases h

theorem permCodes : Function.Bijective facePerm := by
  apply (Fintype.bijective_iff_injective_and_card facePerm).mpr
  exact ⟨by decide, by rw [Fintype.card_perm, Fintype.card_fin, Fintype.card_fin]; rfl⟩
example : (facePerm 4).symm = facePerm 5 := by decide
example : (facePerm 4).symm ≠ facePerm 4 := by decide

def fixedPair : Triangulation := ⟨1, fun s => some ⟨s,0⟩⟩
example : ¬Reciprocal fixedPair := by
  intro good
  exact (good ((0 : Fin 1),0) ⟨((0 : Fin 1),0),0⟩ rfl).1 rfl

theorem noglue (n : Nat) {a b : Fin n × Tetrahedron}
    (r : Relation.EqvGen (Glues (loose n)) a b) : a=b := by
  induction r with
  | rel _ _ h => obtain ⟨_,_,contra,_⟩ := h; cases contra
  | refl => rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ h1 h2 => exact h1.trans h2

/-- The quotient of an unglued collection is homeomorphic to the disjoint union. -/
def looseHomeo (n : Nat) : Realization (loose n) ≃ₜ (Fin n × Tetrahedron) where
  toFun := Quotient.lift id (fun _ _ h => noglue n h)
  invFun := Quotient.mk _
  left_inv := fun x => Quotient.inductionOn x (fun _ => rfl)
  right_inv := fun _ => rfl
  continuous_toFun := continuous_id.quotient_lift _
  continuous_invFun := @continuous_quotient_mk' _ _ (Relation.EqvGen.setoid (Glues (loose n)))

def twin : Triangulation := ⟨2, fun s => if s.2 = 0 then
  some ⟨(if s.1=0 then 1 else 0,0),0⟩ else none⟩

example : encode twin =
    [true, true, false] ++
    [true, false, true, false, false, false, false, false] ++ [false, false, false] ++
    [true, false, false, false, false, false, false, false] ++ [false, false, false] := by decide

example : Reciprocal twin := by
  intro s a h
  obtain ⟨i,f⟩ := s
  fin_cases i <;> fin_cases f <;> simp [twin] at h <;> cases h <;>
    decide

theorem identicalFace (x : Tetrahedron) (hx : x.val 0=0) :
    (Quotient.mk (Relation.EqvGen.setoid (Glues twin)) ((0:Fin 2),x) : Realization twin) = Quotient.mk _ ((1:Fin 2),x) := by
  apply Quotient.sound
  apply Relation.EqvGen.rel
  refine ⟨0, ⟨((1 : Fin 2),0),0⟩, rfl, rfl, hx, hx, ?_⟩
  intro i
  rfl

end Atlas500.B.ThreeManifold.Checks
