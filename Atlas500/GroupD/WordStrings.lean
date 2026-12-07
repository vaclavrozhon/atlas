import GroupD.GraphTargets
namespace TCS500.Full.D
noncomputable section
open AtlasA.RAM
open scoped Classical
inductive Change {α : Type} : List α → List α → Prop where
  | insert (u v : List α) (a : α) : Change (u++v) (u++[a]++v)
  | erase (u v : List α) (a : α) : Change (u++[a]++v) (u++v)
  | replace (u v : List α) (a b : α) : Change (u++[a]++v) (u++[b]++v)
def chainCost {α : Type} (step : α → α → Prop) (x y : α) : Nat := sInf {l |
  ∃ p : List α, p.length=l ∧ (x::p).getLast?=some y ∧ (x::p).IsChain step}
def approximateEdit (wholeWord : Bool) (factor : ℝ) (clock : Nat → Nat) (B : Nat) (p : Program) :=
  restricted false wholeWord (!wholeWord) true true p ∧ ∀ n : Nat, 1≤n →
  ∀ x y : Fin n → Fin (n^2+2),
  let d := chainCost Change (List.ofFn x) (List.ofFn y)
  let input := init (B*clog (n+2)) (n::(List.ofFn (fun i => (x i).val))++List.ofFn (fun i => (y i).val)) []
  let printed := fun z : Int => (decide (z < 0) :: bin z.natAbs).map Bool.toNat
  (∀ r, ∃ b z, AtlasA.RAM.run p (clock n) r input = some (b, printed z)) ∧
  tested p (clock n) input (fun _ out => ∃ z : Int, out = printed z ∧ (d : Int) ≤ z ∧ (z : ℝ) ≤ factor*d)
def nearLinearEdit := ∃ (C : ℝ) (K a B : Nat) (p : Program), 1≤C ∧ B≥3 ∧
  approximateEdit true C (fun n => K*n*(clog (n+2))^a) B p
def nearExactEdit := ∀ ε : ℚ, 0<ε → ε<1 → ∃ (δ : ℝ) (K B : Nat) (p : Program),
  0<δ ∧ δ<1 ∧ B≥3 ∧ approximateEdit false (1+ε) (fun n => ⌈K*((n+2:Nat):ℝ)^(2-δ)⌉₊) B p

def hammingAlign := ∃ (ε : ℝ) (K B : Nat) (p : Program), 0<ε ∧ ε<1/2 ∧ 8≤B ∧
  restricted false true false true true p ∧ ∀ n : Nat, 2≤n → ∀ m : Nat, 1≤m → m≤n →
  ∀ x y : List Nat, x.length=n → y.length=m → (∀ a ∈ x++y, a<n^2) →
  let s := init (B*clog (n+2)) ([n,m]++x++y) []
  (∀ (t : Nat) (r : Fin t → _) (b : Bool) (o : List Nat), AtlasA.RAM.run p t r s=some (b,o) →
    o=(List.range (n-m+1)).map (fun i => countTrue (fun j : Fin m => x.getD (i+j.val) 0 ≠ y.getD j.val 0))) ∧
  ∀ t : Nat, (capped p t s:ℝ) ≤ K*n*(m:ℝ)^((1:ℝ)/2-ε)

inductive Phrase where | lit (a : Nat) | copy (src len : Nat)
def Phrase.data : Phrase → List Nat | .lit a => [0,a,0] | .copy s l => [1,s,l]
def inflate (u : List Nat) : Phrase → Option (List Nat)
  | .lit a => some (u++[a])
  | .copy s l => if 1≤s ∧ s≤u.length ∧ 1≤l then some ((List.range l).foldl
    (fun v j => v++[v.getD (s-1+j) 0]) u) else none
def lzMatch := ∀ c : Nat, 1≤c → ∃ (K B : Nat) (p : Program), c+8≤B ∧ restricted false false false true true p ∧
  ∀ (phr : List Phrase) (P T : List Nat), phr≠[] → P≠[] → phr.foldlM inflate []=some T →
  (∀ z ∈ T++P, 1≤z ∧ z≤(phr.length+P.length)^c) →
  let s := init (B*clog (T.length+P.length+2)) ([phr.length,T.length,P.length]++phr.flatMap Phrase.data++P) []
  ∃ b y, AtlasA.RAM.run p (K*(phr.length+P.length)) (fun _ => 0) s=some (b,y) ∧
    (b=true ↔ ∃ u v : List Nat, T=u++P++v)

inductive Forest (a : Nat) where | empty | cons (label : Fin a) (kids rest : Forest a)
def Forest.words {a} : Forest a → List Nat
  | .empty => [] | .cons t k r => [t.val+1]++k.words++[0]++r.words
def Forest.append {a} : Forest a → Forest a → Forest a
  | .empty,v => v | .cons t k r,v => .cons t k (r.append v)
inductive ForestEdit {a} : Forest a → Forest a → Prop where
  | erase (t k r) : ForestEdit (.cons t k r) (k.append r)
  | add (t k r) : ForestEdit (k.append r) (.cons t k r)
  | relabel (t u k r) : ForestEdit (.cons t k r) (.cons u k r)
  | child (t r) {k l} : ForestEdit k l → ForestEdit (.cons t k r) (.cons t l r)
  | sibling (t k) {r s} : ForestEdit r s → ForestEdit (.cons t k r) (.cons t k s)
def treeEdits := ∃ (B : Nat) (p : Program), 8≤B ∧ restricted false false false true true p ∧
  ∀ η : ℝ, 0<η → ∃ K : Nat, ∀ n : Nat, 2≤n →
  ∀ (i j : Fin (n^2)) (a b : Forest (n^2)),
  let x := Forest.cons i a .empty
  let y := Forest.cons j b .empty
  x.words.length+y.words.length=2*n →
  detOut p ⌈K*(n:ℝ)^(2+η)⌉₊ (init (B*clog (n+2)) ([n,x.words.length]++x.words++y.words) [])
    (fun o => o=[chainCost ForestEdit x y])
end
end TCS500.Full.D
