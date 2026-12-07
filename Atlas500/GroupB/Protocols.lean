import GroupB.Crypto

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
abbrev Party := Word → Word
def partyInput (pub input seed : Word) (history : List Word) := tuple [pub,input,seed,tuple history]
def exchange (A B : Party) (pub x y ra rb : Word) : ℕ → List Word
  | 0 => []
  | n+1 =>
    let t := exchange A B pub x y ra rb n
    t++[if n%2=0 then A (partyInput pub x ra t) else B (partyInput pub y rb t)]

structure Talk where
  A : Party
  B : Party
  endA : Party
  endB : Party
  bits : ℕ → ℕ
  rounds : ℕ → ℕ
  cap : ℕ → ℕ
def Talk.fast (p : Talk) := FP p.A ∧ FP p.B ∧ FP p.endA ∧ FP p.endB ∧
  efficient unary unary p.bits ∧ efficient unary unary p.rounds ∧ polynomialN p.cap
def Talk.out (p : Talk) (pub x y ra rb : Word) :=
  let t := exchange p.A p.B pub x y ra rb (p.rounds pub.length)
  (t,p.endA (partyInput pub x ra t),p.endB (partyInput pub y rb t))
def Talk.capped (p : Talk) (pub x y ra rb : Word) := (tuple (p.out pub x y ra rb).1).length≤p.cap pub.length
def viewP (who : Bool) (pub x y a b : Word) (out : List Word × Word × Word) :=
  tuple [pub,if who then y else x,if who then b else a,tuple out.1,if who then out.2.2 else out.2.1]
def toss (p : Talk) (pub x y : Word) (f : Word → Word → (List Word × Word × Word) → ℝ) :=
  dollars (p.bits pub.length) fun a => dollars (p.bits pub.length) fun b =>
    let r := List.ofFn a; let s := List.ofFn b
    f r s (p.out pub x y r s)

def tcs7229 : Prop := (∃ f, oneWay true false f) → ∃ p : Talk, p.fast ∧
  (∀ n (a b : Cube (p.bits n)), let pub := unary n; let r := List.ofFn a; let s := List.ofFn b
    p.capped pub [] [] r s ∧ (p.out pub [] [] r s).2.1.length=n ∧ (p.out pub [] [] r s).2.2.length=n) ∧
  negligible (fun n => toss p (unary n) [] [] (fun _ _ o => indicator (o.2.1≠o.2.2))) ∧
  indist false (fun n f => toss p (unary n) [] [] (fun _ _ o => f (tuple [tuple o.1,o.2.1])))
    (fun n f => toss p (unary n) [] [] (fun _ _ o => dollars n (fun b => f (tuple [tuple o.1,List.ofFn b]))))

/-- The PKE hypothesis of oblivious transfer permits fresh coins during decryption. -/
def randomizedDecryptPKE (p : PKE) (D : Sampler DecInput (Option Bool)) : Prop :=
  fastSampler unary encPair p.key ∧ fastSampler enc3 id p.enc ∧ fastSampler encDec encOpt D ∧
  (∀ b, negligible (fun n => mean p.key unary n (fun K => mean p.enc enc3 (n,K.1,b)
    (fun c => mean D encDec (n,K.2,c) (fun result => indicator (result ≠ some b)))))) ∧
  pkeHidesBit true p

def tcs6549 : Prop := (∃ p D, randomizedDecryptPKE p D) → ∃ (p : Talk) (S R : Sampler Word Word),
  p.fast ∧ fastSampler id id S ∧ fastSampler id id R ∧
  (∀ n x y z (a b : Cube (p.bits n)),
    let r := List.ofFn a; let s := List.ofFn b; let o := p.out (unary n) [x,y] [z] r s
    p.capped (unary n) [x,y] [z] r s ∧ o.2.1 = [] ∧ (o.2.2 = [] ∨ ∃ b : Bool, o.2.2 = [b])) ∧
  ∀ x y z : ℕ → Bool, let xb := fun n => [x n,y n]; let yb := fun n => [z n]
    let selected := fun n => if z n then y n else x n
    negligible (fun n => toss p (unary n) (xb n) (yb n) (fun _ _ o => indicator (o.2.2≠[selected n]))) ∧
    indist true (fun n f => toss p (unary n) (xb n) (yb n) (fun a b o => f (viewP false (unary n) (xb n) (yb n) a b o)))
      (fun n f => mean S id (tuple [unary n,xb n]) f) ∧
    indist true (fun n f => toss p (unary n) (xb n) (yb n) (fun a b o => f (viewP true (unary n) (xb n) (yb n) a b o)))
      (fun n f => mean R id (tuple [unary n,yb n,[selected n]]) f)

def tcs5013 : Prop := ∃ (p : Talk) (dealer : Sampler Word (Word × Word)) (g : ℕ → ℝ) (K : ℕ),
  p.fast ∧ fastSampler id encPair dealer ∧ (∀ s, 1≤g s) ∧
  (∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ s≥N, g s/(s:ℝ)≤ε) ∧
  ∀ (n : ℕ) (c : BC), c.inputs=2*n → c.outputs.length=1 → c.valid →
  let pub := explicitBC c; let s := c.inputs+c.gates.length
  (∀ (x y : Cube n) (r : Cube (randLen dealer id pub)), let z := dealer.sample pub (List.ofFn r)
    let o := p.out pub (List.ofFn x) (List.ofFn y) z.1 z.2
    (tuple o.1).length ≤ K*(n+g s) ∧ ∃ a b : Bool, o.2.1=[a] ∧ o.2.2=[b] ∧ c.run (List.ofFn x++List.ofFn y)=[xor a b]) ∧
  ∀ (x y y' : Cube n) (who : Bool) (event : Word), let xp := List.ofFn x
    let obs := fun (v : Cube n) (z : Word × Word) => let i := if who then List.ofFn v else xp
      let j := if who then xp else List.ofFn v
      viewP who pub i j z.1 z.2 (p.out pub i j z.1 z.2)
    mean dealer id pub (fun z => indicator (obs y z=event))=mean dealer id pub (fun z => indicator (obs y' z=event))

inductive Formula (n : ℕ) where
 | var (i : Fin n) | constB (b : Bool) | inv (x : Formula n) | dis (x y : Formula n) | conj (x y : Formula n)
def Formula.run {n} (v : Cube n) : Formula n → Bool
 | .var i => v i | .constB b => b | .inv x => !(x.run v) | .dis x y => x.run v || y.run v | .conj x y => x.run v && y.run v
def Formula.code {n} : Formula n → Word
 | .var i => [false,false,false]++encNat i.val | .constB b => [false,true,b] | .inv x => [false,false,true]++x.code
 | .dis x y => [true,false]++x.code++y.code | .conj x y => [true,true]++x.code++y.code
def inst {n} (f : Formula n) := unary n++[false]++f.code
def countF {n} (f : Formula n) := (Finset.univ.filter (fun x => f.run x)).card
def simBound (M : TM) (w : Word) (t : ℕ) (r : Cube t) :=
  sim M t (fun j => if h : j<t then r ⟨j,h⟩ else false) (initial M w)

def countBits (k : ℕ) : Word := ((List.range (k.log2+1)).reverse).map k.testBit

def tcs1138 : Prop := ∃ (P V : TM) (C c K : ℕ), c≥1 ∧ c<C ∧ 2≤K ∧
  let time := fun n : ℕ => 2^(K*(n+1)^c)
  let verify := fun (w pf : Word) => det V (frame w++pf) (K*(w.length+1)^C)
  (∀ w pf, (verify w pf = some [] ∨ ∃ k, verify w pf = some (countBits k)) ∧ ((¬ ∃ n, ∃ φ : Formula n, inst φ=w) ∨ (w.length+1)^C<pf.length → verify w pf=some [])) ∧
  (∀ n (f : Formula n), let w := inst f
    ∃ pf, det P w (time w.length)=some pf ∧ pf.length≤(w.length+1)^C ∧ verify w pf=some (countBits (countF f))) ∧
  ∀ (A : TM) (a d : ℕ), a≥1 → d≥1 → ∃ N : ℕ, ∀ n≥N,
    frac (fun r => ∃ m, ∃ φ : Formula m, ∃ pf bad : Word, let w := inst φ
      w.length=n ∧ simBound A (unary n) ((time n)^a) r=some (tuple [w,pf]) ∧
      verify w pf=some bad ∧ bad≠[] ∧ bad≠countBits (countF φ)) ≤ 1/((time n:ℕ):ℝ)^d
end
end Atlas500.B
