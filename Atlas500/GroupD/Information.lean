import GroupD.Codes

namespace TCS500.Full.D
noncomputable section
open scoped BigOperators

/-- The encoder below is constrained separately for an interference channel. -/
def ratePair {a b c : Nat} (W : Fin a → Fin b → Fin c → ℝ)
    (permitted : (n k l : Nat) → (Fin k → Fin l → Fin n → Fin a) → Prop) (r s : ℝ) :=
  0 ≤ r ∧ 0 ≤ s ∧ ∀ ε : ℝ, 0 < ε → ∀ N : Nat, ∃ (n k l : Nat),
  0 < n ∧ N ≤ n ∧ 0 < k ∧ 0 < l ∧ r-ε ≤ lg k / n ∧ s-ε ≤ lg l / n ∧
  ∃ (enc : Fin k → Fin l → Fin n → Fin a) (dec₁ : (Fin n → Fin b) → Fin k) (dec₂ : (Fin n → Fin c) → Fin l),
  permitted n k l enc ∧ (1-ε)*k*l ≤ ∑ i, ∑ j, ∑ y : Fin n → Fin b, ∑ z : Fin n → Fin c,
    if dec₁ y=i ∧ dec₂ z=j then ∏ t, W (enc i j t) (y t) (z t) else 0

def supportValue (S : ℝ → ℝ → Prop) (w : ℝ) := sSup {v | ∃ r s, S r s ∧ v=w*r+(1-w)*s}

abbrev Broadcast := (a b c : Nat) → (Fin a → Fin b → Fin c → ℚ) → ℚ → ℝ
def broadcastCapacity (g : Broadcast) : Prop := ∀ a b c, 0<a → 0<b → 0<c →
  ∀ (W : Fin a → Fin b → Fin c → ℚ) (w : ℚ), 0 ≤ w → w ≤ 1 →
    (∀ i j k, 0 ≤ W i j k) → (∀ i, ∑ j, ∑ k, W i j k=1) →
    |g a b c W w - supportValue (ratePair (fun i j k => (W i j k:ℝ)) (fun _ _ _ _ => True)) w| ≤ 1/100

abbrev Interference := (a d b c : Nat) → (Fin a → Fin d → Fin b → Fin c → ℝ) → ℝ → ℝ

def interferenceCapacity (g : Interference) : Prop := ∀ a d b c, 0<a → 0<d → 0<b → 0<c →
  ∀ (W : Fin a → Fin d → Fin b → Fin c → ℝ) (w : ℝ), 0 ≤ w → w ≤ 1 →
    (∀ i j k l, 0 ≤ W i j k l) → (∀ i j, ∑ k, ∑ l, W i j k l=1) →
  let pair := finProdFinEquiv (m := a) (n := d)
  let separate := fun n k l (e : Fin k → Fin l → Fin n → Fin (a*d)) =>
    ∃ (p : Fin k → Fin n → Fin a) (q : Fin l → Fin n → Fin d), ∀ i j t, e i j t=pair (p i t,q j t)
  |g a d b c W w - supportValue (ratePair (fun ij => W (pair.symm ij).1 (pair.symm ij).2) separate) w| ≤ 1/100

def samplesNeeded {d : Nat} (q : Fin d → ℚ) (ε : ℚ) : Nat := sInf {t | ∃ test : (Fin t → Fin d) → ℝ,
  (∀ x, 0 ≤ test x ∧ test x ≤ 1) ∧ (∑ x, test x * ∏ i, (q (x i):ℝ)) ≤ 1/3 ∧
  ∀ p : Fin d → ℝ, law p → (ε:ℝ) < (∑ i, |p i - q i|)/2 → 2/3 ≤ ∑ x, test x * ∏ i, p (x i)}

def identitySampling : Prop := ∃ C : Nat, 1≤C ∧
  let input := fun x (d : Nat) (q : Fin d → ℚ) (ε : ℚ) => 0<d ∧ 0<ε ∧ ε≤1 ∧ law (fun i => (q i:ℝ)) ∧
    x=seqCode ratCode (allFin q) ++ ratCode ε
  polySearch (fun x => ∃ d q ε, input x d q ε) (fun x y => ∀ d q ε, input x d q ε →
    ∃ z : Nat, y=bin z ∧ samplesNeeded q ε ≤ C*z ∧ z ≤ C*samplesNeeded q ε)

/-- Enumerating all finite joint alphabets by one common upper bound admits zero-probability symbols. -/
def entropyDecision : Prop := decidableTM fun x => ∃ (n : Nat) (rows : List (List (Fin n) × ℚ)),
  0<n ∧ (rows.map Prod.fst).Nodup ∧ (∀ a ∈ rows, a.1≠[] ∧ a.1.Pairwise (· < ·)) ∧
  x = code n ++ seqCode (fun a => seqCode (fun i => code (i.val+1)) a.1 ++ ratCode a.2) rows ∧
  ∀ d : Nat, 0<d → ∀ p : (Fin n → Fin d) → ℝ, law p →
  0 ≤ (rows.map (fun a => (a.2:ℝ) *
    ∑ z : Fin a.1.length → Fin d,
      let m := ∑ v : Fin n → Fin d, if (fun j => v (a.1.get j)) = z then p v else 0; -(m * lg m))).sum

end
end TCS500.Full.D
