import GroupB.Numerical
import Mathlib.Topology.Compactification.OnePoint.Basic
import Mathlib.Topology.Homeomorph.Defs

namespace Atlas500.B.KnotDiagrams
noncomputable section
open Classical

abbrev Dart (n : Nat) := Fin n × Fin 4
def opposite {n} (h : Dart n) : Dart n := (h.1, ⟨(h.2.val+2)%4, by omega⟩)
structure Diagram (n : Nat) where
  partner : Dart n → Dart n
  verticalOver : Fin n → Bool
  outer : Dart n

def oneComponent {n} (D : Diagram n) := (∀ h, D.partner (D.partner h) = h ∧ D.partner h ≠ h) ∧
  ∀ h k, Relation.ReflTransGen (fun a b => D.partner a=b ∨ opposite a=b) h k

/-- Port numbers are the given cyclic order at each crossing. Each pair is written
twice, once at each endpoint. The designated outer face is named by a boundary dart. -/
def code {n} (D : Diagram n) : Word :=
  let dart := fun (h : Dart n) => tuple [encNat h.1.val,encNat h.2.val]
  true :: tuple [encNat n, (List.finRange n).flatMap (fun v =>
    (List.finRange 4).flatMap fun i => dart (D.partner (v,i))),
    List.ofFn D.verticalOver, dart D.outer]

def proj (x : Vec 3) : Vec 2 := fun i => x i.castSucc
def axis (i : Fin 4) : Vec 2 := fun j =>
  if j.val=0 then (if i.val=0 then 1 else if i.val=2 then -1 else 0)
  else (if i.val=1 then 1 else if i.val=3 then -1 else 0)

/-- A computationally unbounded geometric realization defines the correct answer.
Only the finite rotation system, pairings, overcrossings and face enter the machine. -/
structure Drawing {n} (D : Diagram n) where
  vertex : Fin n → Vec 2
  path : Dart n → ℝ → Vec 3
  embeddedVertices : Function.Injective vertex
  reversePath : ∀ h t, t∈Set.Icc (0:ℝ) 1 → path (D.partner h) t=path h (1-t)
  endpoints : ∀ h, proj (path h 0)=vertex h.1 ∧
    (path h 0) 2 = (if (decide (h.2.val%2=1))=D.verticalOver h.1 then 1 else 0)
  segments : ∀ h, ∃ m : Nat, 0<m ∧ ∀ i : Fin m, ∀ t : ℝ, t∈Set.Icc (0:ℝ) 1 →
    path h ((i.val+t)/m) = (1-t) • path h (i.val/(m:ℝ)) + t • path h ((i.val+1:ℝ)/m)
  ports : ∀ h, ∃ r : ℝ, 0<r ∧ ∀ t : ℝ, 0<t → t<r → t<1 →
    ∃ s : ℝ, 0<s ∧ proj (path h t)=vertex h.1+s • axis h.2
  noInteriorVertex : ∀ h t, t∈Set.Ioo (0:ℝ) 1 → ∀ v, proj (path h t) ≠ vertex v
  disjointEdges : ∀ h k s t, s∈Set.Ioo (0:ℝ) 1 → t∈Set.Ioo (0:ℝ) 1 →
    proj (path h s)=proj (path k t) → (h=k ∧ s=t) ∨ (k=D.partner h ∧ s=1-t)

def image {n} {D : Diagram n} (G : Drawing D) : Set (Vec 3) :=
  {x | ∃ h t, t∈Set.Icc (0:ℝ) 1 ∧ x=G.path h t}

/-- The dart names the sector immediately counterclockwise from its initial port. -/
def isOuter {n} {D : Diagram n} (G : Drawing D) : Prop :=
  let h := D.outer
  let next : Fin 4 := ⟨(h.2.val+1)%4, by omega⟩
  let complement := (proj '' image G)ᶜ
  ∃ δ : ℝ, 0 < δ ∧ ∀ t : ℝ, 0 < t → t < δ →
    let p := G.vertex h.1 + t • (axis h.2 + axis next)
    p ∈ complement ∧ ∀ R : ℝ, ∃ y ∈ connectedComponentIn complement p, R < lengthE y

/-- The ambient space is the one-point compactification of three-space. The
isotopy is free to move infinity, just as in the formulation using S³. -/
def sphereIsotopy (K L : Set (Vec 3)) : Prop :=
  let X := OnePoint (Vec 3)
  ∃ H : Set.Icc (0:ℝ) 1 → X → X, Continuous (Function.uncurry H) ∧
    (∀ t, ∃ e : X ≃ₜ X, ∀ p, H t p = e p) ∧ (∀ p, H ⟨0,by norm_num⟩ p = p) ∧
    H ⟨1,by norm_num⟩ '' ((fun z : Vec 3 => (z : OnePoint (Vec 3))) '' K) =
      ((fun z : Vec 3 => (z : OnePoint (Vec 3))) '' L)

/-- A crossing-free code and the combinatorial encoding of each nonempty diagram.
On the sphere the chosen face changes the planar chart and preserves knot type. -/
def unknotInP : Prop := ∃ (M : TM) (C k : Nat), 0<C ∧ 0<k ∧
  det M [false] (polyBound C k 1)=some [true] ∧
  ∀ n, 0<n → ∀ D : Diagram n, oneComponent D → ∀ G : Drawing D, isOuter G →
    let w := code D
    ∃ b : Bool, det M w (polyBound C k w.length)=some [b] ∧
      (b=true ↔ sphereIsotopy (image G) {x | x 2=0 ∧ x 0^2+x 1^2=1})

end
end Atlas500.B.KnotDiagrams
