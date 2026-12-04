import GroupA.More

namespace AtlasA
inductive Ranked where | node (label : Nat) (kids : List Ranked)
inductive Ranked.ok (r : List Nat) : Ranked → Prop where
  | node {a ts} : r[a]?=some ts.length → (∀ t ∈ ts, Ranked.ok r t) → Ranked.ok r (.node a ts)
inductive Macro where | par (j : Nat) | cons (a : Nat) (args : List Macro) | call (q child : Nat) (args : List Macro)
def Macro.code : Macro → Bits
  | .par j => codeNat 0 ++ codeNat j
  | .cons a es => codeNat 1 ++ codeNat a ++ codeNat es.length ++ (es.map Macro.code).flatten
  | .call q i es => codeNat 2 ++ [q,i,es.length].flatMap codeNat ++ (es.map Macro.code).flatten
inductive Macro.legal (out ports : List Nat) (children params : Nat) : Macro → Prop where
  | par {j} : j<params → Macro.legal out ports children params (.par j)
  | cons {a xs} : out[a]?=some xs.length → (∀ x ∈ xs, Macro.legal out ports children params x) →
    Macro.legal out ports children params (.cons a xs)
  | call {q i xs} : ports[q]?=some xs.length → i<children → (∀ x ∈ xs, Macro.legal out ports children params x) →
    Macro.legal out ports children params (.call q i xs)
structure MTT (src dst : List Nat) where
  ports : List Nat
  start : Fin ports.length
  root : ports[start]=0
  rules : Fin ports.length → Fin src.length → Option Macro
  valid : ∀ q a e, rules q a=some e → e.legal dst ports src[a] ports[q]
def MTT.code {src dst} (A : MTT src dst) := tuple [natListCode src,natListCode dst,natListCode A.ports,codeNat A.start.val,
  (List.ofFn fun q => (List.ofFn fun a => (A.rules q a).elim [false] (fun e => true::e.code)).flatten).flatten]
def MTT.applyRule {src dst} (A : MTT src dst) (q : Nat) (t : Ranked) :=
  match t with | .node a ts => if h : q<A.ports.length ∧ a<src.length then
    (A.rules ⟨_,h.1⟩ ⟨_,h.2⟩).map fun e => (ts,e) else none
def MTT.eval {src dst} (A : MTT src dst) : Nat → List Ranked → List Ranked → Macro → Option Ranked
  | 0,_,_,_ => none
  | f+1,ts,env,e => match e with
    | .par j => env[j]?
    | .cons a xs => (xs.mapM (A.eval f ts env)).map (.node a)
    | .call q i xs => do
      let us ← xs.mapM (A.eval f ts env)
      let t ← ts[i]?
      let (kids,rule) ← A.applyRule q t
      A.eval f kids us rule
def MTT.result {src dst} (A : MTT src dst) (t u : Ranked) := ∃ ts e fuel, A.applyRule A.start.val t=some (ts,e) ∧ A.eval fuel ts [] e=some u
def TCS6563 := Recursive fun x => ∃ (src dst : List Nat) (A B : MTT src dst), x=pair A.code B.code ∧
  ∀ t, Ranked.ok src t → ∀ u, A.result t u ↔ B.result t u

inductive Sty where | base | arr (a b : Sty) deriving DecidableEq
def Sty.args : Sty → List Sty | .base => [] | .arr a b => a::b.args
def Sty.code : Sty → Bits | .base => [false] | .arr a b => true::(a.code++b.code)
inductive SExpr where | var (i : Nat) | nonterm (q : Nat) | con (a : Nat) | app (u v : SExpr)
def SExpr.code : SExpr → Bits
  | .var i => [false,false]++codeNat i | .nonterm q => [false,true]++codeNat q
  | .con a => [true,false]++codeNat a | .app u v => [true,true]++u.code++v.code
def SExpr.ty (src : List Nat) (types context : List Sty) : SExpr → Option Sty
  | .var i => context[i]? | .nonterm q => types[q]?
  | .con a => src[a]?.map fun n => (List.replicate n Sty.base).foldr Sty.arr Sty.base
  | .app u v => do let (.arr a b) ← u.ty src types context | none
                    let c ← v.ty src types context
                    if c=a then some b else none
def SExpr.subs (args : List SExpr) : SExpr → SExpr
  | .var i => args.getD i (.var i) | .app u v => .app (u.subs args) (v.subs args) | e => e
structure Scheme (src : List Nat) where
  types : List Sty
  start : Fin types.length
  ground : types[start]=.base
  rule : Fin types.length → SExpr
  typed : ∀ q, (rule q).ty src types types[q].args=some .base
def Scheme.code {src} (G : Scheme src) := tuple [natListCode src,tuple (G.types.map Sty.code),codeNat G.start.val,
  tuple (List.ofFn fun q => (G.rule q).code)]
def Scheme.step {src} (G : Scheme src) (a b : SExpr) := ∃ (q : Fin G.types.length) (args : List SExpr),
  args.length=G.types[q].args.length ∧ a=args.foldl SExpr.app (.nonterm q.val) ∧ b=(G.rule q).subs args
def Scheme.expose {src} (G : Scheme src) (e : SExpr) (a : Nat) (ts : List SExpr) :=
  src[a]?=some ts.length ∧ Relation.ReflTransGen G.step e (ts.foldl SExpr.app (.con a))
def Scheme.visible {src} (G : Scheme src) : SExpr → List Nat → Nat → Prop
  | e,[],a => ∃ ts, G.expose e a ts
  | e,i::is,a => ∃ b ts u, G.expose e b ts ∧ ts[i]?=some u ∧ G.visible u is a
def TCS6582 := Recursive fun x => ∃ (src : List Nat) (G H : Scheme src), x=pair G.code H.code ∧
  ∀ path a, G.visible (.nonterm G.start.val) path a ↔ H.visible (.nonterm H.start.val) path a

inductive BTree (α : Type) where | leaf (v : α) | fork (v : α) (l r : BTree α)
def blankR {α β} : BTree α → BTree (Option α × Option β)
  | .leaf v => .leaf (some v,none) | .fork v l r => .fork (some v,none) (blankR l) (blankR r)
def blankL {α β} : BTree β → BTree (Option α × Option β)
  | .leaf v => .leaf (none,some v) | .fork v l r => .fork (none,some v) (blankL l) (blankL r)
def convol {α β} : BTree α → BTree β → BTree (Option α × Option β)
  | .leaf u,.leaf v => .leaf (u,v)
  | .leaf u,.fork v l r => .fork (u,v) (blankL l) (blankL r)
  | .fork u l r,.leaf v => .fork (u,v) (blankR l) (blankR r)
  | .fork u l r,.fork v l' r' => .fork (u,v) (convol l l') (convol r r')
structure BottomUp (α : Type) (n : Nat) where
  leaf : α → Fin n → Bool
  fork : α → Fin n → Fin n → Fin n → Bool
  final : Fin n → Bool
def BottomUp.run {α n} (A : BottomUp α n) : BTree α → Fin n → Prop
  | .leaf a,q => A.leaf a q=true | .fork a l r,q => ∃ u v, A.fork a u v q=true ∧ A.run l u ∧ A.run r v
def BottomUp.accept {α n} (A : BottomUp α n) (t : BTree α) := ∃ q, A.final q=true ∧ A.run t q
def BottomUp.code {α n} (A : BottomUp α n) (alph : List α) := codeNat n ++ List.ofFn A.final ++ (alph.flatMap fun a =>
  List.ofFn (A.leaf a) ++ (List.ofFn fun i => (List.ofFn fun j => List.ofFn (A.fork a i j)).flatten).flatten)
structure Presentation (a : Nat) where
  n : Nat
  m : Nat
  domain : BottomUp (Fin a) n
  order : BottomUp (Option (Fin a) × Option (Fin a)) m
def Presentation.code {a} (A : Presentation a) :=
  let letters := none::(List.finRange a).map some
  codeNat a ++ pair (A.domain.code (List.finRange a)) (A.order.code (letters.flatMap fun i => letters.map (i,·)))
def Presentation.D {a} (A : Presentation a) := {t : BTree (Fin a) // A.domain.accept t}
def Presentation.lt {a} (A : Presentation a) (x y : A.D) := A.order.accept (convol x.val y.val)
def Presentation.well {a} (A : Presentation a) := (∀ x, ¬A.lt x x) ∧ (∀ x y z, A.lt x y → A.lt y z → A.lt x z) ∧
  (∀ x y, x≠y → A.lt x y ∨ A.lt y x) ∧ ∀ S : Set A.D, S.Nonempty → ∃ x ∈ S, ∀ y ∈ S, ¬ A.lt y x
def TCS7412 := ∃ (M : TM), Deterministic M ∧ ∀ (a b : Nat) (A : Presentation a) (B : Presentation b), A.well → B.well →
  ∃ t r, M.exec (pair A.code B.code) (fun _=>false) t (initial M)=some r ∧
    (r.yes=true ↔ ∃ f : A.D ≃ B.D, ∀ x y, A.lt x y ↔ B.lt (f x) (f y))
end AtlasA
