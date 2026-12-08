import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Constructions.BorelSpace.Real
import GroupB.RealPrograms
import GroupB.Complexes
import Mathlib.Topology.Connected.Clopen

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def noncol {d} (x y z : Vec d) := ¬∃ a b : ℝ, a+b = 1 ∧ z = a • x + b • y

def facet (P F : Set (Vec 3)) := ∃ a : Vec 3, a≠0 ∧ ∃ b : ℝ, (∀ x∈P, dot a x ≤ b) ∧
  F = {x ∈ P | dot a x=b} ∧ ∃ x ∈ F, ∃ y ∈ F, ∃ z ∈ F, x≠y ∧ noncol x y z

def tcs0406 : Prop := ∀ V : Finset (Vec 3), let P := convexHull ℝ (V:Set (Vec 3))
  (interior P).Nonempty → ∀ n : ℕ, ∀ fs : Fin n → Set (Vec 3), Function.Injective fs →
  (∀ F, facet P F ↔ ∃ i, fs i=F) → ∃ g : Fin n → Vec 3 → Vec 2,
    (∀ i, ∀ x ∈ fs i, ∀ y ∈ fs i, distanceE (g i x) (g i y)=distanceE x y) ∧
    (∀ i j, i≠j → Disjoint (interior (g i '' fs i)) (interior (g j '' fs j))) ∧
    let glued := fun i j => i≠j ∧ (∃ x ∈ fs i ∩ fs j, ∃ y ∈ fs i ∩ fs j, x≠y) ∧ ∀ z ∈ fs i ∩ fs j, g i z=g j z
    ∀ i j, Relation.ReflTransGen glued i j

def geomHull {d} (V : Finset (Vec d)) := convexHull ℝ (V : Set (Vec d))
abbrev Tets := Finset (Finset (Vec 3))
def tetrahedralizes (P : Finset (Vec 3)) (T : Tets) :=
  (∀ S ∈ T, S.card=4 ∧ S ⊆ P) ∧ (∀ p ∈ P, ∃ S ∈ T, p ∈ S) ∧
  (∀ x, x∈geomHull P ↔ ∃ S ∈ T, x∈geomHull S) ∧
  ∀ A ∈ T, ∀ B ∈ T, geomHull A ∩ geomHull B = geomHull (A∩B)

def flip23 (T U : Tets) := ∃ A B : Finset (Vec 3), A.card=2 ∧ B.card=3 ∧ Disjoint A B ∧
  let blocks := fun (S : Finset (Vec 3)) => S.image (fun p => (A∪B).erase p)
  blocks A ⊆ T ∧ Disjoint (blocks B) T ∧ U=(T\blocks A) ∪ blocks B

def tcs0381 : Prop := ∀ P : Finset (Vec 3), P.card ≥ 4 →
  (∀ S ∈ P.powerset, S.card=4 → ¬∃ a : Vec 3, a≠0 ∧ ∃ r, ∀ x ∈ S, dot a x=r) →
  ∀ T U, tetrahedralizes P T → tetrahedralizes P U →
    Relation.ReflTransGen (fun C D => tetrahedralizes P C ∧ tetrahedralizes P D ∧ (flip23 C D ∨ flip23 D C)) T U

def cycleRel {n} (σ : Equiv.Perm (Fin n)) (a b : Fin n) :=
  ∃ i j : Fin n, j.val=(i.val+1)%n ∧ ((a=σ i ∧ b=σ j) ∨ (b=σ i ∧ a=σ j))
def polygonLang (w : Word) : Prop := ∃ (n : ℕ) (E : Graph n) (σ : Equiv.Perm (Fin n)),
  3 ≤ n ∧ graphSimple E ∧ w=tuple [encNat n,(List.ofFn (fun i => List.ofFn (E i))).flatten,vector (fun j : Fin n => encNat j.val) σ] ∧
  ∃ p : Fin n → Vec 2, drawing (cycleRel σ) p ∧
  let curve := {x : Vec 2 | ∃ i j, cycleRel σ i j ∧ seg (p i) (p j) x}
  let region := fun x => x∈curve ∨ ∃ R : ℝ, ∀ y ∈ connectedComponentIn curveᶜ x, lengthE y ≤ R
  ∀ i j, E i j=true ↔ i≠j ∧ ∀ x, seg (p i) (p j) x → region x

def tcs0416 : Prop := InP polygonLang

def boxUnionVol {n d} (lo hi : Fin n → Vec d) : ℝ :=
  ∑ s ∈ (Finset.univ : Finset (Fin n)).powerset.erase ∅,
    (-1:ℝ)^(s.card+1) * ∏ j : Fin d, max 0 (sInf ((fun i => hi i j) '' (s:Set (Fin n))) - sSup ((fun i => lo i j) '' (s:Set (Fin n))))

def tcs7184 (guess : ℕ → ℝ) : Prop := ∀ d ≥ 3, |guess d - sInf {a : ℝ | 0≤a ∧
  ∃ (P : List ArithmeticMachine.Instruction) (C : ℝ) (N w : ℕ), 1 ≤ N ∧ 0 < w ∧ 0<C ∧
  (∀ n : ℕ, ∀ lo hi : Fin n → Vec d, (∀ i j, lo i j ≤ hi i j) →
    ∃ t : ℕ, ArithmeticMachine.deterministic ⟨.algebraic, .sized w false true, false, false⟩ P n ((n:ℝ)::(rlist lo++rlist hi)) t=some [boxUnionVol lo hi] ∧ (n≥N → (t:ℝ) ≤ C*(n:ℝ)^a))}| ≤ 1/100

def tcs7006 : Prop := ∃ C : ℝ, 1≤C ∧ ∀ n d : ℕ, 1≤d → d≤n → ∀ ε δ : ℝ, 0<ε → ε≤1/3 → 0<δ → δ≤1/3 →
  ∃ m : ℕ, 1≤m ∧ m≤⌈C*(d+Real.log (1/δ))/ε^2⌉₊ ∧
  ∃ μ : MeasureTheory.Measure (Entries m n ℝ), μ Set.univ=1 ∧
  μ.real {A | ∀ j, (Finset.univ.filter (fun r => A r j ≠ 0)).card ≤ ⌈C*Real.log (d/δ)/ε⌉₊}=1 ∧
  ∀ B : Entries n d ℝ, (Function.Injective (fun x : Vec d => fun i => ∑ j, B i j*x j)) →
    μ.real {A | ∀ x : Vec d, let y := fun t => ∑ j, B t j*x j
                            let z := fun t => ∑ j, A t j*y j
                            (1-ε)*lengthE y ≤ lengthE z ∧ lengthE z ≤ (1+ε)*lengthE y} ≥ 1-δ
end
end Atlas500.B
