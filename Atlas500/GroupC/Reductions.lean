import GroupC.ProofSystems
import GroupC.Derandomization
namespace Atlas500.GroupC
open AtlasA
noncomputable section

def threeSatReduction (target : Bits → Prop → Prop) :=
  ∃ f, FP f ∧ ∀ n (F : List (Clause n)), (∀ c ∈ F, c.card ≤ 3) → target (f (cnfBits F)) (satCNF F)
def TCS0006 : Prop := ∀ ε δ : ℚ, 0 < ε → 0 < δ → ε+δ < 1 → ∃ q : ℕ, 2 ≤ q ∧
  threeSatReduction (fun x sat => ∃ (n : ℕ) (arcs : List (Fin n × Fin n × Equiv.Perm (Fin q))),
    2 ≤ n ∧ arcs ≠ [] ∧ (∀ e ∈ arcs, e.1 ≠ e.2.1) ∧ x = unary n ++ listCode
      (fun e : Fin n × Fin n × Equiv.Perm (Fin q) => codeNat e.1.val ++ codeNat e.2.1.val ++ tourBits e.2.2) arcs ∧
    let score (p : Fin n → Fin q) := ((arcs.filter (fun e => e.2.2 (p e.1)=p e.2.1)).length:ℚ)/arcs.length
    (sat → ∃ p, 1-ε ≤ score p) ∧ (¬sat → ∀ p, score p ≤ δ))
def TCS7160 : Prop := by
  classical exact ∀ η : ℚ, 0 < η → η < 1/2 → ∃ δ : ℚ, 0 < δ ∧ δ < 1/2 ∧
    threeSatReduction (fun x sat => ∃ (n d k : ℕ) (G : Graph n), 2 ≤ n ∧ 1 ≤ d ∧
      (k:ℚ)=δ*n ∧ x=graphBits G ∧ (∀ i, (G.neighborFinset i).card=d) ∧
      (sat → ∃ S : Subsets n, S.card=k ∧ (crossing G S:ℚ) ≤ η*(d*k)) ∧
      (¬sat → ∀ S : Subsets n, S.card=k → (1-η)*(d*k) ≤ (crossing G S:ℚ)))
def gw := sInf {r : ℝ | ∃ θ : ℝ, 0 < θ ∧ θ ≤ Real.pi ∧ r=2*θ/(Real.pi*(1-Real.cos θ))}
def TCS7281 : Prop := ∀ ε : ℚ, 0 < ε → (ε:ℝ) < 1-gw → ∃ a b : ℚ, 0 < b ∧ b < a ∧ a ≤ 1 ∧
  ((b/a : ℚ):ℝ) < gw+ε ∧ threeSatReduction (fun x sat => ∃ (n : ℕ) (G : Graph n),
    let m := sizeSet G Finset.univ
    x=graphBits G ∧ 0 < m ∧ (sat → ∃ S, a*m ≤ (crossing G S:ℚ)) ∧
    (¬sat → ∀ S, (crossing G S:ℚ) ≤ b*m))

structure MultiCut where
  n : ℕ
  arcs : List (Fin n × Fin n)
  loopless : ∀ e ∈ arcs, e.1 ≠ e.2
  term : Subsets n
  budget : ℕ
def MultiCut.enc (I : MultiCut) := unary I.n ++ listCode (fun e : Fin I.n × Fin I.n =>
  codeNat (min e.1 e.2).val ++ codeNat (max e.1 e.2).val) I.arcs ++ setBits I.term ++ codeNat I.budget
def MultiCut.yes (I : MultiCut) := ∃ del : Subsets I.arcs.length, del.card ≤ I.budget ∧
  ∀ a ∈ I.term, ∀ b ∈ I.term, a ≠ b → ¬ Relation.ReflTransGen (fun i j =>
    ∃ t : Fin I.arcs.length, t ∉ del ∧ (I.arcs[t.val]=(i,j) ∨ I.arcs[t.val]=(j,i))) a b
def TCS6660 : Prop := ∃ (M : TM) (a b c d : ℕ), ∀ I : MultiCut,
  let t := poly a b I.enc.length
  let ok (r : Result) (J : MultiCut) := J.enc=r.output ∧ J.enc.length ≤ poly c d I.budget ∧ J.budget ≤ poly c d I.budget
  everyRun M I.enc t (fun r => ∃ J, ok r J) ∧ 2/3 ≤ chance M I.enc t (fun r => ∃ J, ok r J ∧ (I.yes ↔ J.yes))

def px (x : Bits) (k : ℕ) := pair x (List.replicate k true)
def advNP (L : Lang) := ∃ (B : Lang) (advice : ℕ → Bits) (a b : ℕ), NP B ∧
  (∀ n, (advice n).length ≤ poly a b n) ∧ ∀ x, ¬L x ↔ B (pair x (advice x.length))
def compress (Q : Bits → ℕ → Prop) (kernel : Bool) :=
  ∃ (f : Bits → Bits) (R : Lang) (a b : ℕ), FP f ∧ ∀ x k,
    let y := f (px x k)
    y.length ≤ poly a b k ∧ if kernel then ∃ z j, y=px z j ∧ (Q x k ↔ Q z j) else (Q x k ↔ R y)
def TCS6734 : Prop := ∃ Q : Bits → ℕ → Prop, CompleteNP (fun b => ∃ x k, b=px x k ∧ Q x k) ∧
  compress Q false ∧ (compress Q true → ∀ L, NP L → advNP L)

def TCS6588 : Prop := ∃ (A : TM) (a c K q : ℕ), 1 ≤ a ∧ 1 ≤ c ∧ ∀ n m (r : Fin n) (T : Subsets n)
    (u v : Fin m → Fin n) (w : Fin m → ℚ), 2 ≤ n → r ∉ T → 1 ≤ T.card → (∀ i, 0 ≤ w i) →
  let feasible (S : Subsets m) := ∀ t ∈ T, Relation.ReflTransGen (fun i j =>
    ∃ e ∈ S, u e=i ∧ v e=j) r t
  (∃ S, feasible S) →
  let x := unary n ++ codeNat r.val ++ setBits T ++ listCode id (List.ofFn fun i =>
    codeNat (u i).val ++ codeNat (v i).val ++ ratBits (w i))
  let t := poly K q x.length
  everyRun A x t (fun z => ∃ S, feasible S ∧ z.output=setBits S) ∧
    2/3 ≤ chance A x t (fun z => ∃ S, feasible S ∧ z.output=setBits S ∧ ∀ F, feasible F →
      (∑ i ∈ S, (w i:ℝ)) ≤ a*(log₂ (T.card+2))^c*(∑ i ∈ F, (w i:ℝ)))

end
end Atlas500.GroupC
