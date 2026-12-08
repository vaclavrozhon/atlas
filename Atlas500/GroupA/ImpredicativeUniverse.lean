import GroupA.Families

namespace AtlasA.Families
namespace DataUniverse
abbrev T := Term
def piT (A : T) (B : T → T) := op 0 [A,bind A B]
def lam (A : T) (B f : T → T) := op 1 [A,bind A B,bind A f]
def ap (A : T) (B : T → T) (f x : T) := op 2 [A,bind A B,f,x]
def sigT (A : T) (B : T → T) := op 3 [A,bind A B]
def mk (A : T) (B : T → T) (a b : T) := op 4 [A,bind A B,a,b]
def pr₁ (A : T) (B : T → T) (p : T) := op 5 [A,bind A B,p]
def pr₂ (A : T) (B : T → T) (p : T) := op 6 [A,bind A B,p]
def split (A : T) (B C : T → T) (d : T → T → T) (p : T) :=
  op 7 [A,bind A B,bind (sigT A B) C,bind A (fun a => bind (B a) (d a)),p]
def path (A a b : T) := op 8 [A,a,b]
def refl (A a : T) := op 9 [A,a]
def jElim (A a : T) (C : T → T → T) (d b p : T) :=
  op 10 [A,a,bind A (fun x => bind (path A a x) (C x)),d,b,p]
def emptyT := op 11 []
def unitT := op 13 []
def star := op 14 []
def unElim (P : T → T) (d z : T) := op 15 [bind unitT P,d,z]
def plus (A B : T) := op 16 [A,B]
def in₁ (A B a : T) := op 17 [A,B,a]
def in₂ (A B b : T) := op 18 [A,B,b]
def cases (A B : T) (C l r : T → T) (z : T) := op 19 [A,B,bind (plus A B) C,bind A l,bind B r,z]
def natT := op 20 []
def zeroT := op 21 []
def suc (n : T) := op 22 [n]
def nElim (C : T → T) (d : T) (f : T → T → T) (n : T) :=
  op 23 [bind natT C,d,bind natT (fun i => bind (C i) (f i)),n]
def U := op 24 []
def el (a : T) := op 25 [a]

def arrows (A B : T) := piT A (fun _ => B)
def applyTo (A B f a : T) := ap A (fun _ => B) f a
def fiber (A B f y : T) := sigT A (fun x => path B (applyTo A B f x) y)
def contr (A : T) := sigT A (fun c => piT A (fun x => path A c x))
def isEquiv (A B f : T) := piT B (fun y => contr (fiber A B f y))
def equiv (A B : T) := sigT (arrows A B) (fun f => isEquiv A B f)
def underlying (A B e : T) := pr₁ (arrows A B) (fun f => isEquiv A B f) e
def isPropT (A : T) := piT A (fun x => piT A (fun y => path A x y))
def pointwise (A : T) (B : T → T) (f g : T) := piT A (fun x => path (B x) (ap A B f x) (ap A B g x))
/-- Path induction with reflexivity mapped to pointwise reflexivity. -/
def happly (A : T) (B : T → T) (f g p : T) :=
  jElim (piT A B) f (fun g' _ => pointwise A B f g')
    (lam A (fun x => path (B x) (ap A B f x) (ap A B f x)) (fun x => refl (B x) (ap A B f x))) g p

def identityMap (A : T) := lam A (fun _ => A) id
def identityFiber (A y : T) := fiber A A (identityMap A) y
def fiberPoint (A y x p : T) := mk A (fun z => path A z y) x p
def fiberCenter (A y : T) := fiberPoint A y y (refl A y)
/-- The fiber of the identity over y contracts to (y,refl). Split a fiber
element (x,p), then induct on p : x=y, where the contraction is reflexivity. -/
def identityIsEquiv (A : T) :=
  lam A (fun y => contr (identityFiber A y)) fun y =>
    let F := identityFiber A y
    let c := fiberCenter A y
    let paths := fun z => piT F (fun u => path F z u)
    mk F paths c (lam F (fun u => path F c u) fun u =>
      split A (fun x => path A x y) (fun v => path F c v)
        (fun x p => jElim A x
          (fun b q => path (identityFiber A b) (fiberCenter A b) (fiberPoint A b x q))
          (refl (identityFiber A x) (fiberCenter A x)) y p) u)
def identityEquiv (A : T) := mk (arrows A A) (fun f => isEquiv A A f) (identityMap A) (identityIsEquiv A)
/-- The canonical code-path to equivalence map is J applied to the identity
equivalence, with no independent operation for a model to choose. -/
def idToEqv (a b p : T) := jElim U a (fun v _ => equiv (el a) (el v)) (identityEquiv (el a)) b p

abbrev Arity := Nat × List Spec × Option T
abbrev Eqn := List Spec × T × T
def t := Spec.type
def e := Spec.term
def p₁ (i : Nat) (x : T) := param i [x]
def p₂ (i : Nat) (x y : T) := param i [x,y]
def P (i : Nat) := param i []
def over := Spec.over

/-- Each entry lists the metavariables in binding order, followed by the result
type (none means a type former). Scoped inputs are interpreted over genuine
context extensions. Functoriality for every entry is imposed by operation. -/
def arities : List Arity :=
  let A := P 0; let B := p₁ 1; let C := p₁ 2
  let ab := [t,over A (fun _ => t)]
  let f := P 2; let g := P 3
  let Jmot := p₂ 2
  let Q := p₁ 0
  let A' := P 0; let B' := P 1
  let paths := path (piT A B) f g; let H := pointwise A B f g
  let codes := path U A' B'; let eqs := equiv (el A') (el B')
  [(0,ab,none), (1,ab++[over A (fun x => e (B x))],some (piT A B)),
   (2,ab++[e (piT A B),e A],some (B (P 3))), (3,ab,none),
   (4,ab++[e A,e (B (P 2))],some (sigT A B)),
   (5,ab++[e (sigT A B)],some A), (6,ab++[e (sigT A B)],some (B (pr₁ A B (P 2)))),
   (7,ab++[over (sigT A B) (fun _ => t),
      over A (fun x => over (B x) (fun y => e (C (mk A B x y)))), e (sigT A B)],some (C (P 4))),
   (8,[t,e A,e A],none), (9,[t,e A],some (path A (P 1) (P 1))),
   (10,[t,e A,over A (fun b => over (path A (P 1) b) (fun _ => t)),
      e (Jmot (P 1) (refl A (P 1))),e A,e (path A (P 1) (P 4))],some (Jmot (P 4) (P 5))),
   (11,[],none), (12,[over emptyT (fun _ => t),e emptyT],some (Q (P 1))),
   (13,[],none), (14,[],some unitT), (15,[over unitT (fun _ => t),e (Q star),e unitT],some (Q (P 2))),
   (16,[t,t],none), (17,[t,t,e A'],some (plus A' B')), (18,[t,t,e B'],some (plus A' B')),
   (19,[t,t,over (plus A' B') (fun _ => t),
     over A' (fun x => e (C (in₁ A' B' x))),over B' (fun y => e (C (in₂ A' B' y))),
     e (plus A' B')],some (C (P 5))),
   (20,[],none),(21,[],some natT),(22,[e natT],some natT),
   (23,[over natT (fun _ => t),e (Q zeroT),over natT (fun n => over (Q n) (fun _ => e (Q (suc n)))),
     e natT],some (Q (P 3))),
   (24,[],none),(25,[e U],none),
   (51,ab++[e (piT A B),e (piT A B)],some (isEquiv paths H (lam paths (fun _ => H) (happly A B f g)))),
   (53,[e U,e U],some (isEquiv codes eqs (lam codes (fun _ => eqs) (idToEqv A' B')))),
   (54,[t,e (isPropT A)],some U),
   (55,[t,e (isPropT A)],some (equiv A (el (op 54 [A,P 1])))),
   (56,[t,e (isPropT A)],some (isPropT (el (op 54 [A,P 1]))))]

def equations : List Eqn :=
  let A := P 0; let B := p₁ 1; let C := p₁ 2; let d := p₂ 3
  let ab := [t,over A (fun _ => t)]
  let Q := p₁ 0
  let A' := P 0; let B' := P 1
  let abcd := ab++[over (sigT A B) (fun _ => t),over A (fun x => over (B x) (fun y => e (C (mk A B x y))))]
  let sumArgs := [t,t,over (plus A' B') (fun _ => t),over A' (fun x => e (C (in₁ A' B' x))),over B' (fun x => e (C (in₂ A' B' x)))]
  let natArgs := [over natT (fun _ => t),e (Q zeroT),over natT (fun n => over (Q n) (fun _ => e (Q (suc n))))]
  [(ab++[over A (fun x => e (B x)),e A],ap A B (lam A B (p₁ 2)) (P 3),p₁ 2 (P 3)),
   (ab++[e (piT A B)],lam A B (fun x => ap A B (P 2) x),P 2),
   (ab++[e A,e (B (P 2))],pr₁ A B (mk A B (P 2) (P 3)),P 2),
   (ab++[e A,e (B (P 2))],pr₂ A B (mk A B (P 2) (P 3)),P 3),
   (abcd++[e A,e (B (P 4))],split A B C d (mk A B (P 4) (P 5)),d (P 4) (P 5)),
   ([t,e A,over A (fun b => over (path A (P 1) b) (fun _ => t)),e (p₂ 2 (P 1) (refl A (P 1)))],
     jElim A (P 1) (p₂ 2) (P 3) (P 1) (refl A (P 1)),P 3),
   ([over unitT (fun _ => t),e (Q star)],unElim Q (P 1) star,P 1),
   (sumArgs++[e A'],cases A' B' C (p₁ 3) (p₁ 4) (in₁ A' B' (P 5)),p₁ 3 (P 5)),
   (sumArgs++[e B'],cases A' B' C (p₁ 3) (p₁ 4) (in₂ A' B' (P 5)),p₁ 4 (P 5)),
   (natArgs,nElim Q (P 1) (p₂ 2) zeroT,P 1),
   (natArgs++[e natT],nElim Q (P 1) (p₂ 2) (suc (P 3)),p₂ 2 (P 3) (nElim Q (P 1) (p₂ 2) (P 3)))]

/-- For each code former, keep both directions of the specified decoding
isomorphism and make both inverse equations strict. Only the product domain
ranges over arbitrary ambient types. The dependent sum domain must be small. -/
structure Closure where
  tag : Nat
  inputs : List Spec
  actual : List T
  decoded : T
def closures : List Closure :=
  let A := P 0; let B := P 1; let F := p₁ 1
  [⟨26,[],[],emptyT⟩,⟨27,[],[],unitT⟩,⟨28,[],[],natT⟩,
   ⟨29,[e U,e U],[A,B],plus (el A) (el B)⟩,
   ⟨30,[e U,over (el A) (fun _ => e U)],[A,bind (el A) F],sigT (el A) (fun x => el (F x))⟩,
   ⟨31,[e U,e (el A),e (el A)],[A,B,P 2],path (el A) B (P 2)⟩,
   ⟨32,[t,over A (fun _ => e U)],[A,bind A F],piT A (fun x => el (F x))⟩]
def closedUnder {X} (M : CWF X) (c : Closure) :=
  let small := el (op c.tag c.actual)
  let f (x : T) := op (c.tag+100) (c.actual++[x])
  let g (x : T) := op (c.tag+200) (c.actual++[x])
  let x := P c.inputs.length
  operation M c.tag c.inputs (some U) ∧
  operation M (c.tag+100) (c.inputs++[e c.decoded]) (some small) ∧
  operation M (c.tag+200) (c.inputs++[e small]) (some c.decoded) ∧
  equation M (c.inputs++[e c.decoded]) (g (f x)) x ∧
  equation M (c.inputs++[e small]) (f (g x)) x

def TCS6112 : Prop := ∃ (X : Type) (M : CWF X), cwf M ∧
  (∀ v ∈ arities, operation M v.1 v.2.1 v.2.2) ∧
  (∀ v ∈ equations, equation M v.1 v.2.1 v.2.2) ∧
  (∀ v ∈ closures, closedUnder M v) ∧
  ¬ ∃ z, M.tm M.one (M.op 11 M.one []) z
end DataUniverse
end AtlasA.Families
