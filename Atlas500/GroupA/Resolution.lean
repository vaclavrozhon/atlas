import GroupA.Pomsets

namespace AtlasA.CDCL
abbrev Lit := Nat × Bool
abbrev Clause := Finset Lit
abbrev DB := Finset Clause
def litC (l : Lit) := codeNat l.1++[l.2]
noncomputable def clauseC (c : Clause) := tuple ((c.toList.map litC).mergeSort)
noncomputable def dbC (D : DB) := tuple ((D.toList.map clauseC).mergeSort)
def resolvent (A B : Clause) (l : Lit) := A.erase l ∪ B.erase (l.1,!l.2)
inductive ResLine | given (c : Clause) | resolve (i j : Nat) (l : Lit) (c : Clause)
def ResLine.clause : ResLine → Clause | .given c | .resolve _ _ _ c => c
noncomputable def ResLine.code : ResLine → Bits | .given c => false::clauseC c | .resolve i j l c => true::(codeNat i++codeNat j++litC l++clauseC c)
def refutes (F : DB) (π : List ResLine) := ∃ final, π.getLast?=some final ∧ final.clause=∅ ∧
  ∀ h : Fin π.length, match π[h] with
    | .given c => c ∈ F
    | .resolve i j l c => i<h.val ∧ j<h.val ∧ ∃ A B, π[i]?=some A ∧ π[j]?=some B ∧
      l ∈ A.clause ∧ (l.1,!l.2) ∈ B.clause ∧ c=resolvent A.clause B.clause l
structure Entry where
  lit : Lit
  reason : Option Clause
abbrev Trail := List Entry
def free (h : Trail) (v : Nat) := ∀ e ∈ h, e.lit.1≠v
def falseLit (h : Trail) (l : Lit) := ∃ e ∈ h, e.lit=(l.1,!l.2)
def conflict (h : Trail) (C : Clause) := ∀ l ∈ C, falseLit h l
def unit (h : Trail) (C : Clause) (l : Lit) := l ∈ C ∧ free h l.1 ∧ ∀ other ∈ C, other≠l → falseLit h other
def level (h : Trail) := h.countP fun e => e.reason.isNone
def levelOf (h : Trail) (l : Lit) := level (h.take ((h.findIdx fun e => e.lit.1=l.1)+1))
def trimmed (h : Trail) (k : Nat) := h.takeWhile fun e => levelOf h e.lit≤k
structure AnalysisLine where
  pivot : Lit
  reason : Clause
  result : Clause
noncomputable def AnalysisLine.code (t : AnalysisLine) := litC t.pivot++pair (clauseC t.reason) (clauseC t.result)
def analysis (h : Trail) (C : Clause) : List AnalysisLine → Clause → Prop
  | [],D => D=C
  | s::ss,D => s.pivot ∈ C ∧ (s.pivot.1,!s.pivot.2) ∈ s.reason ∧
    (∃ e ∈ h, e.lit=(s.pivot.1,!s.pivot.2) ∧ e.reason=some s.reason) ∧
    s.result=resolvent C s.reason s.pivot ∧ conflict h s.result ∧ analysis h s.result ss D
inductive Action | prop (R : Clause) (l : Lit) | decision (drop : DB) (l : Lit)
                 | clash (K : Clause) (steps : List AnalysisLine) (C R : Clause) (l : Lit)
noncomputable def Action.code : Action → Bits
  | .prop R l => codeNat 0++pair (clauseC R) (litC l)
  | .decision D l => codeNat 1++pair (dbC D) (litC l)
  | .clash K ss C R l => codeNat 2++tuple [clauseC K,tuple (ss.map AnalysisLine.code),clauseC C,clauseC R,litC l]
def legal (F D : DB) (h : Trail) : List Action → Prop
  | [] => level h=0 ∧ ∃ c ∈ D, conflict h c
  | .prop R l::ss => (∀ c ∈ D, ¬conflict h c) ∧ R ∈ D ∧ unit h R l ∧ legal F D (h++[⟨l,some R⟩]) ss
  | .decision drop l::ss =>
    (∀ c ∈ D, ¬conflict h c ∧ ¬∃ v, unit h c v) ∧ free h l.1 ∧
    (∃ c ∈ F, ∃ t ∈ c, t.1=l.1) ∧ drop⊆D ∧ Disjoint drop F ∧
    (∀ e ∈ h, ∀ R, e.reason=some R → R ∉ drop) ∧ legal F (D\drop) (h++[⟨l,none⟩]) ss
  | .clash K steps C R l::ss =>
    K ∈ D ∧ conflict h K ∧ level h>0 ∧ (steps.map fun s => s.pivot.1).Nodup ∧ analysis h K steps C ∧
    ∃! top : Lit, top ∈ C ∧ levelOf h top=level h ∧
      (∀ v ∈ C, levelOf h v=level h → v=top) ∧
      let jump := ((C.erase top).toList.map (levelOf h)).foldl max 0
      let h' := trimmed h jump; let D' := insert C D
      R ∈ D' ∧ unit h' R l ∧ legal F D' (h'++[⟨l,some R⟩]) ss
def TCS7239 := ∃ f, FP f ∧ ∀ (F : DB) (π : List ResLine), (∀ c ∈ F, ∀ l ∈ c, 0<l.1) → refutes F π →
  ∃ ss, legal F F [] ss ∧ f (pair (dbC F) (tuple (π.map ResLine.code)))=tuple (ss.map Action.code)
end AtlasA.CDCL
