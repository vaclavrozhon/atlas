import GroupB.Measurements

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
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
/-- The trace norm is the trace of the unique positive semidefinite square root
of A†A. This definition uses the unhalved convention even for density differences. -/
def traceOneNorm (A : QM Bool) : ℝ :=
  sInf {v | ∃ S : QM Bool, psd S ∧ S*S = A.conjTranspose*A ∧ v = (∑ i, S i i).re}

structure MemoryDevice (n : ℕ) where
  count : ℕ
  locations : Fin n → Vec 3
  checks : Fin count → CheckP n
  encode : Channel Bool (Cube n)

def memoryAdmissible {n} (B : ℕ) (R : ℝ) (D : MemoryDevice n) :=
  (∀ z : Vec 3, (Finset.univ.filter (fun j => distanceE (D.locations j) z ≤ 1)).card ≤ B) ∧
  (∀ j, (Finset.univ.filter (fun i => (D.checks i).2 j ≠ 0)).card ≤ B) ∧
  (∀ i, (∃ j, (D.checks i).2 j ≠ 0) ∧
    (∃ z : Vec 3, ∀ j, (D.checks i).2 j ≠ 0 → distanceE (D.locations j) z ≤ R) ∧
    ∀ j, checkOp (D.checks i)*checkOp (D.checks j) = checkOp (D.checks j)*checkOp (D.checks i)) ∧
  Nonempty (stabilizerSpace D.checks ≃ₗ[ℂ] (Fin 2 → ℂ)) ∧
  cptp D.encode ∧ ∃ decoder : Channel (Cube n) Bool, cptp decoder ∧
    ∀ X : QM Bool, applyCh decoder (applyCh D.encode X) = X

def memoryError {n} (D : MemoryDevice n) (β t : ℝ) : ℝ :=
  sInf {e | ∃ dec : Channel (Cube n) Bool, cptp dec ∧ e = sSup {v |
    ∃ X : QM Bool, state X ∧
      v = traceOneNorm (applyCh dec (physEvolve D.checks β t (applyCh D.encode X)) - X)}}

def lifetime {n} (D : MemoryDevice n) (β : ℝ) : ENNReal :=
  sInf {u | ∃ t : ℝ, 0 ≤ t ∧ u = ENNReal.ofReal t ∧ 1/10 < memoryError D β t}

def tcs6517 : Prop := ∃ (B : ℕ) (R β : ℝ) (size : ℕ → ℕ) (D : (j : ℕ) → MemoryDevice (size j)),
  0 < B ∧ 0 < R ∧ 0 < β ∧ StrictMono size ∧ (∀ j, memoryAdmissible B R (D j)) ∧
  ∀ T : ℝ, 0 < T → ∃ j₀ : ℕ, ∀ j ≥ j₀, ENNReal.ofReal T < lifetime (D j) β

end
end Atlas500.B
