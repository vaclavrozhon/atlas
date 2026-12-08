import GroupA.Shared

namespace AtlasA
structure OmegaAut (a n : Nat) where
  start : Fin n
  trans : Fin n → Fin a → Fin n → Bool
  total : ∀ i l, ∃ j, trans i l j=true
  pri : Fin n → Fin a → Fin n → Nat
def OmegaAut.code {a n} (A : OmegaAut a n) := [a,n,A.start.val].flatMap codeNat ++
  (List.ofFn fun i => (List.ofFn fun l => (List.ofFn fun j => if A.trans i l j then true::codeNat (A.pri i l j) else [false]).flatten).flatten).flatten
def OmegaAut.accept {a n} (A : OmegaAut a n) (büchi : Bool) (w : Nat → Fin a) (p : Nat → Fin n) :=
  p 0=A.start ∧ (∀ i, A.trans (p i) (w i) (p (i+1))=true) ∧
  let inf := fun d => ∀ t : Nat, ∃ i ≥ t, A.pri (p i) (w i) (p (i+1))=d
  if büchi then inf 1 else ∃ d, d%2=0 ∧ inf d ∧ ∀ e, inf e → e≤d
def OmegaAut.GFG {a n} (A : OmegaAut a n) := ∃ strat : List (Fin a) → Fin n,
  strat []=A.start ∧ (∀ x l, A.trans (strat x) l (strat (x++[l]))=true) ∧
  ∀ w, (∃ p, A.accept false w p) → A.accept false w (fun t => strat ((List.range t).map w))
structure MDP (a s u : Nat) where
  start : Fin s
  enabled : Fin s → Fin u → Bool
  total : ∀ i, ∃ j, enabled i j=true
  emit : Fin s → Fin u → Fin a
  kernel : Fin s → Fin u → Fin s → ENNReal
  prob : ∀ i j, enabled i j=true → ∑ k, kernel i j k=1
/-- Outer probability from countable covers by finite-prefix cylinders. On the
omega-regular events here this agrees with their path measure. -/
noncomputable def cylinderProb {α : Type} (mass : List α → ENNReal) (event : (Nat → α) → Prop) :=
  sInf {v : ENNReal | ∃ cover : Nat → Option (List α),
    (∀ w, event w → ∃ i xs, cover i=some xs ∧ ∀ k : Fin xs.length, xs[k]=w k.val) ∧
    v=∑' i : Nat, (cover i).elim 0 mass}
abbrev Obs (s u : Nat) := Fin u × Fin s
def semanticAt {a s u} (M : MDP a s u) (h : List (Obs s u)) := h.getLast?.elim M.start Prod.snd
def labelPath {a s u} (M : MDP a s u) (w : Nat → Obs s u) (t : Nat) :=
  M.emit (semanticAt M ((List.range t).map w)) (w t).1
def semPolicy {a s u} (M : MDP a s u) (π : List (Obs s u) → Fin u → ENNReal) :=
  ∀ h, (∑ j, π h j)=1 ∧ ∀ j, M.enabled (semanticAt M h) j=false → π h j=0
noncomputable def pathMass {α} (step : List α → α → ENNReal) (x : List α) := ∏ i : Fin x.length, step (x.take i.val) x[i]
noncomputable def semValue {a s u n} (M : MDP a s u) (A : OmegaAut a n) := sSup {v : ENNReal |
  ∃ π : List (Obs s u) → Fin u → ENNReal, semPolicy M π ∧ v=cylinderProb
    (pathMass fun h e => π h e.1 * M.kernel (semanticAt M h) e.1 e.2)
    (fun w => ∃ p, A.accept true (labelPath M w) p)}
abbrev ProductObs (s u n : Nat) := (Fin u × Fin n) × Fin s
noncomputable def synValue {a s u n} (M : MDP a s u) (A : OmegaAut a n) :=
  let project := fun (e : ProductObs s u n) => (e.1.1,e.2)
  let curr := fun (h : List (ProductObs s u n)) => semanticAt M (h.map project)
  let aut := fun (h : List (ProductObs s u n)) => h.getLast?.elim A.start (fun e=>e.1.2)
  sSup {v : ENNReal | ∃ π : List (ProductObs s u n) → Fin u × Fin n → ENNReal,
    (∀ h, (∑ j, π h j)=1 ∧ ∀ j, (M.enabled (curr h) j.1=false ∨ A.trans (aut h) (M.emit (curr h) j.1) j.2=false) → π h j=0) ∧
    v=cylinderProb (pathMass fun h e => π h e.1 * M.kernel (curr h) e.1.1 e.2)
      (fun w => A.accept true (labelPath M (fun t => project (w t))) (fun t => aut ((List.range t).map w)))}
def completeFor (C : Lang → Prop) (L : Lang) := C L ∧ ∀ X, C X → Reduction X L
def parityRecognition : Lang := fun x => ∃ (a n : Nat) (A : OmegaAut a n), 0<a ∧ x=A.code ∧ A.GFG
def buchiRecognition : Lang := fun x => ∃ (a n : Nat) (A : OmegaAut a n), 0<a ∧ x=A.code ∧
  (∀ i l j, A.trans i l j=true → A.pri i l j≤1) ∧ ∀ (s u : Nat) (M : MDP a s u), semValue M A=synValue M A
/-- Original two-language answer criterion for the earlier edition. -/
def TCS5651 (parityClass büchiClass : Lang → Prop) :=
  completeFor parityClass parityRecognition ∧ completeFor büchiClass buchiRecognition

/-- The submitted class must contain Büchi good-for-MDP recognition, and
every language in the class must reduce to recognition in polynomial time. -/
def goodForMDPRecognitionClass (büchiClass : Lang → Prop) : Prop :=
  completeFor büchiClass buchiRecognition

/-- Does one halting deterministic machine recognize good-for-MDP Büchi automata
using polynomially many work-tape cells in the bit length of the input? -/
def goodForMDPInPSpace : Prop := PSpace buchiRecognition
end AtlasA
