import GroupD.GraphTargets
namespace TCS500.Full.D
noncomputable section
open scoped BigOperators Classical
/-- The budget bounds the number of probes. An early answer ignores the remaining budget. -/
inductive Probe (I V O : Type) : Nat → Type where
  | done {b} (x : O) : Probe I V O b
  | ask {b} (i : I) (next : V → Probe I V O b) : Probe I V O (b+1)
def Probe.answer {I V O b} (data : I → V) : Probe I V O b → O
  | .done o => o | .ask i next => (next (data i)).answer data
def staticWidth (n : Nat) := ⌈4*lg n⌉₊
def queryLen (n k : Nat) := k*AtlasA.RAM.clog n
def staticHard := ∃ (k : Nat) (F : (n : Nat) → (Fin n → Fin (2^staticWidth n)) → Word (queryLen n k) → Bool)
  (m : Machine) (K d : Nat), 2≤k ∧
  (∀ n ≥ 2, ∀ db q, let x := List.replicate n true ++ [false] ++
                       (List.ofFn (fun i => binWidth (staticWidth n) ((db i : Fin (2^staticWidth n)).val))).flatten ++ List.ofFn q
                     ∃ y, detRun m x (K*(n+1)^d)=some (F n db q,y)) ∧
  ∀ B : ℝ, 0<B → ∃ N : Nat, ∀ n ≥ max 2 N,
    let w := staticWidth n
    let s := n*(AtlasA.RAM.clog n)^2
    ∀ (T : Nat) (E : (Fin n → Fin (2^w)) → Fin s → Fin (2^w)) (Q : Word (queryLen n k) → Probe (Fin s) (Fin (2^w)) Bool T),
    (∀ db q, (Q q).answer (E db)=F n db q) → B*lg n < T
def matrixProbes := ∀ S T : Nat → Nat,
  let w := fun n : Nat => AtlasA.RAM.clog (n^2+1)
  (∀ n ≥ 2, 1≤S n ∧ S n≤2^w n ∧ n^2≤S n*w n) →
  (∀ ε : ℝ, 0<ε → ∃ N : Nat, ∀ n ≥ max N 2, ((S n*w n-n^2:Nat):ℝ)≤ε*n^2) →
  (∀ n ≥ 2, ∃ (E : (Fin n → Word n) → Fin (S n) → Fin (2^w n))
    (Q : Word n → Probe (Fin (S n)) (Fin (2^w n)) (Word n) (T n)),
    ∀ M v i, (Q v).answer (E M) i = decide (∃ j, M i j=true ∧ v j=true)) →
  ∀ C : ℝ, 0<C → ∃ N : Nat, ∀ n ≥ max 2 N, C*n < T n

def colIndep {n} (M : Fin n → Word n) (S : Finset (Fin n)) := ∀ V : Finset (Fin n),
  V⊆S → V.Nonempty → ∃ i, (∑ j ∈ V, (M i j).toNat)%2=1
def binaryRank {n} (M : Fin n → Word n) : Nat := sSup {k | ∃ S : Finset (Fin n), S.card=k ∧ colIndep M S}
def degBounded {n} (M : Fin n → Word n) (d : Nat) := ∀ i,
  countTrue (fun j => M i j=true) ≤ d ∧ countTrue (fun j => M j i=true) ≤ d
def rankQueries := ∃ (d : Nat) (ε : ℚ) (c : ℝ) (N : Nat), 2≤d ∧ 0<ε ∧ ε<1/2 ∧ 0<c ∧
  ∀ n ≥ max N 1, ∀ (T k : Nat) (p : Fin k → ℝ)
    (D : Fin k → Probe (Bool × Fin n) (Finset (Fin n)) ℝ T), law p →
    (∀ M : Fin n → Word n, degBounded M d →
      let oracle := fun (x : Bool × Fin n) => Finset.univ.filter (fun j => if x.1 then M x.2 j=true else M j x.2=true)
      2/3 ≤ ∑ i, if |(D i).answer oracle - binaryRank M| ≤ ε*n then p i else 0) → c*n ≤ T
end
end TCS500.Full.D
