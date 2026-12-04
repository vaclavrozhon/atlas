import GroupC.Derandomization
namespace Atlas500.GroupC
open AtlasA
noncomputable section

def markovPower {A : Type} [Fintype A] [DecidableEq A] (P : A → A → ℝ) : ℕ → A → A → ℝ
  | 0,x,y => if x = y then 1 else 0
  | t+1,x,y => ∑ z, markovPower P t x z * P z y
def mixed {A : Type} [Fintype A] [DecidableEq A] (P : A → A → ℝ) (valid : A → Prop)
    (t : ℕ) (ε : ℝ) : Prop := by
  classical exact ∀ x, valid x → (∑ y ∈ Finset.univ.filter valid,
    |markovPower P t x y - 1/((Finset.univ.filter valid).card:ℝ)|)/2 ≤ ε
def properColors {n q} (G : Graph n) (x : Fin n → Fin q) := ∀ u v, G.Adj u v → x u ≠ x v
def colorStep {n q} (G : Graph n) (x y : Fin n → Fin q) : ℝ := by
  classical exact (∑ i : Fin n,
    let A := Finset.univ.filter (fun c : Fin q => ∀ j, G.Adj i j → c ≠ x j)
    (∑ c ∈ A, if Function.update x i c = y then (1:ℝ)/A.card else 0)) / n
def TCS6621 : Prop := by
  classical exact ∃ C a : ℕ, ∀ n, 1 ≤ n → ∀ (G : Graph n) (q : ℕ),
    (∀ i, (G.neighborFinset i).card + 2 ≤ q) →
    ∃ t ≤ (C+1)*n^(a+1), mixed (colorStep (q:=q) G) (properColors G) t (1/4)

abbrev BinMatrix (r s : ℕ) := Fin r → Fin s → Bool
def margins {r s} (a : Fin r → ℕ) (b : Fin s → ℕ) (X : BinMatrix r s) :=
  (∀ i, (∑ j, (X i j).toNat) = a i) ∧ (∀ j, (∑ i, (X i j).toNat) = b j)
def switch {r s} (x : BinMatrix r s) (i j : Fin r) (k l : Fin s) : BinMatrix r s :=
  if x i k = x j l ∧ x j k = x i l ∧ x i k ≠ x i l then
    fun a b => if (a=i ∨ a=j) ∧ (b=k ∨ b=l) then !(x a b) else x a b
  else x
def switchStep {r s} (x y : BinMatrix r s) : ℝ := by
  classical exact if r < 2 ∨ s < 2 then (if x=y then 1 else 0) else
    let R := (Finset.univ : Finset (Fin r × Fin r)).filter (fun (i,j) => i<j)
    let S := (Finset.univ : Finset (Fin s × Fin s)).filter (fun (k,l) => k<l)
    (if x=y then 1/2 else 0) + (∑ h ∈ R, ∑ g ∈ S,
      if switch x h.1 h.2 g.1 g.2 = y then 1 else 0)/(2*R.card*S.card)
def TCS6622 : Prop := ∃ K c : ℕ, ∀ r s, 1 ≤ r → 1 ≤ s → ∀ a : Fin r → ℕ, ∀ b : Fin s → ℕ,
  (∃ X, margins a b X) → ∃ t ≤ (K+1)*(r+s)^(c+1), mixed switchStep (margins a b) t (1/4)

def notCovered {n} (P : Fin n → Fin n → ℝ) : ℕ → Subsets n → Fin n → ℝ
  | 0,S,_ => if S = Finset.univ then 0 else 1
  | t+1,S,x => ∑ y, P x y * notCovered P t (insert y S) y
def coverMean {n} (P : Fin n → Fin n → ℝ) (x : Fin n) :=
  ∑' t : ℕ, notCovered P t {x} x
def TCS7480 : Prop := ∀ n : ℕ, 2 ≤ n → ∀ (P : Fin n → Fin n → ℝ) (π : Fin n → ℝ),
  (∀ x, law (P x)) → law π → (∀ y, (∑ x, π x * P x y) = π y) →
  (∀ x y, π x * P x y = π y * P y x) →
  (∀ x y, ∃ t, 0 < markovPower P t x y) →
  (n-1:ℕ) * (∑ j ∈ Finset.range (n-1), 1/((j+1:ℕ):ℝ)) ≤ ∑ x, π x * coverMean P x
def walkStep {n} (G : Graph n) (x y : Fin n) : ℝ := by
  classical exact if G.Adj x y then 1/((G.neighborFinset x).card:ℝ) else 0
def TCS6851 : Prop := ∃ M : TM, Deterministic M ∧ ∀ q : ℕ, 2 ≤ q → ∃ a b : ℕ,
  ∀ n (G : Graph n) (v : Fin n), G.Connected →
  let c := if n=1 then 0 else coverMean (walkStep G) v
  outcome M (graphBits G ++ codeNat v.val ++ codeNat q) (poly a b n)
    (fun r => ∃ z : ℚ, 0 ≤ z ∧ r.output = ratBits z ∧ |(z:ℝ)-c| ≤ c/q)

def transitiveGraph {n} (G : Graph n) := ∀ x y : Fin n, ∃ e : G ≃g G, e x = y
def lazyWalk {n} (G : Graph n) (x y : Fin n) : ℝ := (if x=y then 1/2 else 0) + walkStep G x y / 2
def expander {n} (G : Graph n) (δ : ℝ) := ∀ f : Fin n → ℝ,
  (∑ x, f x)=0 → (∑ x, ∑ y, f x * lazyWalk G x y * f y) ≤ (1-δ)*(∑ x, (f x)^2)
def mixTime {n} (G : Graph n) (ε : ℝ) := sInf {t : ℕ | mixed (lazyWalk G) (fun _ => True) t ε}
def TCS6843 : Prop := by
  classical exact ∀ (n : ℕ → ℕ) (G : (i : ℕ) → Graph (n i)) (D : ℕ) (δ : ℝ),
    0 < δ → (∀ m, ∃ N, ∀ i ≥ N, m ≤ n i) →
    (∀ i, (G i).Connected ∧ transitiveGraph (G i) ∧ expander (G i) δ ∧
      ∃ d : ℕ, 3 ≤ d ∧ d ≤ D ∧ ∀ x, ((G i).neighborFinset x).card = d) →
    ∀ ε : ℝ, 0 < ε → ε < 1/2 → ∀ ζ : ℝ, 0 < ζ → ∃ N, ∀ i ≥ N,
      |(mixTime (G i) ε : ℝ) / mixTime (G i) (1-ε) - 1| < ζ

end
end Atlas500.GroupC
