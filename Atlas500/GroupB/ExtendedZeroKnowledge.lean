import GroupB.ProofSystems

namespace Atlas500.B.Extended
open Atlas500.B
noncomputable section
open scoped BigOperators
open Classical

inductive Event | sent (message : Word) | received (symbol : Option Bool)
def Event.code : Event → Word
 | .sent w => false::w
 | .received none => [true,false]
 | .received (some b) => [true,true,b]

/-- Provers choose their next data bit or the end of this message, based on the
common input and communicated prefix. They never receive a verifier clock, word
width, private auxiliary input or private coin tape. -/
abbrev Prover := Word → List Event → Option Bool → ℝ
def lawful (P : Prover) := ∀ x h, distribution (P x h)
inductive VAction | halt (b : Bool) | ask (q : Word) | readReply
def VAction.code : VAction → Word | .halt b => [false,b] | .ask q => true::true::q | .readReply => [true,false]
structure Ver where
  step : Word → VAction
  B : ℕ
  k : ℕ
def Ver.clock (V : Ver) (x z : Word) := polyBound V.B V.k (x.length+z.length)
def view (x z seed : Word) (h : List Event) (b : Bool) := tuple [x,z,seed,tuple (h.map Event.code),[b]]
def viewRun (V : Ver) (P : Prover) (x z seed : Word) (score : Word → Bool → ℝ) :
    ℕ → List Event → ℝ
 | 0, h => score (view x z seed h false) false
 | t+1, h =>
   match V.step (tuple [x,z,seed,tuple (h.map Event.code)]) with
   | .halt b => score (view x z seed h b) b
   | .ask q => if q.length≤V.clock x z then viewRun V P x z seed score t (h++[.sent q])
                else score (view x z seed h false) false
   | .readReply => ∑ reply : Option Bool, P x h reply*viewRun V P x z seed score t (h++[.received reply])
def expectation (V : Ver) (P : Prover) (x z : Word) (score : Word → Bool → ℝ) :=
  let t := V.clock x z
  dollars t (fun r => viewRun V P x z (List.ofFn r) score t [])
def protocol (V : Ver) (P : Prover) (Y N : Language) (err : ℕ → ℝ) :=
  efficient id VAction.code V.step ∧ lawful P ∧
  (∀ w, Y w → 1-err w.length ≤ expectation V P w [] (fun _ b => indicator (b=true))) ∧
  ∀ w, N w → ∀ C : Prover, lawful C → expectation V C w [] (fun _ b => indicator (b=true))≤err w.length

def zeroKnowledge (perfect : Bool) (Y N : Language) :=
  ∃ (V : Ver) (P : Prover) (err : ℕ → ℝ), negligible err ∧ protocol V P Y N err ∧
  ∀ W : Ver, efficient id VAction.code W.step →
  ∃ (S : Sampler Word (Option Word)) (μ : ℕ → ℝ), fastSampler id (fun o => o.elim [] (fun w => true::w)) S ∧ negligible μ ∧
  ∀ x, Y x → let fail := mean S id x (fun o => indicator (o=none))
    (if perfect then fail≤1/2 else fail=0) ∧ ∀ E : Set Word,
    let p := expectation W P x [] (fun v _ => indicator (v∈E))
    let q := mean S id x (fun o => indicator (∃ w∈E, o=some w))
    if perfect then q=(1-fail)*p else |p-q|≤μ x.length
def pzkSzk : Prop := ∀ Y N, (∀ w, ¬(Y w ∧ N w)) → zeroKnowledge false Y N → zeroKnowledge true Y N

def nonconstantGate : Gate → Bool | .constB _ => false | _ => true
def smallFunction (n : ℕ) (threshold : ℝ) (w : Word) := ∃ c : BC, c.valid ∧ c.inputs=n ∧ c.outputs.length=1 ∧
  ((c.gates.filter nonconstantGate).length:ℝ)≤threshold ∧ w=List.ofFn (fun z : Fin (2^n) =>
    prediction c (fun i : Fin n => z.val.testBit (n-1-i.val)))
def lowComplexity (ε : ℚ) (w : Word) := ∃ n≥1, w.length=2^n ∧ smallFunction n ((w.length:ℝ)^(ε:ℝ)) w
def highComplexity (ε : ℚ) (w : Word) := ∃ n≥1, w.length=2^n ∧ ¬smallFunction n ((w.length:ℝ)^(1-(ε:ℝ))) w
def zkGapMCSP : Prop := ∃ ε : ℚ, 0<ε ∧ ε<1/2 ∧ ∃ (V : Ver) (P : Prover),
  protocol V P (lowComplexity ε) (highComplexity ε) (fun _=>1/3) ∧
  ∀ W : Ver, efficient id VAction.code W.step → ∃ S : Sampler Word Word, fastSampler id id S ∧
  ∀ D : Sampler Word Bool, fastSampler id (fun b => [b]) D → ∀ B k : ℕ, ∃ μ : ℕ → ℝ, negligible μ ∧
  ∀ x z ad : Word, lowComplexity ε x → z.length≤polyBound B k x.length → ad.length≤polyBound B k x.length →
    let test := fun v => mean D id (tuple [x,z,ad,v]) (fun b => indicator (b=true))
    |expectation W P x z (fun v _ => test v)-mean S id (tuple [x,z]) test| ≤ μ x.length
end
end Atlas500.B.Extended
