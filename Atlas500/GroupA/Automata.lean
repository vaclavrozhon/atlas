import GroupA.Finite

namespace AtlasA
abbrev Word (a : Nat) := List (Fin a)
abbrev Language (a : Nat) := Word a → Prop
def wordCode {a} (w : Word a) := tuple (w.map fun x => bin x.val)
def natListCode (w : List Nat) := tuple (w.map bin)
structure DFA (a n : Nat) where
  initial : Fin n
  step : Fin n → Fin a → Fin n
  final : Fin n → Bool
def DFA.accepts {a n} (D : DFA a n) (w : Word a) := D.final (w.foldl D.step D.initial) = true
def DFA.code {a n} (D : DFA a n) := codeNat a ++ codeNat n ++ codeNat D.initial.val ++
  (List.ofFn fun q => (List.ofFn fun s => codeNat (D.step q s).val).flatten).flatten ++ List.ofFn D.final

def TCS0154 := ∃ C : Nat, ∀ (n : Nat), 1≤n → ∀ u v : Word 2, u.length=n → v.length=n → u≠v →
  ∃ (m : Nat) (D : DFA 2 m), m ≤ C*logSize n ∧ ¬ (D.accepts u ↔ D.accepts v)

inductive GReg (a : Nat)
  | empty | eps | letter (x : Fin a) | union (e f : GReg a) | cat (e f : GReg a)
  | neg (e : GReg a) | star (e : GReg a)
def GReg.lang {a} : GReg a → Language a
  | .empty => fun _ => False | .eps => fun w => w=[] | .letter x => fun w => w=[x]
  | .union e f => fun w => e.lang w ∨ f.lang w
  | .cat e f => fun w => ∃ u v, w=u++v ∧ e.lang u ∧ f.lang v
  | .neg e => fun w => ¬ e.lang w
  | .star e => fun w => ∃ parts : List (Word a), w=parts.flatten ∧ ∀ p ∈ parts, e.lang p
def GReg.depth {a} : GReg a → Nat
  | .empty | .eps | .letter _ => 0 | .union e f | .cat e f => max e.depth f.depth
  | .neg e => e.depth | .star e => e.depth+1
def TCS6559 := ∃ (a n : Nat) (D : DFA a n), 0<a ∧ ∀ e : GReg a, (∀ w, D.accepts w ↔ e.lang w) → 2≤e.depth

def concatLang {a} (xs : List (Language a)) (w : Word a) :=
  ∃ parts : List (Word a), List.Forall₂ (fun L u => L u) xs parts ∧ parts.flatten=w
def marked {a} (first : Language a) (tail : List (Fin a × Language a)) :=
  concatLang (first :: tail.flatMap fun (c,L) => [fun w => w=[c], L])
inductive BoolClose {a} (C : Language a → Prop) : Language a → Prop
  | base {L} : C L → BoolClose C L
  | neg {L} : BoolClose C L → BoolClose C (fun w => ¬ L w)
  | disj {L K} : BoolClose C L → BoolClose C K → BoolClose C (fun w => L w ∨ K w)
def dotDepth {a} : Nat → Language a → Prop
  | 0, L => L = (fun _ => False) ∨ L = (fun w => w=[]) ∨ L = (fun w => w≠[]) ∨ L = (fun _ => True)
  | k+1, L => BoolClose (fun K => ∃ ps : List (Language a × List (Fin a × Language a)),
      (∀ p ∈ ps, dotDepth k p.1 ∧ ∀ e ∈ p.2, dotDepth k e.2) ∧ K = fun w => ∃ p ∈ ps, marked p.1 p.2 w) L
def TCS6561 := ∀ k, Recursive fun x => ∃ (a n : Nat) (D : DFA a n), 0<a ∧ x=D.code ∧ dotDepth k D.accepts

inductive Mark (a : Nat) | left | char (x : Fin a) | right deriving DecidableEq
def onTape {a} (w : Word a) (p : Nat) : Mark a :=
  if p=0 then .left else match w[p-1]? with | none => .right | some c => .char c
structure Heads (a n h : Nat) where
  start : Fin n
  final : Fin n → Bool
  table : Fin n → (Fin h → Mark a) → Fin n → (Fin h → Motion) → Prop
def Heads.det {a n h} (A : Heads a n h) := ∀ q chars u v i j,
  A.table q chars u i → A.table q chars v j → u=v ∧ i=j
abbrev HeadConf (n h : Nat) := Fin n × (Fin h → Nat)
def Heads.next {a n h} (A : Heads a n h) (w : Word a) (s t : HeadConf n h) :=
  ∃ d, A.table s.1 (fun i => onTape w (s.2 i)) t.1 d ∧
    ∀ i, ((t.2 i : Nat) : Int) = shift (s.2 i) (d i) ∧ t.2 i≤w.length+1
def Heads.lang {a n h} (A : Heads a n h) (start : Nat) (requireStuck : Bool) (w : Word a) :=
  let step := fun s t => (requireStuck=true ∨ A.final s.1=false) ∧ A.next w s t
  ∃ t, Relation.ReflTransGen step (A.start, fun _ => start) t ∧ A.final t.1=true ∧
    (requireStuck=true → ¬ ∃ u, A.next w t u)
def TCS6560 := ∃ C k : Nat, 1≤C ∧ 1≤k ∧ ∀ (a n : Nat) (A : Heads a n 1), 0<a →
  ∃ (m : Nat) (D : Heads a m 1), D.det ∧ m≤C*(n+1)^k ∧ ∀ w, A.lang 0 false w ↔ D.lang 0 false w
def TCS7410 := ∃ (a n : Nat) (A : Heads a n 2), 0<a ∧ ∀ (m : Nat) (D : Heads a m 2),
  D.det → ¬ (∀ w, A.lang 1 true w ↔ D.lang 1 true w)

abbrev Sym (a r : Nat) := Fin a ⊕ Fin r
abbrev Pattern (a r : Nat) := List (Sym a r)
def scode {a r} : Sym a r → Nat | .inl i => i.val+1 | .inr j => a+j.val+1
def subst {a r} (σ : Fin r → Word a) (p : Pattern a r) := p.flatMap fun s => s.elim (fun c => [c]) σ
def patternCode {a r} (p : Pattern a r) := natListCode (p.map scode)
structure CFG (a r : Nat) where
  start : Fin r
  rules : List (Fin r × Pattern a r)
inductive Tree (a : Nat) where | leaf (x : Fin a) | node (v : Nat) (kids : List (Tree a))
def fitsCFG {a r} (G : CFG a r) : Sym a r → Tree a → Word a → Prop
  | .inl c, t, w => t=.leaf c ∧ w=[c]
  | .inr i, .node v kids, w => i.val=v ∧ ∃ (rhs : Pattern a r) (parts : List (Word a)), (i,rhs) ∈ G.rules ∧
    w=parts.flatten ∧ parts.length=kids.length ∧ rhs.length=kids.length ∧
    ∀ (j : Nat) (hj : j<kids.length), ∃ s u, rhs[j]?=some s ∧ parts[j]?=some u ∧ fitsCFG G s (kids[j]) u
  | .inr _, .leaf _, _ => False
termination_by _ t _ => sizeOf t
decreasing_by have := List.sizeOf_lt_of_mem (List.getElem_mem hj); simp_wf; omega
def CFG.lang {a r} (G : CFG a r) (w : Word a) := ∃ t, fitsCFG G (.inr G.start) t w
def CFG.unamb {a r} (G : CFG a r) := ∀ w t u, fitsCFG G (.inr G.start) t w → fitsCFG G (.inr G.start) u w → t=u
def CFG.code {a r} (G : CFG a r) := codeNat a ++ codeNat r ++ codeNat G.start.val ++
  tuple (G.rules.map fun (v,p) => codeNat v.val ++ patternCode p)
def TCS0164 := ∃ L, Recursive L ∧ ∀ (a r s : Nat) (G : CFG a r) (H : CFG a s),
  G.unamb → H.unamb → (L (pair G.code H.code) ↔ ∀ w, G.lang w ↔ H.lang w)
def primitive {a} (w : Word a) := w≠[] ∧ ¬ ∃ (u : Word a) (k : Nat), u≠[] ∧ 2≤k ∧ (List.replicate k u).flatten=w
def TCS0167 := ∀ (a r : Nat) (G : CFG a r), 2≤a → ¬ ∀ w, G.lang w ↔ primitive w

structure ConjGram (a r : Nat) where
  start : Fin r
  rules : List (Fin r × List (Pattern a r))
  valid : ∀ p ∈ rules, p.2≠[]
def ConjGram.approx {a r} (G : ConjGram a r) : Nat → Fin r → Language a
  | 0, _, _ => False
  | d+1, i, w => ∃ ps, (i,ps) ∈ G.rules ∧ ∀ p ∈ ps, concatLang
      (p.map fun s => s.elim (fun c u => u=[c]) (G.approx d)) w
def ConjGram.lang {a r} (G : ConjGram a r) (w : Word a) := ∃ d, G.approx d G.start w
def TCS7406 := ∀ (a r : Nat) (G : ConjGram a r), ∃ (s : Nat) (H : ConjGram a s), ∀ w, H.lang w ↔ ¬ G.lang w

def ca {a r} (f : (Fin (2*r+1) → Fin a) → Fin a) (x : Int → Fin a) (i : Int) :=
  f fun j => x (i-r+j.val)
def TCS7409 := ∀ (a r : Nat) (f : (Fin (2*r+1) → Fin a) → Fin a), 0<a → Function.Surjective (ca f) →
  ∀ w : Word a, ∃ (x : Int → Fin a) (p : Nat), 0<p ∧ (ca f)^[p] x=x ∧ ∀ i : Fin w.length, x i.val=w[i]

structure NFA (a n : Nat) where
  start : Fin n → Bool
  finish : Fin n → Bool
  step : Fin n → Fin a → Fin n → Bool
def NFA.run {a n} (A : NFA a n) (w : Word a) (p : Fin (w.length+1) → Fin n) :=
  A.start (p 0)=true ∧ A.finish (p (Fin.last _))=true ∧ ∀ i : Fin w.length, A.step (p i.castSucc) w[i] (p i.succ)=true
def NFA.lang {a n} (A : NFA a n) (w : Word a) := ∃ p, A.run w p
def TCS0128 := ∃ d : Nat, d≥1 ∧ ∀ N ≥ 1, ∃ n ≥ N, ∃ (s : Nat) (A : NFA 2 s), s≥1 ∧ s≤n ∧
  (∀ w p q, A.run w p → A.run w q → p=q) ∧ ∀ (m : Nat) (B : NFA 2 m),
    (∀ w, B.lang w ↔ ¬ A.lang w) → 2^n≤m^d

def TCS7408 := Recursive fun x => ∃ (p : List Nat) (k : Nat), x=pair (natListCode p) (bin k) ∧ 2≤k ∧ p≠[] ∧
  ∃ w : Nat → Fin k, ∀ (h : Nat → Word k), (∀ i ∈ p, h i≠[]) → ∀ j : Nat,
    (List.range (p.flatMap h).length).map (fun t => w (j+t)) ≠ p.flatMap h
def TCS6644 := Recursive fun x => ∃ (a : Nat) (l r : Word a), 0<a ∧ x=codeNat a ++ pair (wordCode l) (wordCode r) ∧
  ¬ ∃ w : Nat → Word a, ∀ n, ∃ u v, w n=u++l++v ∧ w (n+1)=u++r++v
end AtlasA
