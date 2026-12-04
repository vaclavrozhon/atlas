import GroupB.ExtendedArithmetic

namespace Atlas500.B.MinimaxDynamics
open Atlas500.B.Extended MeasureTheory
noncomputable section
open Classical

def derivativeAt {d} (f : Vec d → ℝ) (g x : Vec d) : Prop :=
  ∀ ε : ℝ, 0<ε → ∃ δ : ℝ, 0<δ ∧ ∀ y, distanceE x y < δ →
    |f y-f x-dot g (y-x)| ≤ ε*distanceE x y

def combine {p q : Nat} (x : Vec p) (y : Vec q) : Vec (p+q) := Fin.addCases x y

def localPoint {p q : Nat} (f : Vec (p+q) → ℝ) (z : Vec (p+q)) : Prop :=
  let x := fun i => z (Fin.castAdd q i)
  let y := fun j => z (Fin.natAdd p j)
  ∃ (δ₀ : ℝ) (h : ℝ → ℝ), 0<δ₀ ∧
    (∀ ε : ℝ, 0<ε → ∃ η : ℝ, 0<η ∧ ∀ δ, 0<δ → δ≤min η δ₀ → 0≤h δ ∧ h δ<ε) ∧
    ∀ δ, 0<δ → δ≤δ₀ → 0≤h δ ∧ ∀ a b, distanceE a x≤δ → distanceE b y≤δ →
      f (combine x b) ≤ f z ∧ ∃ v, distanceE v y≤h δ ∧ f z ≤ f (combine a v)

def strictPoint {p q : Nat} (grad : Vec (p+q)) (H : SqR (p+q)) : Prop :=
  let A : SqR p := fun i j => H (Fin.castAdd q i) (Fin.castAdd q j)
  let B : SqR q := fun i j => H (Fin.natAdd p i) (Fin.natAdd p j)
  let C : Matrix (Fin p) (Fin q) ℝ := fun i j => H (Fin.castAdd q i) (Fin.natAdd p j)
  grad=0 ∧ (∀ v : Vec q, v≠0 → dot v (rmat B v)<0) ∧
    ∀ v : Vec p, v≠0 → 0<dot v (rmat (A-C*B⁻¹*C.transpose) v)

/-- Given the iteration index, replay the finite oracle transcript from the start.
This permits any finite number of adaptive off-iterate queries and finite local work.
There is no time bound in this card; the same program produces all iterates. -/
def generates {p q : Nat} (P : List Op) (L : ℝ) (f : Vec (p+q) → ℝ)
    (g : Vec (p+q) → Vec (p+q)) (u : Vec (p+q)) (k : Nat) (out : Vec (p+q)) : Prop :=
  let encode := fun (z : Vec (p+q)) => (List.ofFn z).map Cell.real
  let response := fun (queries : List (Vec (p+q))) (tag : Nat) (v : Vec (p+q)) =>
    let w := [.idx p,.idx q,.idx k,.real L,.idx queries.length] ++ encode u ++
      queries.flatMap (fun z => encode z ++ [.real (f z)] ++ encode (g z))
    ∃ fuel, eRun P w (fun _ _ => true) (fun _ => false) (fun _ => 0) fuel 0 {} =
      some (.idx tag :: encode v)
  ∃ path : List (Vec (p+q)), (∀ i : Fin path.length, response (path.take i.val) 0 path[i]) ∧
    response path 1 out

def selectsMinimax : Prop := ∃ P : List Op, rational P ∧ onlyBits P ∧
  (∀ d, Op.base (.coin d)∉P) ∧ (∀ i j, Op.base (.sqrt i j)∉P) ∧
  ∀ p q : Nat, 1≤p → 1≤q → ∀ (L : ℝ) (f : Vec (p+q) → ℝ) (g : Vec (p+q) → Vec (p+q))
    (H : Vec (p+q) → SqR (p+q)), 0<L →
    (∀ z, derivativeAt f (g z) z ∧ ∀ i, derivativeAt (fun x => g x i) (H z i) z) →
    (∀ i j, Continuous (fun z => H z i j)) → (∀ x y, distanceE (g x) (g y) ≤ L*distanceE x y) →
    ∃ seq : Vec (p+q) → Nat → Vec (p+q),
      (∀ u, seq u 0=u ∧ ∀ k, generates (p:=p) (q:=q) P L f g u (k+1) (seq u (k+1))) ∧
      (∀ᵐ u ∂(leb (Fin (p+q))), ∀ z, Filter.Tendsto (seq u) Filter.atTop (nhds z) → localPoint (p:=p) (q:=q) f z) ∧
      ∀ z, strictPoint (p:=p) (q:=q) (g z) (H z) → ∃ r : ℝ, 0<r ∧ ∀ u, distanceE u z<r →
        Filter.Tendsto (seq u) Filter.atTop (nhds z)
end
end Atlas500.B.MinimaxDynamics
