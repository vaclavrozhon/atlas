import GroupA.Network

namespace AtlasA
structure ForestMonoid (a n : Nat) where
  zero : Fin n
  op : Fin n → Fin n → Fin n
  trans : Fin a → Fin n → Fin n
  final : Fin n → Bool
  unitL : ∀ v, op zero v=v
  unitR : ∀ v, op v zero=v
  assoc : ∀ x y z, op (op x y) z=op x (op y z)
def ForestMonoid.code {a n} (A : ForestMonoid a n) := codeNat a ++ codeNat n ++ codeNat A.zero.val ++
  (List.ofFn fun i => (List.ofFn fun j => codeNat (A.op i j).val).flatten).flatten ++
  (List.ofFn fun l => (List.ofFn fun i => codeNat (A.trans l i).val).flatten).flatten ++ List.ofFn A.final
structure OrderedTree (a : Nat) where
  verts : Finset (List Nat)
  label : (v : List Nat) → v ∈ verts → Fin a
  root : [] ∈ verts
  closed : ∀ v i, v++[i] ∈ verts → v ∈ verts ∧ ∀ j < i, v++[j] ∈ verts
def treeR {a} (T : OrderedTree a) (r : Nat) (xs : List {v // v ∈ T.verts}) :=
  match r,xs with
  | 0,[i,j] => i.val.IsPrefix j.val ∧ i.val≠j.val
  | 1,[i,j] => ∃ p u v, i.val=p++[u] ∧ j.val=p++[v] ∧ u<v
  | r+2,[v] => (T.label v.val v.property).val=r
  | _,_ => False
def ForestMonoid.accept {a n} (A : ForestMonoid a n) (T : OrderedTree a) :=
  ∃ run : List Nat → Fin n, A.final (run [])=true ∧ ∀ v, ∀ h : v ∈ T.verts,
    let kids := (List.range T.verts.card).filter fun j => v++[j] ∈ T.verts
    run v=A.trans (T.label v h) ((kids.map fun j => run (v++[j])).foldl A.op A.zero)
def TCS6564 := Recursive fun x => ∃ (a n : Nat) (A : ForestMonoid a n), 0<a ∧ x=A.code ∧ ∃ f,
  relSentence ([2,2]++List.replicate a 1) f ∧ ∀ T, A.accept T ↔ f.eval (RAtom.val (treeR T)) (fun _ => ⟨[],T.root⟩)

structure TreeParity (a n : Nat) where
  start : Fin n
  step : List (Fin n × Fin a × Fin n × Fin n)
  priority : Fin n → Nat
def TreeParity.code {a n} (A : TreeParity a n) := codeNat a ++ codeNat n ++ codeNat A.start.val ++
  (List.ofFn fun i => codeNat (A.priority i)).flatten ++ tuple (A.step.map fun (i,s,j,k) => natListCode [i.val,s.val,j.val,k.val])
def TreeParity.accept {a n} (A : TreeParity a n) (w : Bits → Fin a) :=
  ∃ run : Bits → Fin n, run []=A.start ∧ (∀ v, (run v,w v,run (v++[false]),run (v++[true])) ∈ A.step) ∧
  ∀ branch : Nat → Bool, let inf := fun p => ∀ t : Nat, ∃ j ≥ t, A.priority (run ((List.range j).map branch))=p
    ∃ p, p%2=0 ∧ inf p ∧ ∀ q, inf q → q≤p
def TCS7431 := Recursive fun x => ∃ (a n lo hi : Nat) (A : TreeParity a n), 0<a ∧ lo≤hi ∧ x=codeNat lo ++ codeNat hi ++ A.code ∧
  ∃ (m : Nat) (B : TreeParity a m), (∀ s, lo≤B.priority s ∧ B.priority s≤hi) ∧ ∀ w, A.accept w ↔ B.accept w

inductive MSO
  | eq (i j : Nat) | child (b : Bool) (i j : Nat) | mem (i X : Nat)
  | neg (p : MSO) | both (p q : MSO) | exNode (i : Nat) (p : MSO) | exSet (X : Nat) (p : MSO)
def MSO.code : MSO → Bits
  | .eq i j => [false,false,false]++codeNat i++codeNat j
  | .child b i j => [false,false,true,b]++codeNat i++codeNat j
  | .mem i X => [false,true,false]++codeNat i++codeNat X
  | .neg p => [false,true,true]++p.code | .both p q => [true,false,false]++p.code++q.code
  | .exNode i p => [true,false,true]++codeNat i++p.code | .exSet i p => [true,true,false]++codeNat i++p.code
def MSO.free : MSO → Finset Nat × Finset Nat
  | .eq i j | .child _ i j => ({i,j},∅)
  | .mem i X => ({i},{X})
  | .neg p => p.free | .both p q => (p.free.1 ∪ q.free.1,p.free.2 ∪ q.free.2)
  | .exNode i p => (p.free.1.erase i,p.free.2) | .exSet i p => (p.free.1,p.free.2.erase i)
def MSO.val : MSO → (Nat → Bits) → (Nat → Set Bits) → Prop
  | .eq i j,n,_ => n i=n j | .child b i j,n,_ => n j=n i++[b] | .mem i X,n,s => n i ∈ s X
  | .neg p,n,s => ¬p.val n s | .both p q,n,s => p.val n s ∧ q.val n s
  | .exNode i p,n,s => ∃ u, p.val (Function.update n i u) s | .exSet i p,n,s => ∃ X, p.val n (Function.update s i X)
def MSO.rel (p : MSO) (X Y : Set Bits) := p.val (fun _ => []) (fun i => if i=0 then X else Y)
def TCS7418 := Recursive fun x => ∃ p : MSO, x=p.code ∧ p.free=(∅,{0,1}) ∧
  ∃ q : MSO, q.free.1=∅ ∧ q.free.2 ⊆ {0,1} ∧ (∀ X Y, q.rel X Y → p.rel X Y) ∧
    ∀ X, (∃ Y, p.rel X Y) → ∃! Y, q.rel X Y

inductive MELL | atom (id : Nat) (dual : Bool) | one | bot | tens (p q : MELL) | par (p q : MELL)
               | bang (p : MELL) | why (p : MELL)
def MELL.code : MELL → Bits
  | .atom n b => codeNat 0 ++ [b] ++ codeNat n | .one => codeNat 1 | .bot => codeNat 2
  | .tens p q => codeNat 3 ++ p.code ++ q.code | .par p q => codeNat 4 ++ p.code ++ q.code
  | .bang p => codeNat 5 ++ p.code | .why p => codeNat 6 ++ p.code
inductive Provable : List MELL → Prop where
  | ax (i) : Provable [.atom i false,.atom i true]
  | one : Provable [.one]
  | perm {Δ Γ : List MELL} : Δ.Perm Γ → Provable Δ → Provable Γ
  | tens {Γ Δ p q} : Provable (p::Γ) → Provable (q::Δ) → Provable (.tens p q::(Γ++Δ))
  | par {Γ p q} : Provable (p::q::Γ) → Provable (.par p q::Γ)
  | bot {Γ} : Provable Γ → Provable (.bot::Γ)
  | der {Γ p} : Provable (p::Γ) → Provable (.why p::Γ)
  | weak {Γ p} : Provable Γ → Provable (.why p::Γ)
  | contract {Γ p} : Provable (.why p::.why p::Γ) → Provable (.why p::Γ)
  | promote {Γ : List MELL} {p : MELL} : Provable (p::Γ.map MELL.why) → Provable (.bang p::Γ.map MELL.why)
def TCS7192 := Recursive fun x => ∃ Γ : List MELL, x=tuple (Γ.map MELL.code) ∧ Provable Γ

inductive RTerm (k : Nat) | datum | old (i : Fin k) | new (i : Fin k) | z (c : Int)
def RTerm.code {k} : RTerm k → Bits
  | .datum => codeNat 0 | .old i => codeNat 1 ++ codeNat i.val | .new i => codeNat 2 ++ codeNat i.val | .z c => codeNat 3 ++ intCode c
def RTerm.val {k} (z : Int) (o v : Fin k → Int) : RTerm k → Int | .datum => z | .old i => o i | .new i => v i | .z c => c
abbrev Guard (k : Nat) := Fml (Option (Bool × RTerm k × RTerm k))
structure RegAut (a n k : Nat) where
  start : Fin n
  final : Fin n → Bool
  table : Fin n → Fin a → Fin n → Guard k
  valid : ∀ i s j, (table i s j).all (fun _ => True) (fun _ => False)
def guardByte {k} : Option (Bool × RTerm k × RTerm k) → Bits
  | none => [false] | some (b,u,v) => [true,b] ++ u.code ++ v.code
def RegAut.code {a n k} (A : RegAut a n k) := [a,n,k,A.start.val].flatMap codeNat ++ List.ofFn A.final ++
  (List.ofFn fun i => (List.ofFn fun l => (List.ofFn fun j => (A.table i l j).code guardByte).flatten).flatten).flatten
def RegAut.run {a n k} (A : RegAut a n k) (w : List (Fin a × Int))
    (p : Fin (w.length+1) → Fin n × (Fin k → Int)) :=
  p 0=(A.start,fun _ => 0) ∧ A.final (p (Fin.last _)).1=true ∧
  ∀ i : Fin w.length, let (q,o):=p i.castSucc; let (r,v):=p i.succ; let (l,z):=w[i]
    (A.table q l r).eval (fun g (_ : Nat→Unit) => match g with | none => True | some (b,s,t) => if b then s.val z o v<t.val z o v else s.val z o v=t.val z o v) (fun _ => ())
def TCS0136 := ∃ M : TM, Deterministic M ∧ ∀ (a n k : Nat) (A : RegAut a n k), 0<a →
  (∀ w p q, A.run w p → A.run w q → p=q) → ∃ t r, M.exec A.code (fun _=>false) t (initial M)=some r ∧ (r.yes=true ↔ ∀ w, ∃ p, A.run w p)
end AtlasA
