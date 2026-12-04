import GroupD.GraphTargets
namespace TCS500.Full.D
noncomputable section
open scoped BigOperators Classical
def transcriptEntropy {Ω α : Type} [Fintype Ω] [DecidableEq α] (f : Ω → α) : ℝ :=
  ∑ z ∈ Finset.univ.image f, let p := (countTrue (fun s => f s=z):ℝ)/Fintype.card Ω; -(p*lg p)
def supported {n k} (G : UG n) (cap : Fin n → Fin n → ℚ) (src dst : Fin k → Fin n) (r : Fin k → ℝ) :=
  ∃ (A : Fin k → Nat) (l : Nat) (fromV toV : Fin l → Fin n)
    (symbols : Fin l → Nat) (msg : (i : Fin l) → ((j : Fin k) → Fin (A j)) → Fin (symbols i)),
    (∀ j, 0<A j) ∧ (∀ i, G (fromV i) (toV i)=true ∧ 0<symbols i) ∧
    (∀ i x y, (∀ j, src j=fromV i → x j=y j) →
      (∀ h < i, toV h=fromV i → msg h x=msg h y) → msg i x=msg i y) ∧
    (∀ j x y, (∀ h, src h=dst j → x h=y h) → (∀ i, toV i=dst j → msg i x=msg i y) → x j=y j) ∧
    ∃ b : ℝ, 0<b ∧ (∀ i, b*r i≤lg (A i)) ∧ ∀ u v, G u v=true →
      let history := fun u' v' x => (List.finRange l).filterMap (fun i =>
        if fromV i=u' ∧ toV i=v' then some ((msg i x).val) else none)
      transcriptEntropy (history u v)+transcriptEntropy (history v u) ≤ b*cap u v
def routed {n k} (G : UG n) (cap : Fin n → Fin n → ℚ) (src dst : Fin k → Fin n) (r : Fin k → ℝ) :=
  ∃ flow : Fin k → Fin n → Fin n → ℝ, (∀ i u v, flow i u v = -(flow i v u)) ∧
    (∀ i u, ∑ v, flow i u v = if u=src i then r i else if u=dst i then -r i else 0) ∧
    ∀ u v, (∑ i, |flow i u v|) ≤ if G u v then (cap u v:ℝ) else 0
def liLi := ∀ n ≥ 2, ∀ k ≥ 1, ∀ (G : UG n) (cap : Fin n → Fin n → ℚ) (src dst : Fin k → Fin n),
  AtlasA.simple G → AtlasA.connected G → (∀ u v, G u v=true → 0<cap u v ∧ cap u v=cap v u) →
  (∀ i, src i≠dst i) → ∀ r : Fin k → ℝ, (∀ i, 0≤r i) →
  ((∀ ε : ℝ, 0<ε → ∃ s : Fin k → ℝ, (∀ i, 0≤s i ∧ |s i-r i|<ε) ∧ supported G cap src dst s) ↔ routed G cap src dst r)
end
end TCS500.Full.D
