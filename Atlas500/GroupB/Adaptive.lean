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
/-- A single oracle machine builds a query one charged bit at a time and reads its
reply one cell at a time. The history is visible to the oracle policy only.
Programs may retain any desired history on their own ordinary work tapes. -/
inductive LearningPort where
  | idle | append (bit : Bool)
inductive LearningCommand (Q Γ I : Type) where
  | stop (answer : Bool)
  | ask (next : Q)
  | step (next : Q) (write : I → Γ) (motion : I → Move) (replyMotion : Move) (port : LearningPort)
structure LearningMachine where
  states : ℕ
  symbols : ℕ
  tapes : ℕ
  table : Fin (states+1) → (Fin (tapes+1) → Fin (symbols+3)) → Option Bool → Bool →
    LearningCommand (Fin (states+1)) (Fin (symbols+3)) (Fin (tapes+1))
structure LearningState (M : LearningMachine) where
  pc : Fin (M.states+1)
  heads : Fin (M.tapes+1) → ℤ
  work : Fin (M.tapes+1) → ℤ → Fin (M.symbols+3)
  queryRev : Word
  reply : Word
  pos : ℤ
  history : List (BC × BC)

def LearningMachine.start (M : LearningMachine) (w : Word) : LearningState M :=
  ⟨0, fun _ => 0, fun tape pos => if tape = 0 ∧ 0 ≤ pos then
    match w[pos.toNat]? with | none => 0 | some false => 1 | some true => 2
    else 0, [], [], 0, []⟩
def learningShift (x : ℤ) : Move → ℤ
  | .stay => x | .left => x-1 | .right => x+1

def LearningMachine.run (M : LearningMachine) (oracle : List (BC × BC) → BC → BC) :
    ℕ → (ℕ → Bool) → LearningState M → Option Bool
  | 0, _, _ => none
  | t+1, r, s =>
    let next := M.run oracle t (fun j => r (j+1))
    let sym := if s.pos<0 then none else s.reply[s.pos.toNat]?
    match M.table s.pc (fun i => s.work i (s.heads i)) sym (r 0) with
    | .stop answer => some answer
    | .ask q =>
      if h : ∃ c : BC, c.code=s.queryRev.reverse ∧ c.valid ∧ c.outputs.length≥2 then
        let c := Classical.choose h
        let a := oracle s.history c
        next {s with pc := q, queryRev := [], reply := a.code, pos := 0, history := s.history++[(c,a)]}
      else none
    | .step q wr mv dir port => next {s with
        pc := q
        heads := fun i => learningShift (s.heads i) (mv i)
        work := fun i j => if j=s.heads i then wr i else s.work i j
        pos := learningShift s.pos dir
        queryRev := match port with | .idle => s.queryRev | .append b => b::s.queryRev}

def tcs1573 : Prop := ∃ a : ℕ, a≥1 ∧ ∀ b≥a, ∃ (r B k : ℕ) (M : LearningMachine), 1≤r ∧ 1≤B ∧
  ∀ O : List (BC × BC) → BC → BC, (∀ history c, c.valid → c.outputs.length≥2 → validReply a b r c (O history c)) →
  ∀ w : Word, let T := polyBound B k w.length
    let run := fun s : Cube T =>
      M.run O T (fun j => if h : j<T then s ⟨j,h⟩ else false) (M.start w)
    (∀ s, (run s).isSome) ∧
    ((¬ ∃ (n : ℕ) (φ : Formula n), inst φ=w) → ∀ s, run s=some false) ∧
    frac (fun s => run s=some (decide (∃ (n : ℕ) (φ : Formula n), inst φ=w ∧ ∃ x, φ.run x=true))) ≥ 2/3

end
end Atlas500.B
