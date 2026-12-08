import GroupC.Algorithms
namespace Atlas500.GroupC
open AtlasA
noncomputable section

abbrev Clause (n : ℕ) := Finset (Fin n × Bool)
def satCNF {n} (F : List (Clause n)) := ∃ v : Cube n, ∀ D ∈ F, ∃ l ∈ D, v l.1=l.2
def cnfBits {n} (F : List (Clause n)) := triples (F.map (fun c => ((List.finRange n).flatMap (fun i => [(i,false),(i,true)])).filter (fun l => l ∈ c)))
def refutes {A : Type} (step : List A → A → Prop) (L : List A) (zero : A) :=
  L.getLast? = some zero ∧ ∀ i : Fin L.length, step (L.take i.val) L[i.val]
def resolution {n} (F : List (Clause n)) (history : List (Clause n)) (D : Clause n) :=
  D ∈ F ∨ ∃ (i : Fin n) (A B : Clause n), (∀ l ∈ A ∪ B, l.1 ≠ i) ∧
    insert (i,true) A ∈ history ∧ insert (i,false) B ∈ history ∧ D=A∪B
def TCS5332 : Prop := detPoly (fun x r => ∀ n (F : List (Clause n)) (s : ℕ),
  1 ≤ s → x=cnfBits F ++ unary s → (satCNF F → r.yes=true) ∧
  ((∃ L, L.length ≤ s ∧ refutes (resolution F) L ∅) → r.yes=false))

abbrev ParClause (n : ℕ) := Finset (Subsets n × Bool)
def parTrue {n} (x : Cube n) (D : ParClause n) := ∃ p ∈ D,
  decide ((p.1.filter (fun i => x i)).card % 2 = 1) = p.2
def liftClause {n} (D : Clause n) : ParClause n := D.image (fun l => ({l.1},l.2))
def parResolution {n} (F : List (Clause n)) (past : List (ParClause n)) (D : ParClause n) :=
  (∃ c ∈ F, D=liftClause c) ∨ (∃ A ∈ past, ∀ x, parTrue x A → parTrue x D) ∨
  ∃ (p : Subsets n) (A B : ParClause n), insert (p,false) A ∈ past ∧ insert (p,true) B ∈ past ∧ D=A∪B
def TCS1253 : Prop := ∀ C k : ℕ, 1 ≤ C → 1 ≤ k → ∃ (n : ℕ) (F : List (Clause n)),
  (∀ i : Fin n, ∃ D ∈ F, ∃ b, (i,b) ∈ D) ∧ ¬satCNF F ∧ ∀ L, refutes (parResolution F) L ∅ →
  C*(n + F.length + (F.map Finset.card).sum + 1)^k < L.length

inductive Hilbert where
  | v (extension : Bool) (index : ℕ)
  | neg (p : Hilbert)
  | arr (p q : Hilbert)
  deriving DecidableEq
def Hilbert.vars : Hilbert → Finset (Bool × ℕ)
  | .v b i => {(b,i)}
  | .neg a => a.vars
  | .arr a b => a.vars ∪ b.vars
def Hilbert.val (x : Bool × ℕ → Bool) : Hilbert → Bool
  | .v b i => x (b,i)
  | .neg a => !(a.val x)
  | .arr a b => !(a.val x) || b.val x
def Hilbert.bits : Hilbert → ℕ
  | .v _ i => 2 + (codeNat i).length
  | .neg a => 2+a.bits
  | .arr a b => 2+a.bits+b.bits
def hilAxiom (i : Fin 3) (p : Hilbert) : Prop := match i.val with
  | 0 => ∃ a b, p = .arr a (.arr b a)
  | 1 => ∃ a b c, p = .arr (.arr a (.arr b c)) (.arr (.arr a b) (.arr a c))
  | _ => ∃ a b, p = .arr (.arr (.neg b) (.neg a)) (.arr a b)
def ordinary (a : Hilbert) := ∀ j, (true,j) ∉ a.vars
/-- History is stored in reverse order. Size includes the prefix, each formula,
justification tags, and both binary references at a modus-ponens step. -/
inductive Derive (ext : Bool) (target : Hilbert) : List Hilbert → Finset ℕ → ℕ → Prop
  | start : Derive ext target [] ∅ 0
  | ax {h S l} (p : Hilbert) (i : Fin 3) : Derive ext target h S l → hilAxiom i p →
    (∀ j, (true,j) ∈ p.vars → j ∈ S) → Derive ext target (p::h) S (l+3+p.bits)
  | mp {h S l} (a b : Hilbert) (i j : ℕ) : Derive ext target h S l →
    h.reverse[i]? = some a → h.reverse[j]? = some (.arr a b) →
    Derive ext target (b::h) S (l+3+b.bits+(codeNat (i+1)).length+(codeNat (j+1)).length)
  | extend {h S l} (i : ℕ) (p : Hilbert) : Derive ext target h S l → ext = true →
    i ∉ S → (true,i) ∉ target.vars → (∀ j, (true,j) ∈ p.vars → j ∈ S) →
    Derive ext target (.arr p (.v true i):: .arr (.v true i) p ::h) (insert i S)
      (l+6+(Hilbert.arr p (.v true i)).bits+(Hilbert.arr (.v true i) p).bits)
def hilProof (ext : Bool) (p : Hilbert) (s : ℕ) :=
  ordinary p ∧ ∃ (h : List Hilbert) (S : Finset ℕ) (l : ℕ),
    Derive ext p (p::h) S l ∧ s = l + (codeNat (h.length+1)).length
def TCS6663 : Prop := ∃ C k : ℕ, 1 ≤ C ∧ 1 ≤ k ∧ ∀ p s, hilProof true p s →
  ∃ t, hilProof false p t ∧ t ≤ C*(s+2)^k
/-- TCS-6601 has one variable alphabet. Its ordinary and extension variables
share indices; freshness is checked against every preceding formula. -/
def Hilbert.publicBits : Hilbert → ℕ
  | .v _ i => 2 + (satNat i).length
  | .neg p => 2 + p.publicBits
  | .arr p q => 2 + p.publicBits + q.publicBits

inductive CardEF (target : Hilbert) : List Hilbert → Finset ℕ → ℕ → Prop
  | start : CardEF target [] ∅ 0
  | ax {h S l} (p : Hilbert) (i : Fin 3) : CardEF target h S l → ordinary p → hilAxiom i p →
    CardEF target (p::h) S (l+2+(satNat (i.val+1)).length+p.publicBits)
  | mp {h S l} (a b : Hilbert) (i j : ℕ) : CardEF target h S l →
    h.reverse[i]? = some a → h.reverse[j]? = some (.arr a b) →
    CardEF target (b::h) S (l+2+(satNat (i+1)).length+(satNat (j+1)).length+b.publicBits)
  | extend {h S l} (i : ℕ) (p : Hilbert) : CardEF target h S l → ordinary p →
    (false,i) ∉ target.vars → (false,i) ∉ p.vars → (∀ q ∈ h, (false,i) ∉ q.vars) →
    (∀ j, (false,j) ∈ p.vars → (false,j) ∈ target.vars ∨ j ∈ S) →
    CardEF target (.arr p (.v false i) :: .arr (.v false i) p :: h) (insert i S)
      (l+4+(satNat i).length+(Hilbert.arr (.v false i) p).publicBits+(Hilbert.arr p (.v false i)).publicBits)

def TCS6601 : Prop := ∀ C k : ℕ, 1 ≤ C → 1 ≤ k → ∃ p, ordinary p ∧ (∀ x, p.val x=true) ∧
  ∀ h S l, CardEF p (p::h) S l → C*(p.publicBits+2)^k < l+(satNat (h.length+1)).length

abbrev Poly (n : ℕ) := (Fin n → ℝ) → ℝ
def affine {n} (v : Fin n → ℝ) (b : ℝ) : Poly n := fun x => (∑ i, v i*x i)-b
def proofLine {n} (ls : Bool) (I h : List (Poly n)) (p : Poly n) :=
  p ∈ I ∨ p=(fun _ => 0) ∨ p=(fun _ => 1) ∨
  (∃ i, p=(fun x => x i) ∨ p=(fun x => 1-x i)) ∨
  (∃ a ∈ h, ∃ b ∈ h, ∃ α β : ℝ, 0 ≤ α ∧ 0 ≤ β ∧ p=(fun x => α*a x + β*b x)) ∨
  (ls=false ∧ ∃ (v : Fin n → ℤ) (b : ℝ), affine (fun i => (v i : ℝ)) b ∈ h ∧
    p=affine (fun i => (v i:ℝ)) (⌈b⌉ : ℤ)) ∨
  (ls=true ∧ ∃ i, (p=(fun x => (x i)^2-x i) ∨ p=(fun x => x i-(x i)^2)) ∨
    ∃ (v : Fin n → ℝ) (b : ℝ), affine v b ∈ h ∧
      (p=(fun x => x i * affine v b x) ∨ p=(fun x => (1-x i) * affine v b x)))
def TCS5114 : Prop := ∃ (C : ℝ) (k : ℕ), 1 ≤ C ∧ 1 ≤ k ∧ ∀ n m : ℕ, 1 ≤ n →
  ∀ (v : Fin m → Fin n → ℝ) (b : Fin m → ℝ), let I := List.ofFn (fun i => affine (v i) (b i))
  ∀ H, refutes (proofLine false I) H (fun _ => -1) → ∃ L,
    refutes (proofLine true I) L (fun _ => -1) ∧ L.length ≤ C*(n+m+H.length+1 : ℕ)^k

end
end Atlas500.GroupC
