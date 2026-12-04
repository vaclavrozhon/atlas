import GroupB.Measurements

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
abbrev CheckP (n : ℕ) := Bool × (Fin n → Fin 4)
def checkOp {n} (z : CheckP n) : QM (Cube n) := (if z.1 then (-1:ℂ) else 1) • pauliM z.2 0
def projectEnergy {n m} (c : Fin m → CheckP n) (e : Fin (m+1)) : QM (Cube n) :=
  ∑ x : Cube m, if (List.ofFn x).count true=e.val then (List.finRange m).foldl (fun v i =>
    v*((1/2:ℂ) • (1+(if x i then (-1:ℂ) else 1) • checkOp (c i)))) 1 else 0
def jumpOp {n m} (π : Fin (m+1) → QM (Cube n)) (P : QM (Cube n)) (w : ℤ) :=
  ∑ i : Fin (m+1), ∑ j : Fin (m+1), if (j.val:ℤ)-i.val=w then π j*P*π i else 0
def davies {n m} (c : Fin m → CheckP n) (β : ℝ) (X : QM (Cube n)) :=
  let π := projectEnergy c
  let H : QM (Cube n) := ∑ i : Fin (m+1), (i.val:ℂ) • π i
  (-Complex.I) • (H*X-X*H) + ∑ u : Fin n, ∑ p : Fin 3, ∑ w : Fin (2*m+1),
    let ω : ℤ := (w.val:ℤ)-m
    let A := jumpOp π (pauliM (fun j => if j=u then p.succ else 0) 0) ω
    let B := A.conjTranspose * A
    ((min 1 (Real.exp (-β*ω)) : ℝ):ℂ) • (A*X*A.conjTranspose-(1/2:ℂ) • (B*X+X*B))
def physEvolve {n m} (c : Fin m → CheckP n) (β t : ℝ) (X : QM (Cube n)) : QM (Cube n) :=
  fun i j => ∑' k : ℕ, ((t:ℂ)^k/(k.factorial:ℂ)) * (((davies c β)^[k]) X) i j
def applyCh {α β : Type} [Fintype α] (J : Channel α β) (X : QM α) : QM β :=
  fun u v => ∑ i, ∑ j, J (i,u) (j,v)*X i j
def tcs6517 : Prop := ∃ (B : ℕ) (R β : ℝ), 0<B ∧ 0<R ∧ 0<β ∧ ∀ (N : ℕ) (T : ℝ), 0<T →
  ∃ n m : ℕ, n≥N ∧ ∃ (p : Fin n → Vec 3) (c : Fin m → CheckP n),
  (∀ z : Vec 3, (Finset.univ.filter (fun j => distanceE (p j) z≤1)).card≤B) ∧
  (∀ j, (Finset.univ.filter (fun i => (c i).2 j ≠ 0)).card≤B) ∧
  (∀ i, (∃ j, (c i).2 j≠0) ∧ (∃ z : Vec 3, ∀ j, (c i).2 j≠0 → distanceE (p j) z≤R) ∧
    ∀ j, checkOp (c i)*checkOp (c j)=checkOp (c j)*checkOp (c i)) ∧
  (∑ i, projectEnergy c 0 i i)=2 ∧
  ∃ (E : Channel Bool (Cube n)) (D₀ : Channel (Cube n) Bool), cptp E ∧ cptp D₀ ∧
    (∀ X : QM Bool, applyCh D₀ (applyCh E X)=X) ∧
    ∀ t : ℝ, 0≤t → t≤T → ∀ ε : ℝ, 0<ε → ∃ D : Channel (Cube n) Bool, cptp D ∧
      ∀ X : QM Bool, state X → ∀ P : QM Bool, effect P →
      let Y := applyCh D (physEvolve c β t (applyCh E X))
      |(∑ i, ∑ j, P i j*(Y j i-X j i)).re| ≤ 1/20+ε
end
end Atlas500.B
