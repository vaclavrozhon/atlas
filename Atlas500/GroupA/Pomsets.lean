import GroupA.Models

namespace AtlasA.CKA
inductive E (a : Nat) | zero | one | letter (i : Fin a) | add (x y : E a) | prod (par : Bool) (x y : E a)
                      | iter (par : Bool) (x : E a)
def E.code {a} : E a → Bits
  | .zero => codeNat 0 | .one => codeNat 1 | .letter i => codeNat 2++codeNat i.val
  | .add x y => codeNat 3++x.code++y.code | .prod b x y => codeNat 4++[b]++x.code++y.code | .iter b x => codeNat 5++[b]++x.code
def E.sub {a} (f : Fin a → E a) : E a → E a
  | .zero => .zero | .one => .one | .letter i => f i | .add x y => .add (x.sub f) (y.sub f)
  | .prod b x y => .prod b (x.sub f) (y.sub f) | .iter b x => .iter b (x.sub f)
inductive SP (a : Nat) | nil | leaf (v : Fin a) | prod (par : Bool) (l r : SP a)
def SP.events {a} : SP a → List (Bits × Fin a)
  | .nil => [] | .leaf v => [([],v)] | .prod _ l r =>
    (l.events.map (fun (p,v) => (false::p,v)))++r.events.map (fun (p,v) => (true::p,v))
def SP.before {a} : SP a → Bits → Bits → Prop
  | .prod par l r,i::is,j::js => if i=j then if i then r.before is js else l.before is js else par=false ∧ i=false
  | _,_,_ => False
def refines {a} (P Q : SP a) := ∃ e : Fin Q.events.length ≃ Fin P.events.length,
  (∀ i, (Q.events[i]).2=(P.events[e i]).2) ∧ ∀ i j, Q.before Q.events[i].1 Q.events[j].1 →
    P.before P.events[e i].1 P.events[e j].1
def meaning {a} : E a → SP a → Prop
  | .zero,_ => False | .one,p => p=.nil | .letter i,p => p=.leaf i
  | .add x y,p => meaning x p ∨ meaning y p
  | .prod b x y,p => ∃ l r, p=.prod b l r ∧ meaning x l ∧ meaning y r
  | .iter b x,p => ∃ ps : List (SP a), (∀ q ∈ ps, meaning x q) ∧ p=ps.foldr (.prod b) .nil
def leSemantic {a} (x y : E a) := ∀ p, meaning x p → ∃ q, meaning y q ∧ refines p q
inductive Der {a} : E a → E a → Prop
  | refl (x) : Der x x
  | sym {x y} : Der x y → Der y x
  | trans {x y z} : Der x y → Der y z → Der x z
  | subst {x y} (f) : Der x y → Der (E.sub f x) (E.sub f y)
  | plus {x y u v} : Der x y → Der u v → Der (.add x u) (.add y v)
  | mul {x y u v} (b) : Der x y → Der u v → Der (.prod b x u) (.prod b y v)
  | star {x y} (b) : Der x y → Der (.iter b x) (.iter b y)
  | addAssoc (x y z) : Der (.add (.add x y) z) (.add x (.add y z))
  | addComm (x y) : Der (.add x y) (.add y x)
  | idem (x) : Der (.add x x) x
  | addZero (x) : Der (.add x .zero) x
  | assoc (b x y z) : Der (.prod b (.prod b x y) z) (.prod b x (.prod b y z))
  | leftOne (b x) : Der (.prod b .one x) x
  | rightOne (b x) : Der (.prod b x .one) x
  | leftZero (b x) : Der (.prod b .zero x) .zero
  | rightZero (b x) : Der (.prod b x .zero) .zero
  | distL (b x y z) : Der (.prod b (.add x y) z) (.add (.prod b x z) (.prod b y z))
  | distR (b x y z) : Der (.prod b x (.add y z)) (.add (.prod b x y) (.prod b x z))
  | unfoldL (b x) : Der (.add .one (.prod b x (.iter b x))) (.iter b x)
  | unfoldR (b x) : Der (.add .one (.prod b (.iter b x) x)) (.iter b x)
  | indL (b x y) : Der (.add (.prod b x y) y) y → Der (.add (.prod b (.iter b x) y) y) y
  | indR (b x y) : Der (.add (.prod b y x) y) y → Der (.add (.prod b y (.iter b x)) y) y
  | parComm (x y) : Der (.prod true x y) (.prod true y x)
  | interchange (x y z w) : Der (.add (.prod false (.prod true x z) (.prod true y w))
      (.prod true (.prod false x y) (.prod false z w))) (.prod true (.prod false x y) (.prod false z w))
def TCS6359 (decidableAnswer completeAnswer : Bool) :=
  (decidableAnswer=true ↔ Recursive (fun z => ∃ (a : Nat) (x y : E a), z=codeNat a++pair x.code y.code ∧ leSemantic x y)) ∧
  (completeAnswer=true ↔ ∀ (a : Nat) (x y : E a), leSemantic x y → Der (.add x y) y)

/-- Decidability of refinement for terms with both iterations. The machine reads
the alphabet size followed by a pair of coded expressions and rejects malformed inputs. -/
def semanticOrderDecidable : Prop :=
  Recursive (fun z => ∃ (a : Nat) (x y : E a),
    z = codeNat a ++ pair x.code y.code ∧ leSemantic x y)

theorem semanticOrderDecidable_iff :
    semanticOrderDecidable ↔ ∃ completeAnswer, TCS6359 true completeAnswer := by
  classical
  let C := ∀ (a : Nat) (x y : E a), leSemantic x y → Der (.add x y) y
  constructor
  · intro h
    exact ⟨decide C, ⟨fun _ => h, fun _ => rfl⟩, decide_eq_true_iff⟩
  · rintro ⟨_, h, _⟩
    exact h.mp rfl
end AtlasA.CKA
