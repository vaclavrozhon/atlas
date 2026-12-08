import GroupD.GraphTargets
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.Data.ZMod.Basic
namespace TCS500.Full.D
open scoped BigOperators Classical
noncomputable section
def dense {R : Type} [Semiring R] (cs : List R) : Polynomial R :=
  (cs.zipIdx.map (fun p => Polynomial.monomial p.2 p.1)).sum
def fieldFactor := ∃ (M : Machine) (K d : Nat), 1 ≤ K ∧ 1 ≤ d ∧ ∀ (p e : Nat), Nat.Prime p → 0<e →
  ∀ hc : List (Fin p), hc.length=e+1 →
  let h := dense (hc.map (fun a => (a.val : ZMod p)))
  h.Monic → h.natDegree=e → Irreducible h →
  let val := fun (a : Fin e → Fin p) => AdjoinRoot.mk h (dense (List.ofFn (fun i => ((a i).val:ZMod p))))
  let enc := fun (a : Fin e → Fin p) => (List.ofFn (fun i => binWidth (AtlasA.RAM.clog p) (a i).val)).flatten
  ∀ (n : Nat) (cs : List (Fin e → Fin p)), 0<n → cs.length=n+1 →
  let f := dense (cs.map val)
  f.natDegree=n →
  let x := code p++code e++code n++hc.flatMap (fun a => binWidth (AtlasA.RAM.clog p) a.val)++cs.flatMap enc
  ∃ (u : Fin e → Fin p) (fs : List (List (Fin e → Fin p) × Nat)),
    val u ≠ 0 ∧ (fs.map (fun g => dense (g.1.map val))).Nodup ∧
    (∀ g ∈ fs, let G := dense (g.1.map val)
               0<g.2 ∧ g.1.length=G.natDegree+1 ∧ 0<G.natDegree ∧ G.Monic ∧ Irreducible G) ∧
    f=Polynomial.C (val u)*(fs.map (fun g => (dense (g.1.map val))^g.2)).prod ∧
    detRun M x (K*(n+AtlasA.RAM.clog (p^e)+1)^d)=some (true,enc u++seqCode (fun g => seqCode enc g.1 ++ code g.2) fs)
end
end TCS500.Full.D
