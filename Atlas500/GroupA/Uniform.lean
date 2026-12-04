import GroupA.Graphs

namespace AtlasA
def circuitBytes (c : Circuit) := codeNat c.gates.length ++ (c.gates.flatMap fun g =>
  codeNat (match g.kind with | .and => 0 | .or => 1 | .neg => 2 | .const false => 3 | .const true => 4 | _ => 5) ++ codeNat g.wires.length ++ (g.wires.flatMap codeNat)) ++
    codeNat c.outs.length ++ c.outs.flatMap codeNat
def UniformNC (input : Nat → Nat) (answer : Nat → Bits → Bits → Prop) :=
  ∃ (G : TM) (B d k : Nat), Deterministic G ∧ ∀ n, ∃ (C : Circuit) (t : Nat) (r : Result),
    G.exec (List.replicate n true) (fun _ => false) t (initial G)=some r ∧ r.work≤B*logSize n ∧
    r.output=circuitBytes C ∧ C.valid (input n) .dm ∧ C.gates.length≤B*(n+2)^d ∧
    C.depth .dm (input n)≤B*(logSize n)^k ∧ ∀ x : Bits, x.length=input n → answer n x (C.eval .dm x)
def perfect {n} (g h : Graph n) := simple h ∧ subgraph h g ∧ ∀ i, ∃! j, h i j=true
def TCS6504 := UniformNC (fun n => n*n) fun n x y => y.length=1+n*n ∧ ∀ g : Graph n, simple g → x=matrix g →
  (∃ h, perfect g h ∧ y=true::matrix h) ∨ (y.head?=some false ∧ ¬ ∃ h, perfect g h)
def parentStep {n} (p : Fin n → Option (Fin n)) := fun u : Option (Fin n) => u.bind p
def ancestor {n} (p : Fin n → Option (Fin n)) (i j : Fin n) := ∃ k : Nat, (parentStep p)^[k] (some j)=some i
def TCS7172 := UniformNC (fun n => n*n) fun n x y => n≥1 → y.length=n*n.log2.succ ∧
  ∀ g : Graph n, simple g → x=matrix g → ∃ p : Fin n → Option (Fin n),
    y=(List.ofFn fun i => fixed n.log2.succ ((p i).elim 0 (fun j => j.val+1))).flatten ∧
    (∀ i, (∀ j, p i=some j → g i j=true) ∧ ∃ k : Nat, (parentStep p)^[k] (some i)=none) ∧
    ∀ i j, g i j=true → ancestor p i j ∨ ancestor p j i

abbrev ZPoint := Int × Int
def topples (pile : ZPoint → Nat) (v : ZPoint) := decide (4≤pile v)
def evolve (pile : ZPoint → Nat) (v : ZPoint) :=
  pile v - 4*(topples pile v).toNat + ([(1,0),(-1,0),(0,1),(0,-1)] : List ZPoint).foldl
    (fun a d => a+(topples pile (v.1+d.1,v.2+d.2)).toNat) 0
def Sand : Lang := fun x => ∃ (W H : Nat) (p q : Fin W × Fin H) (c : Fin W → Fin H → Fin 4),
  x=([W,H,p.1.val,p.2.val,q.1.val,q.2.val].flatMap codeNat) ++
    (List.ofFn fun j => (List.ofFn fun i => fixed 2 (c i j).val).flatten).flatten ∧
  let start := fun (v : ZPoint) => (if 0≤v.1 ∧ 0≤v.2 then
    if h : v.1.toNat<W ∧ v.2.toNat<H then (c ⟨_,h.1⟩ ⟨_,h.2⟩).val else 0 else 0) +
    (decide (v=((p.1.val : Int),(p.2.val : Int)))).toNat
  ∃ t : Nat, 4≤ (evolve^[t] start) (q.1.val,q.2.val)
def TCS7259 := UniformNC id fun _ x y => y=[true] ∧ Sand x ∨ y=[false] ∧ ¬Sand x

def EOLInput (n : Nat) (S P₀ : Circuit) := unaryNat n ++ pair (circuitBytes S) (circuitBytes P₀)
def goodEOL (n : Nat) (S P₀ : Circuit) := n≥1 ∧ S.valid n .dm ∧ P₀.valid n .dm ∧ S.outs.length=n ∧ P₀.outs.length=n ∧
  P₀.eval .dm (List.replicate n false)=List.replicate n false ∧ S.eval .dm (List.replicate n false)≠List.replicate n false
def eolAnswer (x y : Bits) := (y=[false] ∧ ¬∃ n S T, x=EOLInput n S T ∧ goodEOL n S T) ∨
  ∃ n S T v, x=EOLInput n S T ∧ goodEOL n S T ∧ y=true::v ∧ v.length=n ∧
    (T.eval .dm (S.eval .dm v)≠v ∨ (v≠List.replicate n false ∧ S.eval .dm (T.eval .dm v)≠v))
def unsigned (x : Bits) := x.foldl (fun z b => 2*z+b.toNat) 0
def TCS7532 := ∃ F G, FP F ∧ FP G ∧ ∀ x, ∃ (m r : Nat) (T V₀ : Circuit),
  0<m ∧ 0<r ∧ T.valid m .dm ∧ V₀.valid m .dm ∧ T.outs.length=m ∧ V₀.outs.length=r ∧
  F x=unaryNat m ++ unaryNat r ++ pair (circuitBytes T) (circuitBytes V₀) ∧
  ∀ w : Bits, w.length=m → unsigned (V₀.eval .dm w)≤unsigned (V₀.eval .dm (T.eval .dm w)) →
    eolAnswer x (G (pair x (true::w)))
end AtlasA
