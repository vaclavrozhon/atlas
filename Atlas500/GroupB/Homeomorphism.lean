import GroupB.Models
import Mathlib.Topology.Constructions
import Mathlib.Topology.Homeomorph.Defs
import Mathlib.Logic.Relation

namespace Atlas500.B
namespace ThreeManifold

abbrev FaceSlot (t : ℕ) := Fin t × Fin 4

/-- A triangular face is indexed by its missing vertex. The remaining vertices
are ordered by their original labels, giving three indices in each face. -/
def facePerm : Fin 6 → Equiv.Perm (Fin 3)
  | 0 => Equiv.refl _
  | 1 => Equiv.swap 1 2
  | 2 => Equiv.swap 0 1
  | 3 => Equiv.swap 0 2
  | 4 => (Equiv.swap 0 1).trans (Equiv.swap 1 2)
  | 5 => (Equiv.swap 1 2).trans (Equiv.swap 0 1)

structure Attachment (t : ℕ) where
  partner : FaceSlot t
  permutation : Fin 6

structure Triangulation where
  count : ℕ
  pairing : FaceSlot count → Option (Attachment count)

def Reciprocal (T : Triangulation) : Prop :=
  ∀ s a, T.pairing s = some a → a.partner ≠ s ∧
    ∃ b, T.pairing a.partner = some b ∧ b.partner = s ∧
      facePerm b.permutation = (facePerm a.permutation).symm

abbrev Tetrahedron := {x : Fin 4 → ℝ // (∀ i, 0 ≤ x i) ∧ ∑ i, x i = 1}

/-- The affine face map in barycentric coordinates. The missing coordinate is
zero and the affine gluing sends each of the other three coordinates to its mate. -/
def Glues (T : Triangulation) (x y : Fin T.count × Tetrahedron) : Prop :=
  ∃ f a, T.pairing (x.1, f) = some a ∧ y.1 = a.partner.1 ∧
    x.2.val f = 0 ∧ y.2.val a.partner.2 = 0 ∧
    ∀ i : Fin 3, x.2.val (f.succAbove i) =
      y.2.val (a.partner.2.succAbove (facePerm a.permutation i))

/-- Finite disjoint union of copies of the standard tetrahedron, glued along
the indicated face maps. The topology on the quotient is the quotient topology. -/
abbrev Realization (T : Triangulation) := Quotient (Relation.EqvGen.setoid (Glues T))

abbrev ThreeSpace := Fin 3 → ℝ
abbrev HalfSpace := {x : ThreeSpace // 0 ≤ x 2}

def HasChartAt {X : Type} [TopologicalSpace X] (x : X) (E : Type)
    [TopologicalSpace E] : Prop :=
  ∃ (U : Set X) (V : Set E), IsOpen U ∧ x ∈ U ∧ IsOpen V ∧ Nonempty (U ≃ₜ V)

def Promised (T : Triangulation) : Prop :=
  0 < T.count ∧ Reciprocal T ∧ CompactSpace (Realization T) ∧
    ConnectedSpace (Realization T) ∧ T2Space (Realization T) ∧
    SecondCountableTopology (Realization T) ∧
    ∀ x : Realization T, HasChartAt x ThreeSpace ∨ HasChartAt x HalfSpace

def fixedBits (width value : ℕ) : Word :=
  (List.range width).reverse.map value.testBit

/-- Unary tetrahedron count and its delimiter, then all 4t slots in label
order. A paired slot stores its partner tetrahedron, face and permutation.
For positive t, log2(t) + 1 is ceil(log2(t+1)). -/
def encode (T : Triangulation) : Word :=
  let slot := fun s => match T.pairing s with
    | none => [false]
    | some a => [true] ++ fixedBits (T.count.log2 + 1) a.partner.1.val ++
        fixedBits 2 a.partner.2.val ++ fixedBits 3 a.permutation.val
  unary T.count ++ [false] ++
    (List.ofFn fun i : Fin T.count => (List.ofFn fun f : Fin 4 => slot (i,f)).flatten).flatten

end ThreeManifold
open ThreeManifold

/-- Polynomial certificates for homeomorphism on the promised input pairs.
The single verifier halts on every bit string. A homeomorphic pair has a short
accepting witness and every accepted witness on a promised pair is sound. -/
def tcs0427 : Prop :=
  ∃ (V : TM) (timeFactor timeDegree certFactor certDegree : ℕ),
    let run := fun bits : Word => det V bits (polyBound timeFactor timeDegree bits.length)
    (∀ bits, ∃ b : Bool, run bits = some [b]) ∧
    ∀ T U : Triangulation, Promised T → Promised U →
      let input := encode T ++ encode U
      let accepts := fun w : Word => run (tuple [input, w]) = some [true]
      let homeomorphic := Nonempty (Realization T ≃ₜ Realization U)
      (homeomorphic → ∃ w : Word, w.length ≤ polyBound certFactor certDegree input.length ∧ accepts w) ∧
      (∀ w : Word, accepts w → homeomorphic)

end Atlas500.B
