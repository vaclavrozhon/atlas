import GroupB.Channels
import GroupB.Statistical

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
def identM {α : Type} [DecidableEq α] : QM α := fun i j => if i=j then 1 else 0
def localMatrix {n q} (S : Finset (Fin n)) (A : QM (S → Fin q)) : QM (Fin n → Fin q) :=
  fun x y => if ∀ i, i∉S → x i=y i then A (fun i => x i.val) (fun i => y i.val) else 0
def squareDiff (a b : ℕ) := (a-b)+(b-a)
def normSqV {X : Type} [Fintype X] (v : X → ℂ) := ∑ i, Complex.normSq (v i)
def matVecQ {X : Type} [Fintype X] (H : QM X) (v : X → ℂ) (i : X) := ∑ j, H i j*v j

def tcs6516 : Prop := ∀ q r g : ℕ, 2≤q → 1≤r → 1≤g → ∀ J Δ : ℝ, 0<J → 0<Δ → ∃ C : ℝ, 0≤C ∧
  ∀ L≥1, let n := L*L
    ∀ m : ℕ, ∀ (S : Fin m → Finset (Fin n)) (h : (i : Fin m) → QM (S i → Fin q)),
    (∀ i, (S i).Nonempty ∧ herm (h i) ∧ (∀ v, normSqV (matVecQ (h i) v) ≤ J^2*normSqV v) ∧
      ∀ u∈S i, ∀ v∈S i, max (squareDiff (u.val/L) (v.val/L)) (squareDiff (u.val%L) (v.val%L))≤r) →
    (∀ x, (Finset.univ.filter (fun i => x∈S i)).card ≤ g) →
    let H : QM (Fin n → Fin q) := ∑ i, localMatrix (S i) (h i)
    ∀ (v : (Fin n → Fin q) → ℂ) (E : ℝ), normSqV v=1 → (∀ x, matVecQ H v x=(E:ℂ)*v x) →
    (∀ y, (∑ x, star (v x)*y x)=0 → (E+Δ)*normSqV y ≤ form H y) →
    ∀ A : Finset (Fin n), let boundary := Finset.univ.filter (fun (e : Fin n × Fin n) =>
      e.1∈A ∧ e.2∉A ∧ squareDiff (e.1.val/L) (e.2.val/L)+squareDiff (e.1.val%L) (e.2.val%L)=1)
    entropy (@marginal n (fun _=>q) (fun x y => v x*star (v y)) A) ≤ C*boundary.card

abbrev BinaryPauli (n : ℕ) := Fin n → Bool × Bool
def pw {n} (x : BinaryPauli n) := (Finset.univ.filter (fun i => x i≠(false,false))).card
def anticomm {n} (x y : BinaryPauli n) := ((Finset.univ.filter (fun i => xor ((x i).1 && (y i).2) ((x i).2 && (y i).1))).card % 2 = 1)
def pauliSpan {n m} (c : Fin m → BinaryPauli n) (x : BinaryPauli n) := ∃ I : Finset (Fin m), ∀ i,
  x i=(decide ((I.filter (fun j => (c j i).1)).card%2=1),decide ((I.filter (fun j => (c j i).2)).card%2=1))
def pauliWeight {n} (p : Fin n → Fin 4) := (Finset.univ.filter (fun j => p j ≠ 0)).card

def errorSpace {n} (Q : Submodule ℂ (Cube n → ℂ)) (t : ℕ) : Submodule ℂ (Cube n → ℂ) :=
  Submodule.span ℂ {v | ∃ (p : Fin n → Fin 4) (ψ : Cube n → ℂ),
    pauliWeight p ≤ t ∧ ψ ∈ Q ∧ v = (pauliM p 0).mulVec ψ}

def orthogonalProjection {n} (A : QM (Cube n)) (V : Submodule ℂ (Cube n → ℂ)) :=
  herm A ∧ A*A = A ∧ LinearMap.range A.mulVecLin = V

def tcs6515 : Prop := ∃ (r δ s : ℝ) (w b : ℕ), 0<r ∧ 0<δ ∧ 0<s ∧ 1≤w ∧ 1≤b ∧ ∀ N≥1,
  ∃ (n m k : ℕ) (c : Fin m → CheckP n), N≤n ∧ 1≤m ∧ 1≤k ∧ r*n≤k ∧
  (∀ i, 0 < pauliWeight (c i).2 ∧ pauliWeight (c i).2 ≤ w ∧
    ∀ j, checkOp (c i) * checkOp (c j) = checkOp (c j) * checkOp (c i)) ∧
  (∀ z, (Finset.univ.filter (fun i => (c i).2 z ≠ 0)).card ≤ b) ∧
  let Q := stabilizerSpace c
  Nonempty (Q ≃ₗ[ℂ] (Fin (2^k) → ℂ)) ∧
  (∀ p : Fin n → Fin 4, let E := pauliM p 0
    Q.map E.mulVecLin = Q →
    (¬ ∃ coefficient : ℂ, ∀ ψ ∈ Q, E.mulVec ψ = coefficient • ψ) → δ*n ≤ pauliWeight p) ∧
  ∃ proj : Fin n → QM (Cube n), (∀ t, orthogonalProjection (proj t) (errorSpace Q t.val)) ∧
    let H : QM (Cube n) := ((2*(m:ℂ))⁻¹) • ∑ i, (1 - checkOp (c i))
    let distOp : QM (Cube n) := ∑ t, (1 - proj t)
    psd (H - ((s/n:ℝ):ℂ) • distOp)

def sepState {a b} (ρ : QM (Fin a × Fin b)) := ∃ k : ℕ, ∃ (p : Vec k) (A : Fin k → QM (Fin a)) (B : Fin k → QM (Fin b)),
  distribution p ∧ (∀ i, state (A i) ∧ state (B i)) ∧ ∀ x y, ρ x y = ∑ i, (p i:ℂ)*A i x.1 y.1*B i x.2 y.2
def traceLess {X : Type} [Fintype X] {d : ℕ} (J : Channel X (Fin d)) :=
  psd J ∧ psd (fun i j => (if i=j then 1 else 0)-∑ z, J (i,z) (j,z))
def hiddenLocal {x y a b : ℕ} (P : Fin x → Fin y → Fin a → Fin b → ℝ) :=
  ∃ p : (Fin x → Fin a) × (Fin y → Fin b) → ℝ, distribution p ∧ ∀ i j l m,
    P i j l m = ∑ s, if s.1 i=l ∧ s.2 j=m then p s else 0
def tcs7308 : Prop := ∀ a b : ℕ, 2≤a → 2≤b → ∀ ρ : QM (Fin a × Fin b), state ρ → ¬sepState ρ →
  ∃ k ra rb x y u v : ℕ, 1≤k ∧ 1≤ra ∧ 1≤rb ∧ 1≤x ∧ 1≤y ∧ 1≤u ∧ 1≤v ∧
  ∃ (A : Channel (Fin k → Fin a) (Fin ra)) (B : Channel (Fin k → Fin b) (Fin rb)), traceLess A ∧ traceLess B ∧
  let σ : QM (Fin ra × Fin rb) := fun (i,j) (l,m) => ∑ p, ∑ q, ∑ z, ∑ w,
    A (p,i) (q,l)*B (z,j) (w,m)*∏ h : Fin k, ρ (p h,z h) (q h,w h)
  let prob := (∑ i, σ i i).re
  prob>0 ∧ ∃ (M : Fin x → Obs (Fin u) ra) (N : Fin y → Obs (Fin v) rb), (∀ i, povm (M i)) ∧ (∀ j, povm (N j)) ∧
    ¬hiddenLocal (fun i j h l => (∑ p, ∑ q, σ p q*M i h q.1 p.1*N j l q.2 p.2).re/prob)

structure LHTerm (n : ℕ) where
  support : List (Fin n)
  matrix : Cube support.length → Cube support.length → ℚ × ℚ
def LHTerm.entry {n} (h : LHTerm n) (i j : Cube h.support.length) : ℂ := (h.matrix i j).1+(h.matrix i j).2*Complex.I
def LHTerm.code {n} (h : LHTerm n) := tuple [h.support.flatMap (fun i => encNat i.val),
  (List.finRange (2^h.support.length)).flatMap fun i => (List.finRange (2^h.support.length)).flatMap fun j =>
    let v := h.matrix (fun p => i.val.testBit p.val) (fun p => j.val.testBit p.val)
    encRat v.1++encRat v.2]
def LHTerm.full {n} (h : LHTerm n) : QM (Cube n) := fun x y =>
  if ∀ i, i∉h.support → x i=y i then h.entry (fun j => x h.support[j]) (fun j => y h.support[j]) else 0

def tcs6446 : Prop := ∃ (k d : ℕ) (ε : ℚ), 1≤k ∧ 1≤d ∧ 0<ε ∧ ε<1 ∧ ∀ Y N, (∀ w, ¬(Y w ∧ N w)) →
  qma false false Y N → ∃ R : Word → Word, FP R ∧ ∀ w, Y w ∨ N w →
  ∃ (n : ℕ) (terms : List (LHTerm n)) (a b : ℚ), 1≤n ∧ 1≤terms.length ∧ terms.length≤(n+1)^d ∧
    0≤a ∧ a<b ∧ b≤1 ∧ ε≤b-a ∧ (∀ h∈terms, h.support.Nodup ∧ h.support.length≤k ∧ psd h.entry ∧ psd (fun x y => (if x=y then 1 else 0)-h.entry x y)) ∧
    R w = tuple ([unary n,encRat a,encRat b]++terms.map LHTerm.code) ∧
    let H : QM (Cube n) := (terms.map LHTerm.full).sum
    (Y w → ∃ v, unitState v ∧ form H v≤(a:ℝ)*terms.length) ∧ (N w → ∀ v, unitState v → (b:ℝ)*terms.length≤form H v)
end
end Atlas500.B
