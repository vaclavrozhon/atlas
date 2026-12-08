import GroupB.Quantum
import GroupB.Optimization

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
abbrev CMat (α β : Type) := Matrix α β ℂ
/-- Unnormalized Choi matrix entries on matrix units. -/
abbrev Channel (α β : Type) := QM (α × β)
def cptp {α β : Type} [Fintype α] [Fintype β] (J : Channel α β) := psd J ∧
  ∀ i j, ∑ b, J (i,b) (j,b) = if i=j then 1 else 0

def channelPower {α β : Type} (J : Channel α β) (n : ℕ) : Channel (Fin n → α) (Fin n → β) :=
  fun (x,u) (y,v) => ∏ i, J (x i,u i) (y i,v i)
def composeCh {α β γ : Type} [Fintype β] (K : Channel β γ) (J : Channel α β) : Channel α γ :=
  fun (i,u) (j,v) => ∑ a, ∑ b, J (i,a) (j,b) * K (a,u) (b,v)
def entFid {k} (G : Channel (Cube k) (Cube k)) : ℝ := (∑ a, ∑ b, G (a,a) (b,b)).re / (4:ℝ)^k

def capacity {α β : Type} [Fintype α] [Fintype β] (J : Channel α β) :=
  sSup {R : ℝ | 0≤R ∧ ∃ k : ℕ → ℕ, ∃ (E : (n : ℕ) → Channel (Cube (k n)) (Fin n → α))
    (D : (n : ℕ) → Channel (Fin n → β) (Cube (k n))), (∀ n ≥ 1, cptp (E n) ∧ cptp (D n)) ∧
    (∀ e : ℝ, e>0 → ∃ N : ℕ, ∀ n ≥ N, |entFid (composeCh (D n) (composeCh (channelPower J n) (E n)))-1| ≤ e) ∧
    ∀ e : ℝ, e>0 → ∃ N : ℕ, ∀ n ≥ N, R-e ≤ (k n : ℝ)/n}

def pauli (i : Fin 4) (x y : Bool) : ℂ :=
  if i.val=0 then (if x=y then 1 else 0) else if i.val=1 then (if x≠y then 1 else 0) else
  if i.val=2 then (if x=y then 0 else if x then Complex.I else -Complex.I) else (if x≠y then 0 else if x then -1 else 1)
def pauliM {n} (p : Fin n → Fin 4) (k : Fin 4) : QM (Cube n) :=
  fun x y => Complex.I^k.val*(∏ i, pauli (p i) (x i) (y i))
abbrev CheckP (n : ℕ) := Bool × (Fin n → Fin 4)
def checkOp {n} (z : CheckP n) : QM (Cube n) := (if z.1 then (-1:ℂ) else 1) • pauliM z.2 0
/-- The common +1 eigenspace of the actual signed checks. -/
def stabilizerSpace {n m} (checks : Fin m → CheckP n) : Submodule ℂ (Cube n → ℂ) :=
  ⨅ j, LinearMap.ker ((checkOp (checks j)).mulVecLin - LinearMap.id)

def depol (q : ℝ) : Channel Bool Bool := fun (i,u) (j,v) =>
  ∑ a : Fin 4, ((if a.val=0 then 1-q else q/3 : ℝ) : ℂ) * pauli a u i * star (pauli a v j)
def tcs6519 (guess : ℝ → ℝ) : Prop := ∀ q, 0≤q → q≤1 → |guess q - capacity (depol q)| ≤ 1/100

def TM.code (M : TM) : Word :=
  let a := M.symbols+3; let b := M.tapes+1
  let row := fun q k =>
    let read := fun (j : Fin b) => (⟨(k / a^j.val)%a, Nat.mod_lt _ (by dsimp [a]; omega)⟩ : Fin (M.symbols+3))
    match M.table q read false with
    | .halt => [false]
    | .step h w move out => [true] ++ encNat h.val ++ vector (fun x : Fin (M.symbols+3) => encNat x.val) w ++
        vector (fun x : Move => encNat (match x with | .left => 0 | .stay => 1 | .right => 2)) move ++
        (match out with | none => [false] | some v => [true,v])
  encNat M.states ++ encNat M.symbols ++ encNat M.tapes ++ (List.finRange (M.states+1)).flatMap (fun q => (List.range (a^b)).flatMap (row q))

def encGaussianMatrix {a b : ℕ} (A : (Fin a × Fin b) → (Fin a × Fin b) → ℚ × ℚ) :=
  vector (fun u => vector (fun v => vector (fun w => vector (fun (x,y) => encRat x ++ encRat y) (fun z => A (u,v) (w,z))) id) id) id

def tcs6520 : Prop := ∃ solver : TM, ∀ a b : ℕ, 0<a → 0<b → ∀ P : TM, ∀ J : Channel (Fin a) (Fin b),
  cptp J → (∀ m ≥ 1, ∃ t : ℕ, ∃ A : (Fin a × Fin b) → (Fin a × Fin b) → ℚ × ℚ,
    det P (encNat m) t=some (encGaussianMatrix A) ∧ ∀ i j, |(A i j).1-(J i j).re| ≤ (1/2:ℝ)^m ∧ |(A i j).2-(J i j).im| ≤ (1/2:ℝ)^m) →
  ∀ ε : ℚ, 0<ε → ∃ t : ℕ, ∃ r : ℚ, det solver (tuple [encNat a,encNat b,P.code,encRat ε]) t=some (encRat r) ∧ |(r:ℝ)-capacity J| ≤ ε

def entropy {α : Type} [Fintype α] (A : QM α) : ℝ := sInf {s : ℝ | ∃ (U : QM α) (l : α → ℝ),
  (∀ i j, ∑ t, star (U t i)*U t j = if i=j then 1 else 0) ∧ (∀ i, 0 ≤ l i) ∧
  (∀ i j, A i j=∑ t, U i t*(l t:ℂ)*star (U j t)) ∧ s= -∑ i, l i*logtwo (l i)}
abbrev BasisOn {n} (d : Fin n → ℕ) (S : Finset (Fin n)) := (i : S) → Fin (d i.val)
def assemble {n d S} (x : @BasisOn n d S) (y : BasisOn d Sᶜ) (i : Fin n) : Fin (d i) :=
  if hi : i∈S then x ⟨i,hi⟩ else y ⟨i, Finset.mem_compl.mpr hi⟩
def marginal {n} {d : Fin n → ℕ} (ρ : QM ((i : Fin n) → Fin (d i))) (S : Finset (Fin n)) : QM (BasisOn d S) :=
  fun u v => ∑ z : BasisOn d Sᶜ, ρ (assemble u z) (assemble v z)

def tcs4615 : Prop := ∃ n : ℕ, n≥4 ∧ ∃ c v : Finset (Fin n) → ℝ, v ∅=0 ∧ c ∅=0 ∧ (∀ S, 0≤v S) ∧
  (∀ A B, v (A∩B)+v (A∪B) ≤ v A+v B ∧ v (A\B)+v (B\A) ≤ v A+v B) ∧
  (∑ S, c S*v S)<0 ∧ ∀ d : Fin n → ℕ, (∀ i, d i>0) → ∀ ρ, state ρ → 0 ≤ ∑ S, c S*entropy (@marginal n d ρ S)
end
end Atlas500.B
