import GroupB.Measurements

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
/-- A fixed number of requests with polynomial-size messages suffices after padding.
The strategy sees the previous requests and replies and one private random tape. -/
def dialogue (A : Party) (O : Word → Word) (pub r : Word) (cap : ℕ) : ℕ → List (Word × Word)
 | 0 => []
 | t+1 => let l := dialogue A O pub r cap t
          let q := (A (tuple [pub,r,tuple (l.map encPair)])).take cap
          l++[(q,O q)]
def talkCode (l : List (Word × Word)) := tuple (l.map encPair)
structure Attack where
  pre : Party
  challenge : Party
  post : Party
  guess : Party
  a : ℕ
  k : ℕ
def Attack.fast (A : Attack) := FP A.pre ∧ FP A.challenge ∧ FP A.post ∧ FP A.guess
def Attack.T (A : Attack) (n : ℕ) := polyBound A.a A.k n

def ccaGame (e : PKE) (A : Attack) (ad : ℕ → Word) (b : Bool) (n : ℕ) := mean e.key unary n (fun z =>
  dollars (A.T n) (fun r => let seed := List.ofFn r; let pub := tuple [unary n,z.1,ad n]
    let decrypt := fun c => encOpt (e.dec (n,z.2,c))
    let one := dialogue A.pre decrypt pub seed (A.T n) (A.T n)
    let st := tuple [pub,talkCode one]
    mean e.enc enc3 (n,z.1,b) (fun c => let pub' := tuple [st,c]
      let two := dialogue A.post (fun w => if w=c then [] else decrypt w) pub' seed (A.T n) (A.T n)
      indicator (A.guess (tuple [pub',seed,talkCode two])=[true]))))
def tcs6548 : Prop := (∃ p, securePKE true p) → ∃ e, securePKE true e ∧
  ∀ A : Attack, A.fast → ∀ ad, adviceOK ad → negligible (fun n => |ccaGame e A ad true n-ccaGame e A ad false n|)

structure VR where
  keys : Sampler ℕ (Word × Word)
  eval : Party
  proof : Party
  verify : Party
def vrfGame (v : VR) (A : Attack) (ad : ℕ → Word) (ideal : Bool) (n : ℕ) := mean v.keys unary n (fun z =>
  dollars (A.T n) (fun r => let seed := List.ofFn r; let pub := tuple [unary n,z.1,ad n]
    let E := fun x => v.eval (tuple [unary n,z.2,x])
    let oracle := fun x : Word => if x.length=n then tuple [E x,v.proof (tuple [unary n,z.2,x])] else []
    let one := dialogue A.pre oracle pub seed (A.T n) (A.T n)
    let st := tuple [pub,seed,talkCode one]; let x := A.challenge st
    if x.length≠n ∨ x∈one.map Prod.fst then 0 else
    dollars n (fun u => let st' := tuple [st,x,if ideal then List.ofFn u else E x]
      let two := dialogue A.post (fun y => if x=y then [] else oracle y) st' seed (A.T n) (A.T n)
      indicator (A.guess (tuple [st',talkCode two])=[true]))))
def tcs7455 : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) → ∃ v : VR,
  fastSampler unary encPair v.keys ∧ FP v.eval ∧ FP v.proof ∧ FP v.verify ∧
  (∀ n≥1, ∀ r : Cube (randLen v.keys unary n), ∀ x : Cube n, let z := v.keys.sample n (List.ofFn r)
    let w := tuple [unary n,z.2,List.ofFn x]; let y := v.eval w
    y.length=n ∧ v.verify (tuple [unary n,z.1,List.ofFn x,y,v.proof w])=[true]) ∧
  (∀ n≥1, ∀ pk (x : Cube n) y z a b, v.verify (tuple [unary n,pk,List.ofFn x,y,a])=[true] →
    v.verify (tuple [unary n,pk,List.ofFn x,z,b])=[true] → y=z) ∧
  ∀ A : Attack, A.fast → ∀ ad, adviceOK ad → negligible (fun n => |vrfGame v A ad true n-vrfGame v A ad false n|)

def learnMQ : Prop := ∃ (A F : Party) (B k : ℕ), FP A ∧ FP F ∧ ∀ n s t : ℕ, 1≤n → 1≤s → t≥2 →
  ∀ g : Cube n → Bool, circuitClass n s g →
    let T := polyBound B k (n+s+t)
    frac (fun r : Cube T => let p := tuple [unary n,unary s,unary t]; let seed := List.ofFn r
      let O := fun w => if h : w.length=n then [g (fun i => w[i.val]'(h.symm ▸ i.isLt))] else []
      let l := dialogue A O p seed T T
      ∃ c : BC, F (tuple [p,seed,talkCode l])=c.code ∧ c.inputs=n ∧ c.valid ∧ c.outputs.length=1 ∧
        frac (fun x : Cube n => prediction c x≠g x)≤1/(t:ℝ))≥2/3

def tcs5793 : Prop := ¬learnMQ → ∃ G : Sampler ℕ BC, fastSampler unary explicitBC G ∧
  (∀ n≥1, ∀ r : Cube (randLen G unary n), let c := G.sample n (List.ofFn r); c.valid ∧ c.inputs=n ∧ c.outputs.length=1) ∧
  ∀ (A F : Party) (B k : ℕ), FP A → FP F → negligible (fun n =>
    let T := polyBound B k n
    let query := fun (O : Word → Word) => dollars T (fun r => let p := unary n; let seed := List.ofFn r
      indicator (F (tuple [p,seed,talkCode (dialogue A O p seed T T)])=[true]))
    |mean G unary n (fun c => query (fun w => if w.length=n then c.run w else [])) -
      meanFin (fun g : Cube n → Bool => query (fun w => if h : w.length=n then [g (fun i => w[i.val]'(h.symm ▸ i.isLt))] else []))|)

def riskBC (c h : BC) := frac (fun r : Cube c.inputs => let w := c.run (List.ofFn r)
  (h.run (w.take (w.length-1))).head?.getD false≠w.getLast?.getD false)
def validReply (a b r : ℕ) (c h : BC) := let m := c.outputs.length-1
  h.valid ∧ h.outputs.length=1 ∧ h.inputs=m ∧ h.gates.length≤(m+1)^b ∧
  ∀ g : BC, g.valid → g.inputs=m → g.outputs.length=1 → g.gates.length≤(m+1)^a →
    riskBC c h≤riskBC c g+1/((m+1:ℕ):ℝ)^r
local instance : Inhabited BC := ⟨⟨0,[],[]⟩⟩
def learnReply (A : Party) (O : List (Word × Word) → BC → BC) (pub seed : Word) (bound : ℕ) : ℕ → List (Word × Word)
 | 0 => []
 | j+1 => let l := learnReply A O pub seed bound j
          let w := (A (tuple [pub,seed,talkCode l])).take bound
          let c := Classical.epsilon (fun c : BC => explicitBC c=w)
          l++[(w, if explicitBC c=w ∧ c.valid ∧ c.outputs.length≥2 then explicitBC (O l c) else [])]
def tcs1573 : Prop := ∃ a : ℕ, a≥1 ∧ ∀ b≥a, ∃ (r B k : ℕ) (A F : Party), 1≤r ∧ FP A ∧ FP F ∧
  ∀ O : List (Word × Word) → BC → BC, (∀ l c, c.valid → c.outputs.length≥2 → validReply a b r c (O l c)) →
  ∀ n (φ : Formula n), let p := inst φ; let T := polyBound B k p.length
    frac (fun s : Cube T => let seed := List.ofFn s
      let l := learnReply A O p seed T T
      F (tuple [p,seed,talkCode l]) = [decide (∃ x : Cube n, φ.run x=true)]) ≥ 2/3
end
end Atlas500.B
