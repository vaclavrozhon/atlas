import GroupC.ProofSystems
namespace Atlas500.GroupC
open AtlasA
namespace MF
mutual
  inductive Form (p : ℕ) where
    | bit (b : Bool) | var (i : ℕ) | neg (a : Form p)
    | bin (conj : Bool) (a b : Form p) | gate (j : Fin p) (args : Args p)
  inductive Args (p : ℕ) where | nil | cons (a : Form p) (l : Args p)
end
def Args.len {p} : Args p → ℕ | .nil => 0 | .cons _ l => 1+l.len
def Args.snoc {p} : Args p → Form p → Args p | .nil,a => .cons a .nil | .cons b l,a => .cons b (l.snoc a)
mutual
  def Form.enc {p} : Form p → Bits
    | .bit b => [false,false,b] | .var i => [false,true,false]++codeNat i
    | .neg a => [false,true,true]++a.enc | .bin b a c => [true,false,!b]++a.enc++c.enc
    | .gate j l => [true,true,false]++codeNat j.val++codeNat l.len++l.enc
  def Args.enc {p} : Args p → Bits | .nil => [] | .cons a l => a.enc++l.enc
end
mutual
  def Form.depth {p} (parent : Option Bool) : Form p → ℕ
    | .bit _ | .var _ => 0 | .neg a => 1+a.depth none
    | .bin b a c => (if parent=some b then 0 else 1)+max (a.depth (some b)) (c.depth (some b))
    | .gate _ l => 1+l.depth
  def Args.depth {p} : Args p → ℕ | .nil => 0 | .cons a l => max (a.depth none) l.depth
end
inductive Term {p} : Form p → Prop
  | empty : Term (.bit true) | pos (i) : Term (.var i) | neg (i) : Term (.neg (.var i))
  | conj {a b} : Term a → Term b → Term (.bin true a b)
inductive Dnf {p} : Form p → Prop
  | empty : Dnf (.bit false) | term {a} : Term a → Dnf a
  | disj {a b} : Dnf a → Dnf b → Dnf (.bin false a b)
def Form.ordinaryEval {p} (v : ℕ → Bool) : Form p → Bool
  | .bit b => b | .var i => v i | .neg a => !(a.ordinaryEval v)
  | .bin f a b => if f then a.ordinaryEval v && b.ordinaryEval v else a.ordinaryEval v || b.ordinaryEval v
  | .gate .. => false
def imp {p} (a b : Form p) := Form.bin false (.neg a) b
def eqv {p} (a b : Form p) := Form.bin true (imp a b) (imp b a)
def scheme {p} (z : ℕ) (f : Form p) := ∃ a b c : Form p, match z with
  | 1 => f=imp a (imp b a) | 2 => f=imp (imp a (imp b c)) (imp (imp a b) (imp a c))
  | 3 => f=imp (imp (.neg b) (.neg a)) (imp a b)
  | 4 => f=imp (.bin true a b) a | 5 => f=imp (.bin true a b) b
  | 6 => f=imp a (imp b (.bin true a b)) | 7 => f=imp a (.bin false a b)
  | 8 => f=imp b (.bin false a b)
  | 9 => f=imp (imp a c) (imp (imp b c) (imp (.bin false a b) c))
  | 10 => f=.bit true | 11 => f=.neg (.bit false)
  | 12 => ∃ j : Fin p, j.val=0 ∧ f=.gate j .nil
  | 13 => ∃ j : Fin p, j.val ≠ 0 ∧ f=.neg (.gate j .nil)
  | 14 => ∃ (j k : Fin p) (l : Args p), k.val=(j.val+p-1)%p ∧ f=eqv (.gate j (l.snoc a))
      (.bin false (.bin true (.gate j l) (.neg a)) (.bin true (.gate k l) a))
  | _ => False
structure Line (p : ℕ) where
  f : Form p
  label : ℕ
  i : ℕ
  j : ℕ
def proof {p} (L : List (Line p)) (d : ℕ) (goal : Form p) :=
  (L.getLast?.map Line.f)=some goal ∧ ∀ a : Fin L.length, let l := L[a.val]
    l.f.depth none ≤ d ∧ (scheme l.label l.f ∨ (l.label=15 ∧
      ∃ i j : Fin L.length, i.val<a.val ∧ j.val<a.val ∧ l.i=i.val+1 ∧ l.j=j.val+1 ∧
        L[j.val].f=imp L[i.val].f l.f))
def size {p} (L : List (Line p)) := (codeNat L.length).length +
  (L.map fun z => (codeNat z.label).length+z.f.enc.length+
    (if z.label=15 then (codeNat z.i).length+(codeNat z.j).length else 0)).sum
end MF
def TCS6602 : Prop := ∀ p : ℕ, p.Prime → ∃ (M : TM) (a b : ℕ) (F : ℕ → MF.Form p), Deterministic M ∧
  (∀ n ≥ 1, MF.Dnf (F n) ∧ (∀ v, (F n).ordinaryEval v=true) ∧ n ≤ (F n).enc.length ∧
    (F n).enc.length ≤ poly a b (n+1) ∧ outcome M (List.replicate n true) (poly a b (n+1)) (fun r => r.output=(F n).enc)) ∧
  ∀ d r N : ℕ, 1 ≤ d → 1 ≤ r → 1 ≤ N → ∃ n ≥ N, ∀ L, MF.proof L d (F n) → n^r < MF.size L
end Atlas500.GroupC
