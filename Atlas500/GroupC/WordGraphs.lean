import GroupC.Word
namespace Atlas500.GroupC
open WordRAM
noncomputable section

def edgeList {n m : ℕ} (E : Fin m → Arc n) :=
  ([n,m]:List ℤ) ++ (List.ofFn fun i => [(E i).1.val,(E i).2.val]).flatten.map Int.ofNat
def publicEdges {n m : ℕ} (E : Fin m → Arc n) : List ℤ :=
  (List.ofFn fun i => ([(E i).1.val+1,(E i).2.val+1] : List ℤ)).flatten
def validEdges {n m} (E : Fin m → Arc n) := Function.Injective E ∧ ∀ i, (E i).1 < (E i).2
def isMatching {n m} (E : Fin m → Arc n) (S : Subsets m) :=
  ∀ i : Fin n, (S.filter (fun j => (E j).1=i ∨ (E j).2=i)).card ≤ 1
def outputSet {m w} (z : List (BitVec w)) (S : Subsets m) := ∃ L : List (Fin m),
  L.Nodup ∧ L.toFinset = S ∧ z.map BitVec.toNat = L.length::L.map (fun j => j.val+1)
def mass (policy : Policy) (p : Program) (w : ℕ) (x : List ℤ) (t : ℕ) (good : List (BitVec w) → Prop) := by
  classical exact ((Finset.univ.filter (fun r : Fin t → Fin (2^w) =>
    ∃ b y, run p t r (startWith policy w x)=some (b,y) ∧ good y)).card:ℝ)/Fintype.card (Fin t → Fin (2^w))
def meanBound (policy : Policy) (p : Program) (w : ℕ) (x : List ℤ) (B : ℝ) :=
  ∀ t : ℕ, (∑ j ∈ Finset.range t, (1-mass policy p w x j (fun _ => True))) ≤ B
def allReturns (policy : Policy) (p : Program) (w : ℕ) (x : List ℤ) (ok : List (BitVec w) → Prop) :=
  ∀ t r b y, run p t r (startWith policy w x)=some (b,y) → ok y
def prob (policy : Policy) (p : Program) (w : ℕ) (x : List ℤ) (good : List (BitVec w) → Prop) :=
  sSup (Set.range (fun t => mass policy p w x t good))

def TCS6538 : Prop := ∃ (p : Program) (b : ℕ), 2 ≤ b ∧ ∀ ε : ℝ, 0 < ε →
  ∃ (C : ℝ) (N₀ : ℕ), 0 < C ∧ ∀ n m (E : Fin m → Arc n), validEdges E →
  let N := n+m+2; let w := b*clog N
  let x := ([n,m] : List ℤ) ++ (List.range n).map (fun i => (i:ℤ)+1) ++ publicEdges E
  prob matchingPolicy p w x (fun _ => True) = 1 ∧
  (N₀ ≤ N → meanBound matchingPolicy p w x (C*(N:ℝ)^(1+ε))) ∧
  allReturns matchingPolicy p w x (fun z => ∃ S, outputSet z S ∧ isMatching E S) ∧
    2/3 ≤ prob matchingPolicy p w x (fun z => ∃ S, outputSet z S ∧ isMatching E S ∧
      ∀ T, isMatching E T → T.card ≤ S.card)

def edgeKey {n : ℕ} (a b : Fin n) : Arc n := (min a b,max a b)
def spanning {n} (G : Graph n) (S : Finset (Arc n)) :=
  S.card=n-1 ∧ (∀ e ∈ S, e.1 < e.2 ∧ G.Adj e.1 e.2) ∧
  ∀ i j, Relation.ReflTransGen (fun a b => edgeKey a b ∈ S) i j
def printTree {n w} (S : Finset (Arc n)) (z : List (BitVec w)) := ∃ L : List (Arc n),
  (L.map fun e => edgeKey e.1 e.2).Nodup ∧ (L.map fun e => edgeKey e.1 e.2).toFinset=S ∧
  z.map BitVec.toNat=L.flatMap (fun e => [e.1.val+1,e.2.val+1])
def TCS7404 : Prop := by
  classical exact ∃ (p : Program) (B C : ℕ), 2 ≤ B ∧ ∀ n (G : Graph n), 1 ≤ n → G.Connected →
    ∀ V : Fin n → List (Fin n), (∀ i, (V i).Nodup ∧ ∀ j, j ∈ V i ↔ G.Adj i j) →
    let m := (List.ofFn fun i => (V i).length).sum/2; let x := csr V m; let w := B*clog (n+2)
    (prob integerPolicy p w x (fun _ => True) = 1) ∧
    meanBound integerPolicy p w x ((C+1)*(m+1):ℕ) ∧ allReturns integerPolicy p w x (fun z => ∃ S, spanning G S ∧ printTree S z) ∧
    ∀ S, spanning G S → prob integerPolicy p w x (printTree S) = 1/((Finset.univ.filter (spanning G)).card:ℝ)

def net {n m} (E : Fin m → Arc n) (f : Fin m → ℕ) (i : Fin n) : ℤ :=
  (∑ j, if (E j).1=i then (f j:ℤ) else 0) - (∑ j, if (E j).2=i then (f j:ℤ) else 0)
def flow {n m} (E : Fin m → Arc n) (c : Fin m → ℕ) (s t : Fin n) (f : Fin m → ℕ) :=
  (∀ i, f i ≤ c i) ∧ ∀ i, i ≠ s → i ≠ t → net E f i=0
def TCS7228 : Prop := ∀ a : ℕ, 1 ≤ a → ∃ (p : Program) (B k C : ℕ), a+3 ≤ B ∧
  ∀ n m (E : Fin m → Arc n) (s t : Fin n) (cap : Fin m → ℕ), 2 ≤ n → s ≠ t →
  Function.Injective E → (∀ i, (E i).1 ≠ (E i).2 ∧ cap i ≤ n^a) →
  let x : List ℤ := ([n,m,s.val+1,t.val+1]:List ℤ) ++ (List.range n).map (fun i => ((i:ℤ)+1))
  let xs := x ++ (List.ofFn fun j => ([(E j).1.val+1,(E j).2.val+1,cap j]:List ℤ)).flatten
  runsWith { integerPolicy with hasRemainder := false } p (B*clog (n+2)) ((C+1)*(m+n)*(clog (n+2))^k) xs (fun _ out =>
    ∃ f, out.map BitVec.toNat=List.ofFn f ∧ flow E cap s t f ∧ ∀ g, flow E cap s t g → net E g s ≤ net E f s)

def cycleEdges {n} (L : List (Fin n)) :=
  (L.zip (L.drop 1 ++ L.take 1)).map (fun (u,v) => edgeKey u v)
def TCS7525 : Prop := ∃ (p : Program) (C a b c q : ℕ), 1 ≤ C ∧ 1 ≤ a ∧ 1 ≤ b ∧ 1 ≤ c ∧ 2 ≤ q ∧
  ∀ n m (E : Fin m → Arc n), 1 ≤ n → validEdges E →
  let h := clog (n+2)
  runsWith { restrictedShift with bitCoins := true } p (q*h) (C*(n+m)*h^a) (([n,m]:List ℤ) ++ publicEdges E) (fun _ z =>
    ∃ (cycles : List (List (Fin n))) (R : List (Fin m)), R.length ≤ C*n*h^c ∧
      (∀ L ∈ cycles, L.Nodup ∧ 3 ≤ L.length ∧ L.length ≤ C*h^b) ∧
      ((R.map E) ++ cycles.flatMap cycleEdges).Perm (List.ofFn E) ∧
      z.map BitVec.toNat = cycles.length::cycles.flatMap (fun L => L.length::L.map (fun i => i.val+1)) ++ R.length::R.map Fin.val)

def pathWeight {n} (E : Fin n → Fin n → Option ℤ) : Fin n → Fin n → ℤ → Prop :=
  fun i j w => Relation.ReflTransGen (fun a b : Fin n × ℤ => ∃ c, E a.1 b.1=some c ∧ b.2=a.2+c) (i,0) (j,w)
def apspWords {n} (A : Fin n → Fin n → Option ℤ) :=
  (List.ofFn fun i => (List.ofFn fun j => match A i j with
    | none => ([0,0]:List ℤ) | some z => [1,z]).flatten).flatten
def TCS6937 : Prop := ∀ ε : ℚ, 0 < ε → ε ≤ 1 → ∃ c : ℕ, 1 ≤ c ∧
  ¬∃ (p : Program) (a C : ℕ), c+4 ≤ a ∧ ∀ n, 2 ≤ n → ∀ E : Fin n → Fin n → Option ℤ,
    (∀ i j z, E i j=some z → z.natAbs ≤ n^c) → (∀ i z, pathWeight E i i z → 0 ≤ z) →
    let w := ⌈a*log₂ (n+1)⌉₊
    runsWith { integerPolicy with bitCoins := true } p w (clock (C+1) n (3-(ε:ℝ))) ((n:ℤ)::apspWords E) (fun _ z =>
      ∃ D : Fin n → Fin n → Option ℤ, z=(apspWords D).map (BitVec.ofInt w) ∧
        ∀ i j, match D i j with
        | none => ¬∃ a, pathWeight E i j a
        | some d => pathWeight E i j d ∧ ∀ e, pathWeight E i j e → d ≤ e)
end
end Atlas500.GroupC
