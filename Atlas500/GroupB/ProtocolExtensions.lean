import GroupB.Adaptive

namespace Atlas500.B
namespace ProtocolExtensions
noncomputable section
open scoped BigOperators Classical

/-- The next request is a polynomial-time function of the complete previous
transcript and the private seed. A leading true submits a request; any other
control word ends the stage. Each oracle invocation samples its reply afresh. -/
abbrev Hist := List (Word × Word)
abbrev ExperimentOracle := Word → (Word → ℝ) → ℝ
def interact (A : Party) (O : ExperimentOracle) (pub seed : Word) (bound : ℕ) :
    ℕ → Hist → (Hist → ℝ) → ℝ
  | 0,h,finish => finish h
  | j+1,h,finish =>
    match A (tuple [pub,seed,talkCode h]) with
    | true::w => let q := w.take bound
                 O q (fun z => interact A O pub seed bound j (h++[(q,z)]) finish)
    | _ => finish h

structure Encryption where
  key : Sampler ℕ (Word × Word)
  enc : Sampler DecInput Word
  dec : DecInput → Option Word
def encodeResult : Option Word → Word | none => [false] | some m => true::m
def Encryption.works (p : Encryption) := fastSampler unary encPair p.key ∧
  fastSampler encDec id p.enc ∧ efficient encDec encodeResult p.dec ∧
  ∀ B d : ℕ, ∃ μ : ℕ → ℝ, negligible μ ∧ ∀ n≥1, ∀ m : Word, m.length ≤ polyBound B d n →
    mean p.key unary n (fun z => mean p.enc encDec (n,z.1,m) (fun c => indicator (p.dec (n,z.2,c)≠some m))) ≤ μ n

def cryptGame (p : Encryption) (A : Attack) (choose : Word → Word × Word)
    (ad : ℕ → Word) (cca b : Bool) (n : ℕ) := mean p.key unary n fun z =>
  dollars (A.T n) fun r =>
    let seed := List.ofFn r; let t := A.T n; let pub := tuple [unary n,z.1,ad n]
    let decrypt w := encodeResult (p.dec (n,z.2,w))
    let pre : ExperimentOracle := fun w f => f (if cca then decrypt w else [])
    interact A.pre pre pub seed t t [] fun h =>
      let state := tuple [pub,seed,talkCode h]
      let (m₀,m₁) := choose state
      if m₀.length≠m₁.length then (1/2:ℝ) else
      mean p.enc encDec (n,z.1,if b then m₁ else m₀) fun c =>
        let st := tuple [state,c]
        let post : ExperimentOracle := fun w f => f (if !cca then [] else if w=c then encodeResult none else decrypt w)
        interact A.post post st seed t t [] (fun j => indicator (A.guess (tuple [st,talkCode j])=[true]))
def Encryption.secure (p : Encryption) (cca : Bool) := p.works ∧
  ∀ (A : Attack) (choose : Word → Word × Word), A.fast → efficient id encPair choose →
  ∀ ad, adviceOK ad → negligible (fun n => |cryptGame p A choose ad cca true n - cryptGame p A choose ad cca false n|/2)
def tcs6548 : Prop := (∃ p : Encryption, p.secure false) → ∃ p : Encryption, p.secure true

structure RandomVRF where
  keys : Sampler ℕ (Word × Word)
  eval : Party
  prove : Sampler Word Word
  verify : Party

def vrGame (v : RandomVRF) (A : Attack) (ad : ℕ → Word) (ideal : Bool) (n : ℕ) := mean v.keys unary n fun z =>
  dollars (A.T n) fun r =>
    let seed := List.ofFn r; let t := A.T n; let pub := tuple [unary n,z.1,ad n]
    let arg (x : Word) := tuple [unary n,z.2,x]
    let O : ExperimentOracle := fun x f => if x.length≠n then f [] else
      mean v.prove id (arg x) (fun pf => f (tuple [v.eval (arg x),pf]))
    interact A.pre O pub seed t t [] fun h =>
      let state := tuple [pub,seed,talkCode h]; let x := A.challenge state
      if x.length≠n ∨ x∈h.map Prod.fst then (1/2:ℝ) else
      dollars n fun u =>
        let st := tuple [state,x,if ideal then List.ofFn u else v.eval (arg x)]
        let post : ExperimentOracle := fun q f => if q=x then f [] else O q f
        interact A.post post st seed t t [] (fun j => indicator (A.guess (tuple [st,talkCode j])=[true]))

def tcs7455 : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) → ∃ v : RandomVRF,
  fastSampler unary encPair v.keys ∧ FP v.eval ∧ fastSampler id id v.prove ∧ FP v.verify ∧
  (∀ n≥1, ∀ r : Cube (randLen v.keys unary n), ∀ x : Cube n, let z := v.keys.sample n (List.ofFn r)
    let w := tuple [unary n,z.2,List.ofFn x]; let y := v.eval w
    y.length=n ∧ ∀ u : Cube (randLen v.prove id w),
      v.verify (tuple [unary n,z.1,List.ofFn x,y,v.prove.sample w (List.ofFn u)])=[true]) ∧
  (∀ n≥1, ∀ pk (x : Cube n) y z a b, v.verify (tuple [unary n,pk,List.ofFn x,y,a])=[true] →
    v.verify (tuple [unary n,pk,List.ofFn x,z,b])=[true] → y=z) ∧
  ∀ A : Attack, A.fast → ∀ ad, adviceOK ad → negligible (fun n => |vrGame v A ad true n-vrGame v A ad false n|)

/-- The public state determines the next bit's speaker or termination; these
choices convey nothing privately. A private decision to change direction or
terminate must be transmitted. Neither message padding nor empty rounds incur
a mandatory cost. Local outputs of the two parties remain private. -/
structure BitProtocol where
  schedule : Party
  send : Party
  finish : Party
def BitProtocol.fast (P : BitProtocol) := FP P.schedule ∧ FP P.send ∧ FP P.finish
def transcript (P : BitProtocol) (c x y a b : Word) : ℕ → Word → Option (Word × Word × Word)
  | 0,_ => none
  | t+1,h =>
    let args (who : Bool) := tuple [c,[who],if who then y else x,if who then b else a,h]
    match P.schedule (tuple [c,h]) with
    | [] => some (h,P.finish (args false),P.finish (args true))
    | [who] => match P.send (args who) with | [bit] => transcript P c x y a b t (h++[bit]) | _ => none
    | _ => none

def tcs5013 : Prop := ∃ (P : BitProtocol) (D : Sampler Word (Word × Word)) (g : ℕ → ℝ) (K q : ℕ),
  P.fast ∧ fastSampler id encPair D ∧ (∀ s, 1 ≤ g s) ∧ 1 ≤ K ∧ 1 ≤ q ∧
  (∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ s≥N, g s/(s:ℝ) ≤ ε) ∧
  ∀ (n : ℕ) (c : BC), c.inputs=2*n → c.outputs.length=1 → c.valid →
  let pub := explicitBC c; let s := c.inputs+c.gates.length; let t := K*(n+s+1)^q+1
  let go (x y : Word) (z : Word × Word) := transcript P pub x y z.1 z.2 t []
  (∀ (x y : Cube n) (r : Cube (randLen D id pub)), let z := D.sample pub (List.ofFn r)
    ∃ (h : Word) (u v : Bool), go (List.ofFn x) (List.ofFn y) z=some (h,[u],[v]) ∧
      (h.length:ℝ) ≤ K*(n+g s) ∧ c.run (List.ofFn x++List.ofFn y)=[xor u v]) ∧
  ∀ (x y y' : Cube n) (who : Bool) (event : Word),
    let obs (v : Cube n) (z : Word × Word) := let i := List.ofFn (if who then v else x)
      let j := List.ofFn (if who then x else v)
      (go i j z).map (fun o => tuple [pub,if who then j else i,if who then z.2 else z.1,
        o.1,if who then o.2.2 else o.2.1])
    mean D id pub (fun z => indicator (obs y z=some event))=mean D id pub (fun z => indicator (obs y' z=some event))
end
end ProtocolExtensions
end Atlas500.B
