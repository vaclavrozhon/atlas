import GroupA.Transducers
import Mathlib.Order.ScottContinuity
import Mathlib.Data.ENNReal.Real
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Lebesgue.Basic

namespace AtlasA
def compNat (f : Nat → Nat) := ∃ F, Computed F ∧ ∀ n, F (bin n)=bin (f n)
abbrev RelStruct (s : List Nat) (n : Nat) := (i : Fin s.length) → (Fin s[i] → Fin n) → Bool
def allTuples (n : Nat) : Nat → List (List (Fin n))
  | 0 => [[]] | k+1 => (List.finRange n).flatMap fun i => (allTuples n k).map (i::·)
def structCode {s n} (A : RelStruct s n) := unaryNat n ++ (List.ofFn fun i : Fin s.length =>
  (allTuples n s[i]).map fun xs => if h : xs.length=s[i] then A i (fun j => xs[j.val]'(by omega)) else false).flatten
def relIso {s n} (A B : RelStruct s n) := ∃ f : Equiv.Perm (Fin n), ∀ i v, A i v=B i (fun j => f (v j))
def invariant (s : List Nat) (L : Lang) := ∀ (n : Nat) (A B : RelStruct s n), 0<n → relIso A B → (L (structCode A) ↔ L (structCode B))
/-- The fixed evaluator specializes on the sentence. A computable clock supplies its size-dependent polynomial. -/
def TCS7195 := ∃ (syntaxOK : Lang) (meaning : List Nat → Bits → Lang) (M : TM) (clock : Bits → Bits),
  Recursive syntaxOK ∧ Deterministic M ∧ Computed clock ∧ ∀ s : List Nat, (∀ k ∈ s, 0<k) →
  (∀ φ, syntaxOK (pair (natListCode s) φ) → invariant s (meaning s φ) ∧
    ∃ c d : Nat, clock (pair (natListCode s) φ)=pair (bin c) (bin d) ∧
    ∀ (n : Nat) (A : RelStruct s n), 0<n → ∃ r, M.exec (tuple [natListCode s,φ,structCode A]) (fun _=>false)
      (poly c d (structCode A).length) (initial M)=some r ∧ (r.yes=true ↔ meaning s φ (structCode A))) ∧
  ∀ L, P L → invariant s L → ∃ φ, syntaxOK (pair (natListCode s) φ) ∧
    ∀ (n : Nat) (A : RelStruct s n), 0<n → (meaning s φ (structCode A) ↔ L (structCode A))

def queryOK (expanded : Bool) (a : RAtom) := match a with
  | .eq .. => True | .rel 0 xs => xs.length=2 | .rel (_+1) xs => expanded=true ∧ xs.length=1
/-- The six three-bit prefix tags and the U(i) fields of the card.
Ill-formed atoms never occur in the quantified well-scoped query syntax. -/
def qcode : Fml RAtom → Bits
  | .atom (.eq i j) => [false,false,false] ++ ucode i ++ ucode j
  | .atom (.rel 0 [i,j]) => [false,false,true] ++ ucode i ++ ucode j
  | .neg p => [false,true,false] ++ qcode p
  | .both p q => [false,true,true] ++ qcode p ++ qcode q
  | .ex i p => [true,false,false] ++ ucode i ++ qcode p
  | .atom (.rel (j+1) [i]) => [true,false,true] ++ ucode j ++ ucode i
  | .atom (.rel _ _) => [true,true,true]
def upperGraphCode {n} (g : Graph n) := ucode n ++ (List.finRange n).flatMap fun i =>
  ((List.finRange n).filter (i<·)).map (g i)
def graphTruth {n} (g : Graph n) (colors : Nat → Fin n → Prop) : Fml RAtom → (Nat → Option (Fin n)) → Prop
  | .atom (.eq i j),v => ∃ a, v i=some a ∧ v j=some a
  | .atom (.rel 0 [i,j]),v => ∃ a b, v i=some a ∧ v j=some b ∧ g a b=true
  | .atom (.rel (k+1) [i]),v => ∃ a, v i=some a ∧ colors k a
  | .atom _,_ => False | .neg p,v => ¬graphTruth g colors p v
  | .both p q,v => graphTruth g colors p v ∧ graphTruth g colors q v
  | .ex i p,v => ∃ a, graphTruth g colors p (Function.update v i (some a))
abbrev PSVertex (k : Nat) := Fin k ⊕ Finset (Fin k)
def psEdge {k} : PSVertex k → PSVertex k → Prop | .inl i,.inr S | .inr S,.inl i => i ∈ S | _,_ => False
def transduces {n} (g : Graph n) (p : Fml RAtom) (k : Nat) :=
  ∃ (h : Nat → Fin n → Prop) (f : PSVertex k → Fin n), Function.Injective f ∧ ∀ i j,
    let arc:=fun u v => graphTruth g h p (fun l => if l=0 then some (f u) else if l=1 then some (f v) else none)
    psEdge i j ↔ i≠j ∧ (arc i j ∨ arc j i)
def TCS6678 := ∀ C : (n : Nat) → Graph n → Prop,
  (∀ n g, C n g → simple g) → (∀ n m g h, C m h → (∃ e, induced e g h) → C n g) →
  (∃ b : Nat→Nat, compNat b ∧ (∀ i, 1≤b i) ∧ ∀ (p : Fml RAtom), p.scoped RAtom.vars [0,1] →
    p.all (queryOK true) (fun _=>True) → ∀ n g, C n g → ¬transduces g p (b (qcode p).length)) →
  ∃ (M : TM) (f : Nat → Nat) (d : Nat), Deterministic M ∧ compNat f ∧ (∀ i, 1≤f i) ∧
    (∀ x, ∃ t r, M.exec x (fun _=>false) t (initial M)=some r) ∧
    ∀ (n : Nat) (g : Graph n) (p : Fml RAtom), C n g → p.scoped RAtom.vars [] → p.all (queryOK false) (fun _=>True) →
    ∃ r, M.exec (upperGraphCode g ++ qcode p) (fun _=>false) (f (qcode p).length*(n+1)^d) (initial M)=some r ∧
      (r.yes=true ↔ graphTruth g (fun _ _=>False) p (fun _=>none))

def Dcpo (X : Type) [PartialOrder X] := ∀ S : Set X, S.Nonempty → DirectedOn (·≤·) S → ∃ s, IsLUB S s
def scOpen {X : Type} [PartialOrder X] (U : Set X) := IsUpperSet U ∧
  ∀ S : Set X, S.Nonempty → DirectedOn (·≤·) S → ∀ x ∈ U, IsLUB S x → ∃ y ∈ S, y ∈ U
def valuation {X : Type} [PartialOrder X] (μ : Set X → ENNReal) := μ ∅=0 ∧ μ Set.univ≤1 ∧
  (∀ U V, scOpen U → scOpen V → U⊆V → μ U≤μ V) ∧
  (∀ U V, scOpen U → scOpen V → μ U+μ V=μ (U∪V)+μ (U∩V)) ∧
  ∀ S : Set (Set X), S.Nonempty → DirectedOn (·⊆·) S → (∀ U ∈ S, scOpen U) → μ (⋃₀ S)=sSup (μ '' S)
theorem strictLevelsOpen {X : Type} [PartialOrder X] {f : X → ENNReal}
    (hf : ScottContinuous f) (t : ENNReal) : scOpen {x | t < f x} := by
  constructor
  · intro x y hxy hx
    exact lt_of_lt_of_le hx (hf.monotone hxy)
  · intro S hS hd x hx hsup
    change t < f x at hx
    by_contra hn
    apply (not_le_of_gt hx)
    apply (hf hS hd hsup).2
    rintro _ ⟨y,hy,rfl⟩
    exact le_of_not_gt (fun h => hn ⟨y,hy,h⟩)

/-- Canonical extension from Scott opens. Values a total Lean function happens
to assign to nonopens cannot influence the integral. -/
noncomputable def openValue {X : Type} [PartialOrder X] (μ : Set X → ENNReal) (S : Set X) :=
  sSup {r | ∃ U : Set X, scOpen U ∧ U ⊆ S ∧ r=μ U}
theorem openValue_eq {X : Type} [PartialOrder X] {μ : Set X → ENNReal}
    (hμ : valuation μ) {S : Set X} (hs : scOpen S) : openValue μ S=μ S := by
  apply le_antisymm
  · apply sSup_le
    rintro _ ⟨U, hu, sub, rfl⟩
    exact hμ.2.2.1 U S hu hs sub
  · exact le_sSup ⟨S,hs,fun _ hv => hv,rfl⟩
/-- The layer-cake integral from the statement, using Lebesgue measure on
the positive real threshold axis; the singleton at zero has zero measure. -/
noncomputable def choquet {X : Type} [PartialOrder X] (μ : Set X → ENNReal) (h : X → ENNReal) : ENNReal :=
  MeasureTheory.lintegral (MeasureTheory.volume.restrict (Set.Ioi (0 : ℝ)))
    (fun t : ℝ => openValue μ {x | ENNReal.ofReal t < h x})
/-- On its stated domain this is exactly the integral of the valuation's
own open-level values, regardless of the encoding of nonopen subsets. -/
theorem choquet_layerCake {X : Type} [PartialOrder X] {μ : Set X → ENNReal}
    (hμ : valuation μ) {h : X → ENNReal} (hh : ScottContinuous h) :
    choquet μ h=MeasureTheory.lintegral (MeasureTheory.volume.restrict (Set.Ioi (0 : ℝ)))
      (fun t : ℝ => μ {x | ENNReal.ofReal t < h x}) := by
  unfold choquet
  congr 1
  funext t
  exact openValue_eq hμ (strictLevelsOpen hh _)

def TCS7428 := ∀ (X Y : Type) [PartialOrder X] [PartialOrder Y], Dcpo X → Dcpo Y →
  ∀ (μ : Set X → ENNReal) (ν : Set Y → ENNReal), valuation μ → valuation ν → ∀ f : X×Y → ENNReal,
  ScottContinuous f → choquet μ (fun x => choquet ν (fun y => f (x,y)))=choquet ν (fun y => choquet μ (fun x => f (x,y)))

inductive Lam | var (n : Nat) | app (u v : Lam) | abs (u : Lam)
def Lam.lift (k : Nat) : Lam → Lam
  | .var i => .var (if k ≤ i then i+1 else i) | .app u v => .app (u.lift k) (v.lift k) | .abs u => .abs (u.lift (k+1))
def Lam.subst (k : Nat) (v : Lam) : Lam → Lam
  | .var i => if i=k then v else .var (if k < i then i-1 else i)
  | .app p q => .app (Lam.subst k v p) (Lam.subst k v q) | .abs u => .abs (Lam.subst (k+1) (v.lift 0) u)
inductive Beta : Lam → Lam → Prop where
  | contract (u v) : Beta (.app (.abs u) v) (Lam.subst 0 v u)
  | appL {u v} (w) : Beta u v → Beta (.app u w) (.app v w)
  | appR {u v} (w) : Beta u v → Beta (.app w u) (.app w v)
  | abs {u v} : Beta u v → Beta (.abs u) (.abs v)
abbrev SMap (D : Type) [PartialOrder D] := {f : D → D // ScottContinuous f}
def TCS6570 := ∃ (D : Type) (ord : PartialOrder D), @Dcpo D ord ∧ (∃ b : D, ∀ x, b≤x) ∧
  ∃ (F : D → SMap D) (L : SMap D → D) (interp : (Nat → D) → Lam → D), ScottContinuous F ∧ ScottContinuous L ∧
  (∀ f, F (L f)=f) ∧ (∀ v i, interp v (.var i)=v i) ∧ (∀ v u w, interp v (.app u w)=(F (interp v u)).val (interp v w)) ∧
  (∀ v u, ∃ fn : SMap D, (∀ x, fn.val x=interp (fun i => i.casesOn x v) u) ∧ interp v (.abs u)=L fn) ∧
  ∀ u w, (∀ v, interp v u=interp v w) ↔ Relation.EqvGen Beta u w
end AtlasA
