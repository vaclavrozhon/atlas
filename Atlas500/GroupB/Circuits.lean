import GroupB.Models

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
inductive Gate where
  | constB (b : Bool)
  | notB (a : ℕ)
  | andB (a b : ℕ)
  | orB (a b : ℕ)
  deriving DecidableEq

def Gate.refs : Gate → List ℕ
  | .constB _ => [] | .notB i => [i] | .andB i j | .orB i j => [i,j]
def Gate.tag : Gate → ℕ
  | .constB false => 0 | .constB true => 1 | .notB _ => 2 | .andB .. => 3 | .orB .. => 4
def Gate.eval (env : List Bool) : Gate → Bool
  | .constB b => b | .notB i => !(env[i]?.getD false)
  | .andB i j => env[i]?.getD false && env[j]?.getD false
  | .orB i j => env[i]?.getD false || env[j]?.getD false
structure BC where
  inputs : ℕ
  gates : List Gate
  outputs : List ℕ

def BC.valid (c : BC) := (∀ i : Fin c.gates.length, ∀ a ∈ c.gates[i].refs, a < c.inputs+i) ∧
  ∀ j ∈ c.outputs, j < c.inputs+c.gates.length
def BC.run (c : BC) (input : Word) : Word :=
  let ws := c.gates.foldl (fun env g => env ++ [g.eval env]) input
  c.outputs.map (fun j => ws[j]?.getD false)
def BC.code (c : BC) : Word := encNat c.inputs ++ encNat c.gates.length ++ c.gates.flatMap (fun g => encNat g.tag ++ g.refs.flatMap encNat) ++ encNat c.outputs.length ++ c.outputs.flatMap encNat

def BC.depth (c : BC) : ℕ :=
  let ds := c.gates.foldl (fun (ds : List ℕ) g => ds ++ [1+(g.refs.map (fun r => ds[r]?.getD 0)).foldl max 0]) (List.replicate c.inputs 0)
  (c.outputs.map (fun r => ds[r]?.getD 0)).foldl max 0

def dollars (n : ℕ) (f : Cube n → ℝ) : ℝ := (∑ x, f x)/(2:ℝ)^n

def indicator (P : Prop) : ℝ := if P then 1 else 0

/-- A sampler uses a fixed polynomial number of fair bits in the explicit input length.
Polynomial-time generation applies to the value on every such tape. -/
structure Sampler (α β : Type) where
  B : ℕ
  k : ℕ
  sample : α → Word → β

def randLen {α β} (s : Sampler α β) (enc : α → Word) (x : α) := polyBound s.B s.k (enc x).length
def mean {α β} (s : Sampler α β) (enc : α → Word) (x : α) (F : β → ℝ) : ℝ :=
  dollars (randLen s enc x) (fun r => F (s.sample x (List.ofFn r)))
def efficient {α β} (E : α → Word) (O : β → Word) (f : α → β) : Prop := ∃ F, FP F ∧ ∀ x, F (E x) = O (f x)
def fastSampler {α β} (E : α → Word) (O : β → Word) (s : Sampler α β) : Prop :=
  ∃ F, FP F ∧ ∀ x r, r.length = randLen s E x → F (tuple [E x, r]) = O (s.sample x r)

def adviceOK (ad : ℕ → Word) : Prop := ∃ B k : ℕ, ∀ n, (ad n).length ≤ polyBound B k n
def oneWay (requireLength nonuniform : Bool) (f : Word → Word) : Prop := FP f ∧
  ∀ I : Sampler Word Word, fastSampler id id I → ∀ ad : ℕ → Word, adviceOK ad →
  (nonuniform = false → ∀ n, ad n = []) → negligible (fun n => dollars n (fun x =>
    let v := f (List.ofFn x)
    mean I id (tuple [unary n, v, ad n]) (fun z => indicator ((requireLength = true → z.length = n) ∧ f z = v))))

def tcs0022 : Prop := (∃ L, InNP L ∧ ¬InP L) → ∃ f, oneWay true false f
def tcs7167 : Prop := ∃ f, oneWay false false f

def ncUniform (f : Word → Word) : Prop := ∃ (G : Word → Word) (C : ℕ → BC) (B k d : ℕ), FP G ∧ ∀ n,
  G (unary n) = (C n).code ∧ (C n).inputs = n ∧ (C n).valid ∧ (C n).depth ≤ d ∧
    (C n).code.length ≤ polyBound B k n ∧ ∀ x : Cube n, (C n).run (List.ofFn x) = f (List.ofFn x)

abbrev Input3 := ℕ × Word × Bool
abbrev DecInput := ℕ × Word × Word
def enc3 (x : Input3) : Word := tuple [unary x.1, x.2.1, [x.2.2]]
def encDec (x : DecInput) : Word := tuple [unary x.1, x.2.1, x.2.2]
def encPair (x : Word × Word) : Word := tuple [x.1,x.2]
def encOpt : Option Bool → Word | none => [] | some b => [b]
structure PKE where
  key : Sampler ℕ (Word × Word)
  enc : Sampler Input3 Word
  dec : DecInput → Option Bool

def pkeLaw (p : PKE) (n : ℕ) (b : Bool) (test : Word → ℝ) := mean p.key unary n (fun K =>
  mean p.enc enc3 (n,K.1,b) (fun c => test (tuple [unary n,K.1,c])))
def pkeHidesBit (nonuniform : Bool) (p : PKE) : Prop :=
  ∀ (D : Sampler Word Bool), fastSampler id (fun b => [b]) D → ∀ ad, adviceOK ad →
  (nonuniform = false → ∀ n, ad n = []) → negligible (fun n =>
    let test := fun w => mean D id (tuple [w,ad n]) (fun b => indicator (b=true))
    |pkeLaw p n true test-pkeLaw p n false test|)
def securePKE (nonuniform : Bool) (p : PKE) : Prop := fastSampler unary encPair p.key ∧
  fastSampler enc3 id p.enc ∧ efficient encDec encOpt p.dec ∧
  (∀ b, negligible (fun n => mean p.key unary n (fun K => mean p.enc enc3 (n,K.1,b)
      (fun c => indicator (p.dec (n,K.2,c) ≠ some b))))) ∧
  pkeHidesBit nonuniform p

def tcs6545 : Prop := (∃ f, oneWay true false f) → ∃ p, securePKE false p

def lengthRegular (f : Word → Word) : Prop := ∃ l : ℕ → ℕ, efficient unary unary l ∧
  ∀ w, (f w).length = l w.length

def tcs7274 : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) →
  ∃ g, oneWay true true g ∧ lengthRegular g ∧ ncUniform g

def tcs6546 : Prop := (∃ f, oneWay true true f ∧ lengthRegular f) →
  ∃ (m : ℕ → ℕ) (gen : Sampler ℕ Word) (eval : DecInput → Word), efficient unary unary m ∧ fastSampler unary id gen ∧
  efficient encDec id eval ∧ (∀ n, m n ≥ n) ∧
  (∀ n, n ≥ 1 → ∀ r : Cube (randLen gen unary n), let pk := gen.sample n (List.ofFn r)
    let F := fun (x : Cube (m n)) => eval (n,pk,List.ofFn x)
    (∀ x, (F x).length = m n) ∧ Function.Injective F) ∧
  ∀ I : Sampler Word Word, fastSampler id id I → ∀ ad, adviceOK ad → negligible (fun n =>
    mean gen unary n (fun pk => dollars (m n) (fun x => let y := eval (n,pk,List.ofFn x)
      mean I id (tuple [unary n,pk,y,ad n]) (fun z => indicator (z.length = m n ∧ eval (n,pk,z) = y)))))

def tcs6547 : Prop := (∃ f, oneWay true true f) →
  ∃ (gen : Sampler ℕ Word) (hash : DecInput → Word), fastSampler unary id gen ∧ efficient encDec id hash ∧
  (∀ n, n ≥ 1 → ∀ r : Cube (randLen gen unary n), ∀ x : Cube (2*n),
    (hash (n, gen.sample n (List.ofFn r), List.ofFn x)).length = n) ∧
  ∀ D : Sampler Word (Word × Word), fastSampler id encPair D → ∀ ad, adviceOK ad → negligible (fun n =>
    mean gen unary n (fun pk => mean D id (tuple [unary n, pk, ad n]) (fun z => indicator
      (z.1 ≠ z.2 ∧ z.1.length = 2*n ∧ z.2.length = 2*n ∧ hash (n,pk,z.1) = hash (n,pk,z.2)))))

def tv {m} (p q : Cube m → ℝ) := (∑ z, |p z-q z|)/2
def law (C : BC) (m : ℕ) (z : Cube m) := frac (fun r : Cube C.inputs => C.run (List.ofFn r) = List.ofFn z)
/-- Charge all random input nodes, including unused ones, in the sampling-circuit description. -/
def samplingCode (c : BC) : Word := unary c.inputs ++ [false] ++ c.code

def tcs7272 : Prop := ∃ red : Word → Word, FP red ∧ ∀ X Y : BC, X.valid → Y.valid →
  X.outputs.length = Y.outputs.length → ∃ Z : BC, Z.valid ∧ samplingCode Z = red (tuple [samplingCode X,samplingCode Y]) ∧
  let m := Z.outputs.length; let s := X.outputs.length
  m ≥ 3 ∧ (tv (law X s) (law Y s) < 1/3 → tv (law Z m) (fun _ => (2:ℝ)^(-(m:ℤ))) < 1/(m:ℝ)) ∧
  (tv (law X s) (law Y s) > 2/3 → tv (law Z m) (fun _ => (2:ℝ)^(-(m:ℤ))) > 1-1/(m:ℝ))
end
end Atlas500.B
