import GroupB.Adaptive

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
/-- The prover sees the public input and the message history including the fresh challenge.
Replies of the indicated width are probability masses on explicitly finite strings. -/
abbrev InteractiveP := Word → List Word → (k : ℕ) → Cube k → ℝ
def properP (P : InteractiveP) := ∀ w h k, distribution (P w h k)
structure Verifier where
  step : Party
  accept : Party
  bits : ℕ → ℕ
  width : ℕ → ℕ
  rounds : ℕ → ℕ
def Verifier.valid (V : Verifier) := FP V.step ∧ FP V.accept ∧ efficient unary unary V.bits ∧
  efficient unary unary V.width ∧ efficient unary unary V.rounds
def interact (V : Verifier) (P : InteractiveP) (pub aux seed : Word) (f : Word → Bool → ℝ) : ℕ → List Word → ℝ
 | 0, h =>
   let accept := V.accept (tuple [pub,aux,seed,tuple h])=[true]
   f (tuple [pub,aux,seed,tuple h,[decide accept]]) (decide accept)
 | t+1, h =>
   let w := V.width (pub.length+aux.length)
   let q := (V.step (tuple [pub,aux,seed,tuple h])).take w
   let h' := h++[q]
   ∑ a : Cube w, P pub h' w a * interact V P pub aux seed f t (h'++[List.ofFn a])
def proofExp (V : Verifier) (P : InteractiveP) (w aux : Word) (f : Word → Bool → ℝ) :=
  dollars (V.bits (w.length+aux.length)) (fun r => interact V P w aux (List.ofFn r) f (V.rounds (w.length+aux.length)) [])
def proveLanguage (V : Verifier) (P : InteractiveP) (Y N : Language) (err : ℕ → ℝ) :=
  V.valid ∧ properP P ∧ (∀ w, Y w → 1-err w.length ≤ proofExp V P w [] (fun _ b => indicator (b=true))) ∧
  ∀ w, N w → ∀ C : InteractiveP, properP C → proofExp V C w [] (fun _ b => indicator (b=true))≤err w.length

def zkClass (perfect : Bool) (Y N : Language) := ∃ (V : Verifier) (P : InteractiveP) (err : ℕ → ℝ),
  negligible err ∧ proveLanguage V P Y N err ∧ ∀ W : Verifier, W.valid →
  ∃ (S : Sampler Word (Option Word)) (μ : ℕ → ℝ), fastSampler id (fun o => o.elim [] (fun v => true::v)) S ∧ negligible μ ∧
  ∀ x, Y x → let fail := mean S id x (fun o => indicator (o=none))
    (if perfect then fail≤1/2 else fail=0) ∧ ∀ E : Set Word,
    let p := proofExp W P x [] (fun v _ => indicator (v∈E))
    let q := mean S id x (fun o => indicator (∃ w∈E, o=some w))
    if perfect then q=(1-fail)*p else |p-q|≤μ x.length
def tcs7225 : Prop := ∀ Y N, (∀ w, ¬(Y w ∧ N w)) → zkClass false Y N → zkClass true Y N

def smallTable (n : ℕ) (t : ℝ) (w : Word) := ∃ c : BC, c.valid ∧ c.inputs=n ∧ c.outputs.length=1 ∧
  (c.gates.length:ℝ)≤t ∧ w=List.ofFn (fun z : Fin (2^n) => prediction c (fun i : Fin n => z.val.testBit i.val))
def smallYES (ε : ℚ) (w : Word) := ∃ n : ℕ, w.length=2^n ∧ smallTable n ((w.length:ℝ)^(ε:ℝ)) w
def smallNO (ε : ℚ) (w : Word) := ∃ n : ℕ, w.length=2^n ∧ ¬smallTable n ((w.length:ℝ)^(1-(ε:ℝ))) w
def tcs4754 : Prop := ∃ ε : ℚ, 0<ε ∧ ε<1/2 ∧ ∃ (V : Verifier) (P : InteractiveP),
  proveLanguage V P (smallYES ε) (smallNO ε) (fun _=>1/3) ∧ ∀ W : Verifier, W.valid →
  ∃ S : Sampler Word Word, fastSampler id id S ∧ ∀ D : Sampler Word Bool, fastSampler id (fun b => [b]) D →
  ∀ ad aux : ℕ → Word, adviceOK ad → adviceOK aux → ∃ μ : ℕ → ℝ, negligible μ ∧ ∀ x, smallYES ε x →
    let z := aux x.length; let test := fun v => mean D id (tuple [x,z,ad x.length,v]) (fun b => indicator (b=true))
    |proofExp W P x z (fun v _ => test v) -mean S id (tuple [x,z]) test| ≤ μ x.length

def feasibleQP (P : InteractiveP) := ∃ F : Word → QC, efficient id (fun c => unary c.wires++c.code) F ∧
  ∀ x l k, let c := F (tuple [x,tuple l,unary k]); c.valid ∧ k≤c.wires ∧
    ∀ b : Cube k, P x l k b=∑ z : Cube c.wires, if (List.ofFn z).take k=List.ofFn b then Complex.normSq (c.gates.foldl qgate init0 z) else 0
def tcs6580 : Prop := ∃ (V : Verifier) (P : InteractiveP), feasibleQP P ∧ proveLanguage V P
  (fun w => ∃ c : QC, w=c.code ∧ c.valid ∧ qcAccept c vzero vzero≥2/3)
  (fun w => ∃ c : QC, w=c.code ∧ c.valid ∧ qcAccept c vzero vzero≤1/3) (fun _=>1/3)

structure Blind where
  keys : Sampler ℕ (Word × Word)
  talk : Talk
  verify : Party
def blindStart (v : Blind) (n : ℕ) (key message : Word) (f : Word × Word → ℝ) :=
  mean v.keys unary n (fun z => let pub := tuple [unary n,z.1]
    toss v.talk pub z.2 message (fun r _ o => f (tuple [z.1,z.2,r,tuple o.1,key],o.2.2)))
def tcs7460 : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) → ∃ v : Blind,
  v.talk.fast ∧ fastSampler unary encPair v.keys ∧ FP v.verify ∧
  (∀ n m (r : Cube (randLen v.keys unary n)), let z := v.keys.sample n (List.ofFn r); let pub := tuple [unary n,z.1]
    ∀ a b : Cube (v.talk.bits pub.length), v.talk.capped pub z.2 m (List.ofFn a) (List.ofFn b)) ∧
  (∀ m : ℕ → Word, adviceOK m → negligible (fun n => mean v.keys unary n (fun z => toss v.talk (tuple [unary n,z.1]) z.2 (m n)
    (fun _ _ o => indicator (v.verify (tuple [unary n,z.1,m n,o.2.2])≠[true]))))) ∧
  (∀ m₀ m₁ : ℕ → Word, adviceOK m₀ → adviceOK m₁ →
   indist true (fun n f => blindStart v n [] (m₀ n) (fun x => f x.1)) (fun n f => blindStart v n [] (m₁ n) (fun x => f x.1))) ∧
  ∀ A : Sampler Word Word, fastSampler id id A → ∀ ad m : ℕ → Word, adviceOK ad → adviceOK m →
    negligible (fun n => mean v.keys unary n (fun z => let pub := tuple [unary n,z.1]
      toss v.talk pub z.2 (m n) (fun _ b o => mean A id (tuple [pub,ad n,m n,b,tuple o.1,o.2.2])
        (fun ans => indicator (∃ x y a c : Word, x≠y ∧ ans=tuple [x,a,y,c] ∧
          v.verify (tuple [unary n,z.1,x,a])=[true] ∧ v.verify (tuple [unary n,z.1,y,c])=[true])))))
end
end Atlas500.B
