import GroupB.ExtendedZeroKnowledge

namespace Atlas500.B.Extended
open Atlas500.B
noncomputable section
open Classical

inductive PartyMove | send (v : Word) | finish (signature : Word) | abort
def PartyMove.code : PartyMove → Word | .send v => false::v | .finish v => true::true::v | .abort => [true,false]
structure BlindScheme where
  keys : Sampler ℕ (Word × Word)
  user : Word → PartyMove
  signer : Word → PartyMove
  verify : Word → Bool
  B : ℕ
  k : ℕ
def BlindScheme.efficient (S : BlindScheme) := fastSampler unary encPair S.keys ∧
  Atlas500.B.efficient id PartyMove.code S.user ∧ Atlas500.B.efficient id PartyMove.code S.signer ∧ Atlas500.B.efficient id (fun b => [b]) S.verify
def BlindScheme.cap (S : BlindScheme) (n : ℕ) (pk : Word) (L : ℕ) := polyBound S.B S.k (n+pk.length+L)
def accepts (S : BlindScheme) (n : ℕ) (pk m sig : Word) := S.verify (tuple [unary n,pk,m,sig])
structure LocalSession where
  secret : Word
  declared : ℕ
  coins : Word
  history : List Word := []
  outcome : Option (Option Word) := none

/-- The only public closing notification is the common stop symbol. A user
records a signature privately only after successful local verification. -/
def activate (S : BlindScheme) (user : Bool) (n : ℕ) (pk w : Word) (s : LocalSession) : LocalSession × Option Word :=
  let cap := S.cap n pk s.declared
  let fail := ({s with outcome:=some none},none)
  if s.outcome.isSome then (s,none) else if w.length>cap ∨ s.history.length>2*cap then fail else
  let h := s.history++[w]
  let input := tuple [unary n,pk,unary s.declared,s.secret,s.coins,tuple h]
  match (if user then S.user else S.signer) input with
  | .abort => fail
  | .send m => if m.length≤cap then ({s with history:=h++[m]},some m) else fail
  | .finish sig => if user ∧ sig.length≤cap ∧ accepts S n pk s.secret sig=true then
      ({s with history:=h,outcome:=some (some sig)},none) else fail

def completeSession (S : BlindScheme) (n : ℕ) (pk : Word) :
  ℕ → LocalSession → LocalSession → Word → Bool
 | 0, _, _, _ => false
 | t+1, signer, user, incoming =>
   let (s,msg) := activate S false n pk incoming signer
   match msg with
   | none => false
   | some w =>
     let (u,reply) := activate S true n pk w user
     match reply with
     | none => (u.outcome.join).isSome
     | some ans => completeSession S n pk t s u ans
def sessionOK (S : BlindScheme) (n : ℕ) (m : Word) := mean S.keys unary n (fun k =>
  let t := S.cap n k.1 m.length
  dollars t (fun a => dollars t (fun b =>
    indicator (completeSession S n k.1 (t+2) ⟨k.2,m.length,List.ofFn a,[],none⟩ ⟨m,m.length,List.ofFn b,[],none⟩ []=false))))

inductive SchedulerMove | newSession (m : Word) | deliver (session : ℕ) (m : Word) | reveal | stop (out : Word)
def SchedulerMove.code : SchedulerMove → Word
 | .newSession m => false::false::m | .deliver i m => false::true::(encNat i++m)
 | .reveal => [true,false] | .stop w => true::true::w
structure Scheduler where
  initial : Word → Word × Word × Word
  step : Word → SchedulerMove
  B : ℕ
  k : ℕ
def Scheduler.efficient (A : Scheduler) := Atlas500.B.efficient id (fun (p,x,y) => tuple [p,x,y]) A.initial ∧ Atlas500.B.efficient id SchedulerMove.code A.step
def Scheduler.time (A : Scheduler) (n : ℕ) := polyBound A.B A.k n
def displayed (s : Option Word) := s.elim [false] (fun w => true::w)

def challengeRevelation (sessions : List LocalSession) (swap : Bool) : Word :=
  let sig := fun (id : ℕ) => (sessions[id]?.bind (fun s => s.outcome)).join
  match sig 0, sig 1 with
  | some a,some b => true::(if swap then tuple [b,a] else tuple [a,b])
  | _,_ => [false]

def validForgery (S : BlindScheme) (n : ℕ) (pk : Word) (num : ℕ) (w : Word) := ∃ pairs : List (Word × Word),
  w=tuple (pairs.map encPair) ∧ pairs.length>num ∧ (pairs.map Prod.fst).Nodup ∧
  ∀ p∈pairs, accepts S n pk p.1 p.2=true

/-- When the adversary is the signer, two hidden user sessions have already
been opened. When it is the user, every newly opened session counts at once. -/
def schedule (S : BlindScheme) (A : Scheduler) (blind swap : Bool) (n : ℕ) (pk sk ctx : Word) :
    ℕ → List LocalSession → List Word → ℝ
 | 0, _, _ => 0
 | t+1, sessions, log =>
   let cmd := A.step (tuple [ctx,tuple log])
   let cont := schedule S A blind swap n pk sk ctx t
   let report := fun m => log++[SchedulerMove.code cmd,m]
   if (SchedulerMove.code cmd).length>A.time n then 0 else match cmd with
   | .stop v => if blind then indicator (v=[true]) else indicator (validForgery S n pk sessions.length v)
   | .reveal => cont sessions (report (if blind then challengeRevelation sessions swap else [false]))
   | .deliver i w =>
      match sessions[i]? with
      | none => cont sessions (report [false])
      | some s =>
        let (u,response) := activate S blind n pk w s
        let info := if blind ∧ 2 ≤ i ∧ u.outcome.isSome then tuple [displayed response,displayed u.outcome.join] else displayed response
        cont (sessions.set i u) (report info)
   | .newSession m =>
      let cap := S.cap n pk m.length
      dollars cap (fun r =>
        let s : LocalSession := ⟨if blind then m else sk,m.length,List.ofFn r,[],none⟩
        if blind then cont (sessions++[s]) (report (encNat sessions.length)) else
          let (s',response) := activate S false n pk [] s
          cont (sessions++[s']) (report (tuple [encNat sessions.length,displayed response])))

def blindness (S : BlindScheme) (A : Scheduler) (ad : ℕ → Word) (swap : Bool) (n : ℕ) :=
  let T := A.time n
  dollars T (fun r =>
    let seed := tuple [unary n,ad n,List.ofFn r]
    let (pk,m₀,m₁) := A.initial seed
    let cap := S.cap n pk m₀.length
    if m₀.length≠m₁.length ∨ pk.length+m₀.length+m₁.length>T then 0 else
    let ctx := tuple [seed,pk,m₀,m₁]
    dollars cap (fun a => dollars cap (fun b => schedule S A true swap n pk [] ctx T
      [⟨if swap then m₁ else m₀,m₀.length,List.ofFn a,[],none⟩,
       ⟨if swap then m₀ else m₁,m₀.length,List.ofFn b,[],none⟩] [])))
def oneMore (S : BlindScheme) (A : Scheduler) (ad : ℕ → Word) (n : ℕ) :=
  mean S.keys unary n (fun z => dollars (A.time n) (fun r =>
    schedule S A false false n z.1 z.2 (tuple [unary n,z.1,ad n,List.ofFn r]) (A.time n) [] []))

def blindSignatures : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) → ∃ S : BlindScheme, S.efficient ∧
  (∀ m : ℕ → Word, adviceOK m → negligible (fun n => sessionOK S n (m n))) ∧
  ∀ A : Scheduler, A.efficient → ∀ ad, adviceOK ad →
    negligible (fun n => |blindness S A ad true n-blindness S A ad false n|) ∧
    negligible (oneMore S A ad)
end
end Atlas500.B.Extended
