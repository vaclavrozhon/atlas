import GroupC.Reductions
import GroupC.Games
namespace Atlas500.GroupC
open AtlasA
noncomputable section

def finiteAvg {A : Type} [Fintype A] (f : A → ℝ) := (∑ a, f a)/Fintype.card A
def sampler (S : (n : ℕ) → Bits → Bits) (a b : ℕ) := ∃ f, FP f ∧
  ∀ n ≥ 1, ∀ r : Cube (poly a b n), S n (List.ofFn r) = f (pair (unary n) (List.ofFn r))
def TCS0012 : Prop := (¬∀ L, NP L → P L) →
  ∃ (L : Lang) (S : (n : ℕ) → Bits → Bits) (a b : ℕ), NP L ∧ sampler S a b ∧
  ¬∃ (M : TM) (η C : ℝ) (k : ℕ) (T : ℕ → Bits → ℕ), Deterministic M ∧ 0 < η ∧ 0 < C ∧
    (∀ n ≥ 1, ∀ x, outcome M (pair (unary n) x) (T n x) (correct (L x))) ∧
    ∀ n ≥ 1, avg (fun r : Cube (poly a b n) => ((T n (S n (List.ofFn r)) : ℕ):ℝ)^η) ≤ C*(n+1)^k

/-- Any fixed efficient universal machine can simulate an arbitrary *fixed* decoder
with constant extra program bits and a polynomial slowdown in the whole time bound. -/
def efficientUniversal (U : TM) := ∀ M : TM, ∃ (headCode : Bits) (a b : ℕ), ∀ (p : Bits) (x : Bits) t,
  chance M p t (fun r => r.output=x) ≤ chance U (headCode++p) (poly a b (t+p.length)) (fun r => r.output=x)
def TCS5010 : Prop := ∀ U : TM, efficientUniversal U →
  ∀ (S : (n : ℕ) → Bits → Bits) (a b : ℕ), sampler S a b →
  (∀ n ≥ 2, ∀ r : Cube (poly a b n), (S n (List.ofFn r)).length=n) →
  ∃ c d : ℕ, 1 ≤ c ∧ 1 ≤ d ∧ ∀ n ≥ 2, ∀ x : Bits,
  let px := avg (fun r : Cube (poly a b n) => if S n (List.ofFn r)=x then 1 else 0)
  0 < px → ∃ p : Bits, p.length ≤ ⌈log₂ (1/px)⌉₊ + c*⌈log₂ (n+2)⌉₊ ∧
    2/3 ≤ chance U p ((n+2)^d) (fun r => r.output=x)

def undirected {n} (E : Finset (Arc n)) (S : Subsets n) : Graph n where
  Adj i j := i ≠ j ∧ ((min i j,max i j) ∈ E ∨ i ∈ S ∧ j ∈ S)
  symm := by intro u v h; rcases h with ⟨ne,h⟩; exact ⟨ne.symm, by simpa [min_comm,max_comm,and_comm] using h⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

def pcGraph {n} (A : TM) (a b k : ℕ) (S : Subsets n) (planted : Bool) :=
  finiteAvg (fun E : Finset (Arc n) =>
    let x := codeNat n ++ codeNat k ++ (graphBits (undirected E S)).drop (n+1)
    chance A x (poly a b x.length) (fun r => r.yes = planted))
def TCS6656 : Prop := ∀ ε : ℝ, 0 < ε → ε < 1/2 →
  ¬∃ (A : TM) (a b N : ℕ), (∀ x, everyRun A x (poly a b x.length) (fun _ => True)) ∧
    ∀ n ≥ max N 2, let k := ⌊(n:ℝ)^(1/2-ε)⌋₊
      let choices := Finset.univ.filter (fun S : Subsets n => S.card=k)
      (2/3:ℝ) ≤ (pcGraph (n:=n) A a b k ∅ false +
        (∑ S ∈ choices, pcGraph A a b k S true)/choices.card)/2

def overlap {n q} (u v : Fin n → Fin q) : ℝ :=
  sSup {r : ℝ | ∃ p : Equiv.Perm (Fin q), r=((Finset.univ.filter (fun i => u i=p (v i))).card:ℝ)/n}
def graphProb {n q} (same other : ℚ) (labels : Fin n → Fin q) (E : Finset (Arc n)) : ℝ :=
  (∏ e ∈ (Finset.univ : Finset (Arc n)).filter (fun e => e.1<e.2),
    let z : ℝ := (if labels e.1=labels e.2 then same else other)/n
    if e ∈ E then z else 1-z)
def TCS6684 : Prop := ∃ (q : ℕ) (a b : ℚ) (δ : ℝ) (M : TM) (K d N : ℕ),
  5 ≤ q ∧ 0 < b ∧ b < a ∧ 0 < δ ∧ (a-b)^2 < q*(a+(q-1:ℕ)*b) ∧
  (∀ n (G : Graph n), everyRun M (graphBits G) (poly K d n) (fun r => ∃ z : Fin n → Fin q, r.output=assignBits z)) ∧
  ∀ n ≥ max N (max 1 ⌈a⌉₊), (1/(q:ℝ))+δ ≤ finiteAvg (fun σ : Fin n → Fin q =>
    ∑ E ∈ (Finset.univ.filter (fun e : Arc n => e.1<e.2)).powerset,
      graphProb a b σ E * ∑ z : Fin n → Fin q,
        chance M (graphBits (undirected E ∅)) (poly K d n) (fun r => r.output=assignBits z) * overlap σ z)

def randomClause {n} (D : Clause n) := D.card=3 ∧ (D.image Prod.fst).card=3
def TCS7238 : Prop := by
  classical
  exact ∃ (C a b : ℕ) (M : TM), 6 ≤ C ∧
  (∀ x, everyRun M x (poly a b x.length) (fun r => r.yes=true →
    ∃ (n : ℕ) (F : List (Clause n)), (∀ D ∈ F, D.card ≤ 3) ∧ x=cnfBits F ∧ ¬satCNF F)) ∧
  ∀ ε : ℝ, 0 < ε → ∃ N : ℕ, ∀ n ≥ max N 3,
    let Ω := Finset.univ.filter (fun F : Fin (C*n) → Clause n => ∀ i, randomClause (F i))
    (1-ε) ≤ (∑ F ∈ Ω, let x := cnfBits (List.ofFn F)
      chance M x (poly a b x.length) (fun r => r.yes=true))/Ω.card

end
end Atlas500.GroupC
