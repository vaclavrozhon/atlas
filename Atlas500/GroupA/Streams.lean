import GroupA.Trees

namespace AtlasA.Stream
attribute [local instance] Classical.propDecidable
inductive SMove | hold | read | rewind
inductive Op (Q Γ I : Type)
  | halt
  | go (q : Q) (par : Motion) (stream : SMove) (write : I → Γ) (move : I → Motion) (emit : Option Bool)
structure Machine where
  states : Nat
  alphabet : Nat
  tapes : Nat
  table : Fin (states+1) → InSym → InSym → (Fin tapes → Fin (alphabet+1)) → Bool →
    Op (Fin (states+1)) (Fin (alphabet+1)) (Fin tapes)
structure St (M : Machine) where
  q : Fin (M.states+1)
  par : Int
  cursor : Nat
  passes : Nat
  h : Fin M.tapes → Int
  lo : Fin M.tapes → Int
  hi : Fin M.tapes → Int
  cells : Fin M.tapes → Int → Fin (M.alphabet+1)
  out : Bits
  done : Bool
def start (M : Machine) : St M := ⟨0,0,0,1,fun _=>0,fun _=>0,fun _=>0,fun _ _=>0,[],false⟩
def used {M} (s : St M) (countOut : Bool) :=
  M.states.log2+1 + (List.ofFn (fun i => (s.hi i-s.lo i+1).toNat)).sum * (M.alphabet.log2+1) +
    if countOut then s.out.length else 0
def step {M} (params input : Bits) (coin : Bool) (s : St M) : St M := if s.done then s else
  match M.table s.q (symbolAt params s.par) (symbolAt input s.cursor) (fun i => s.cells i (s.h i)) coin with
  | .halt => {s with done := true}
  | .go q p a w m e =>
    let h := fun i => shift (s.h i) (m i)
    let (cursor,passes) := match a with
      | .hold => (s.cursor,s.passes) | .read => (min (input.length+1) (s.cursor+1),s.passes)
      | .rewind => if s.cursor=input.length+1 then (0,s.passes+1) else (s.cursor,s.passes)
    {q,par := max 0 (min ((params.length+1 : Nat) : Int) (shift s.par p)),cursor,passes,h
     lo := fun i => min (s.lo i) (h i), hi := fun i => max (s.hi i) (h i),
     cells := fun i j => if s.h i=j then w i else s.cells i j,
     out := match e with | none => s.out | some b => b::s.out, done := false}
def atTime (M : Machine) (params input : Bits) (coins : Nat → Bool) : Nat → St M
  | 0 => start M | t+1 => step params input (coins t) (atTime M params input coins t)
def resource (M : Machine) (params input : Bits) (s p : Nat) (countOut : Bool) :=
  ∀ coins t, let r := atTime M params input coins t; used r countOut ≤ s ∧ r.passes≤p
def halts (M : Machine) (params input : Bits) (ok : Bits → Prop) := ∀ coins,
  ∃ t, let r := atTime M params input coins t; r.done=true ∧ ok r.out.reverse
/-- A final output is written only once the last pass has reached its right
endmarker. Once any output is present the machine cannot return to the stream. -/
def finalOutput (M : Machine) (params input : Bits) :=
  ∀ coins t, let r := atTime M params input coins t
    (r.done=true ∨ r.out≠[]) → r.cursor=input.length+1
noncomputable def prob (M : Machine) (params input : Bits) (ok : Bits → Prop) : ℝ :=
  sSup (Set.range fun t : Nat => (((allBits t).countP fun c => decide (
    let r := atTime M params input (fun i => c.getD i false) t
    r.done=true ∧ ok r.out.reverse)) : ℝ)/2^t)
def edgeBits {n} (es : List (Fin n × Fin n)) := es.flatMap fun (u,v) => codeNat u.val++codeNat v.val
def TCS6556 := ∃ (A : Machine) (C a b : Nat), ∀ (n : Nat) (g : Graph n) (s t : Fin n) (es : List (Fin n × Fin n)),
  2≤n → s≠t → (∀ i, g i i=false) → es.Perm (arcList g) →
  let args := natListCode [n,s.val,t.val]; let x:=edgeBits es
  resource A args x (C*n*logSize n^a) (C*logSize n^b) true ∧
    finalOutput A args x ∧ halts A args x (fun y => ∃ b, y=[b]) ∧
    prob A args x (fun y => y=[decide (reachable g s t)])≥2/3

noncomputable def lis (xs : List Nat) := sSup {k : Nat | ∃ ys : List Nat, ys.Sublist xs ∧ ys.Pairwise (·<·) ∧ ys.length=k}
def validSeq (n : Nat) (xs : List Nat) := xs.length=n ∧ ∀ i ∈ xs, 1 ≤ i ∧ i ≤ n
def lisGood (A : Machine) := ∀ n ≥ 1, ∀ xs, validSeq n xs →
  let x := natListCode xs; let args:=bin n
  finalOutput A args x ∧ halts A args x (fun y => ∃ k, y=bin k) ∧
    (∀ coins t, (atTime A args x coins t).passes=1) ∧
    prob A args x (fun y => ∃ k : Nat, y=bin k ∧ k≤lis xs ∧ lis xs≤2*k)≥2/3
def lisSpace (A : Machine) (n : Nat) (s : Nat) := ∀ xs, validSeq n xs → resource A (bin n) (natListCode xs) s 1 true
def TCS0969 (f : Nat → ℝ) :=
  (∃ (A : Machine) (C : ℝ) (N : Nat), lisGood A ∧ 0<C ∧ ∀ n ≥ max 1 N, ∃ s, lisSpace A n s ∧ s≤C*f n) ∧
  ∀ A, lisGood A → ∃ (c : ℝ) (N : Nat), 0<c ∧ ∀ n ≥ max 1 N, ∀ s, lisSpace A n s → c*f n≤s

/-- The task asks for an asymptotic answer: changing finitely many values
of a submitted rate, including at small n where log n may vanish, is harmless. -/
theorem lis_rate_eventually {f g : Nat → ℝ} {m : Nat}
    (same : ∀ n ≥ m, f n=g n) (answer : TCS0969 f) : TCS0969 g := by
  obtain ⟨⟨A,C,N,ok,pos,upper⟩,lower⟩ := answer
  constructor
  · refine ⟨A,C,max N m,ok,pos,?_⟩
    intro n hn
    rw [←same n (by omega)]
    exact upper n (by omega)
  · intro B hb
    obtain ⟨c,N,pos,bound⟩ := lower B hb
    refine ⟨c,max N m,pos,?_⟩
    intro n hn
    rw [←same n (by omega)]
    exact bound n (by omega)

noncomputable def pointCost {d} (x y : Fin d → Nat) : ℝ := Real.sqrt (∑ i, ((x i : ℝ)-y i)^2)
noncomputable def mst {d n} (xs : Fin n → Fin d → Nat) := sInf {v : ℝ |
  ∃ g : Graph n, simple g ∧ connected g ∧ edges g+1=n ∧
    v=((undirectedList g).map fun (u,w) => pointCost (xs u) (xs w)).sum}
def TCS7376 := ∃ (A : Machine) (C K k : Nat), 1≤C ∧ 1≤K ∧ 1≤k ∧
  ∀ (n d Δ : Nat) (xs : Fin n → Fin d → Nat), 2≤n → 1≤d → 2≤Δ → Function.Injective xs →
    (∀ i j, xs i j≤Δ) →
    let args := natListCode [n,d,Δ]; let x := (List.ofFn fun i => (List.ofFn fun j => codeNat (xs i j)).flatten).flatten
    resource A args x (K*(d*logSize n*logSize Δ)^k) 1 false ∧
      finalOutput A args x ∧ halts A args x (fun y => ∃ q, y=ratCode q) ∧
      prob A args x (fun y => ∃ q : ℚ, y=ratCode q ∧ mst xs≤q ∧ (q:ℝ)≤C*mst xs)≥2/3

def matching {n} (g : Graph n) (es : List (Fin n × Fin n)) := es.Nodup ∧ (∀ e ∈ es, e ∈ undirectedList g) ∧
  (es.flatMap fun (i,j) => [i,j]).Nodup
noncomputable def biggest {n} (g : Graph n) := sSup {r | ∃ es, matching g es ∧ es.length=r}
def TCS7400 := ∃ (A : Machine) (g : Nat → Nat) (F : Bits → Bits) (k : Nat), Computed F ∧
  (∀ n ≥ 2, 1≤g n ∧ F (bin n)=bin (g n)) ∧ ∀ (n : Nat) (G : Graph n) (e : ℚ), n≥1 → simple G → 0<e → e≤1/2 →
    let args := pair (bin n) (ratCode e); let orders := (undirectedList G).permutations
    (∀ es ∈ orders, resource A args (edgeBits es) (g ⌈1/e⌉₊ * n*logSize n^k) 1 true ∧
      finalOutput A args (edgeBits es) ∧
      halts A args (edgeBits es) (fun y => ∃ out, matching G out ∧ y=edgeBits out)) ∧
    (orders.map fun es => prob A args (edgeBits es) (fun y => ∃ out, matching G out ∧ y=edgeBits out ∧
      (1-(e:ℝ))*biggest G ≤ out.length)).sum ≥ (2/3 : ℝ)*orders.length

noncomputable def walkP {n} (g : Graph n) (i j : Fin n) : ℝ := let d:=((List.finRange n).filter fun v => g i v).length
  if d=0 then (if i=j then 1 else 0) else (if g i j then 1/(d:ℝ) else 0)
noncomputable def law {n l} (g : Graph n) (s : Fin n) (p : Fin (l+1) → Fin n) :=
  if p 0=s then ∏ i : Fin l, walkP g (p i.castSucc) (p i.succ) else 0
def TCS0980 := ∃ (A : Machine) (C a b : Nat), ∀ (n l : Nat) (g : Graph n) (s : Fin n) (es : List (Fin n × Fin n)),
  1≤l → l≤n → es.Perm (arcList g) →
  let args := natListCode [n,l,s.val]; let x:=edgeBits es
  let outs := fun p : Fin (l+1) → Fin n => wordCode (List.ofFn p)
  resource A args x (C*n*logSize n^a) (C*logSize n^b) true ∧
  finalOutput A args x ∧ prob A args x (fun y => ∃ p, p 0=s ∧ y=outs p)=1 ∧
  (∑ p : Fin (l+1) → Fin n, |prob A args x (fun y => y=outs p) - law g s p|) ≤ 1/50

def charged (M : TM) (args : Bits) (budget : Nat) (out : Bits) :=
  ∃ r, M.exec args (fun _ => false) budget (initial M)=some r ∧ r.output=out ∧ r.work≤budget ∧ out.length≤budget
inductive MergeTree (n : Nat) where | leaf (x : Fin n) | node (a b : MergeTree n)
def MergeTree.leaves {n} : MergeTree n → List (Fin n) | .leaf i => [i] | .node a b => a.leaves++b.leaves
def MergeTree.join {n} (leaf : Fin n → Bits) (merge : Bits → Bits → Bits) : MergeTree n → Bits
  | .leaf i => leaf i | .node a b => merge (a.join leaf merge) (b.join leaf merge)
def TCS0998 := ∀ f : (n : Nat) → List (Fin n) → Bool,
  (∀ n ≥ 2, ∀ xs ys : List (Fin n), 0<xs.length → xs.length≤n → xs.Perm ys → f n xs=f n ys) →
  (∃ (M : TM) (C k : Nat), Deterministic M ∧ ∀ n ≥ 2, ∃ (s : Bits) (step : Bits → Fin n → Bits) (out : Bits → Bool),
    let b:=C*logSize n^k
    charged M (pair (bin n) [false,false]) b s ∧ ∀ xs : List (Fin n), xs.length≤n →
    let h:=xs.foldl step s
    (∀ i, xs.length<n → charged M (pair (bin n) ([false,true]++pair h (bin i.val))) b (step h i)) ∧
    (0<xs.length → out h=f n xs ∧ charged M (pair (bin n) ([true]++h)) b [out h])) →
  ∃ (M : TM) (C k : Nat), Deterministic M ∧ ∀ n ≥ 2, ∃ (leaf : Fin n → Bits) (merge : Bits → Bits → Bits) (dec : Bits → Bool),
    let b:=C*logSize n^k
    (∀ i, charged M (pair (bin n) ([false,false]++bin i.val)) b (leaf i)) ∧
    ∀ tr : MergeTree n, tr.leaves.length≤n →
    let h:=tr.join leaf merge
    (∀ a b', tr=.node a b' → charged M (pair (bin n) ([false,true]++pair (a.join leaf merge) (b'.join leaf merge))) b h) ∧
    dec h=f n tr.leaves ∧ charged M (pair (bin n) ([true]++h)) b [dec h]
/-- One randomized pass must return an integer between half the strict LIS and
the LIS, with probability at least two thirds for each fixed sequence. -/
def polylogSpaceLIS : Prop :=
  ∃ (A : Machine) (C k : Nat), 0 < C ∧ lisGood A ∧
    ∀ n ≥ 1, lisSpace A n (C * (logSize n)^k)
end AtlasA.Stream
