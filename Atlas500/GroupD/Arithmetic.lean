import GroupD.BitMachine
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Nat.Prime.Defs

namespace TCS500.Full.D
noncomputable section
open scoped BigOperators

def sqrtSum : Prop := inP (fun x => ∃ terms : List (Int × Nat), terms ≠ [] ∧
  (∀ t ∈ terms, 0 < t.2) ∧ x = seqCode (fun t => code (if t.1 < 0 then 2*t.1.natAbs-1 else 2*t.1.natAbs) ++ code t.2) terms ∧
  0 ≤ (terms.map (fun t => (t.1:ℝ) * Real.sqrt t.2)).sum)

abbrev Table (n : Nat) := Fin n → Fin n → Fin n

def groupTable {n : Nat} (op : Table n) := (∀ a b c, op (op a b) c = op a (op b c)) ∧
  ∃ e, (∀ a, op a e = a ∧ op e a = a) ∧ ∀ a, ∃ b, op a b=e ∧ op b a=e

def tableCode {n : Nat} (op : Table n) := List.replicate n true ++ [false] ++
  (allFin (fun i => (allFin (fun j => binWidth (n.log2+1) ((op i j).val+1))).flatten)).flatten

def groupIso : Prop := inP fun x => ∃ (n m : Nat) (a : Table n) (b : Table m),
  groupTable a ∧ groupTable b ∧ x=tableCode a ++ tableCode b ∧ ∃ h : Fin n ≃ Fin m, ∀ i j, h (a i j)=b (h i) (h j)

def chainAt (n r : Nat) := ∃ f : Fin (r+1) → Nat, f 0=1 ∧ f (Fin.last r)=n ∧ StrictMono f ∧
  ∀ i : Fin (r+1), 0 < i.val → ∃ j k, j < i ∧ k < i ∧ f i = f j+f k

def additionChain : Prop := ∃ (m : Machine) (C k : Nat), ∀ n, 0 < n → ∃ r,
  chainAt n r ∧ (∀ s, chainAt n s → r ≤ s) ∧
    detRun m (bin n) (C*((bin n).length+1)^k) = some (true,bin r)

/-- Separate input tapes carry a left marker, the bits and a right marker.
The output tape starts blank. The other tapes are ordinary work tapes. -/
def mulInitial (m : Machine) (x y : Bits) : Config m :=
  let framed := fun (bits : Bits) (p : Int) =>
    if p = 0 then (3 : Fin (m.g+3)) else if p = (bits.length : Int)+1 then 4
    else if 0 < p then match bits[(p-1).toNat]? with
      | some true => 2 | some false => 1 | none => 0
    else 0
  ⟨0, fun _ => 0, fun i p =>
    if i.val = 0 then framed x p else if i.val = 1 then framed y p else 0, []⟩

def mulHalt (m : Machine) : Nat → Config m → Option (Config m)
  | 0, _ => none
  | t+1, c => match m.transition c.state (fun i => c.tape i (c.head i)) false with
    | .stop _ => some c
    | .move q w d _ => mulHalt m t {
        state := q
        head := fun i => max 0 (c.head i + ((d i).val : Int) - 1)
        tape := fun i p => if 2 ≤ i.val ∧ p = c.head i then w i else c.tape i p
        outRev := [] }

def mulOutput (m : Machine) (c : Config m) (out : Fin (m.tapes+1)) (bits : Bits) : Prop :=
  ∀ j : Nat, c.tape out j = match bits[j]? with
    | some true => 2 | some false => 1 | none => 0

def intMulRate (q : ℝ) : Prop :=
  let achievable := {a : ℝ | 0 ≤ a ∧ ∃ (m : Machine) (out : Fin (m.tapes+1)) (K : ℝ) (n₀ : Nat),
    2 ≤ m.g ∧ 2 ≤ out.val ∧ K>0 ∧ 1 ≤ n₀ ∧ ∀ n, 1 ≤ n → ∀ x y : Nat, x < 2^n → y < 2^n →
      ∃ t c, mulHalt m t (mulInitial m (binWidth n x) (binWidth n y)) = some c ∧
        mulOutput m c out (binWidth (2*n) (x*y)) ∧
        (n₀ ≤ n → (t:ℝ) ≤ K*n*(Real.log (n+2) / Real.log 2)^a)}
  |q-sInf achievable| ≤ 1/100

def primeByLength : Prop := ∃ (m : Machine) (C k : Nat), 1≤C ∧ 1≤k ∧ ∀ n, 2≤n → ∃ p : Nat,
  Nat.Prime p ∧ 2^(n-1) ≤ p ∧ p < 2^n ∧ detRun m (List.replicate n true) (C*n^k) = some (true,bin p)


def factorization : Prop := ∃ (m : Machine) (C k : Nat), 1 ≤ C ∧ ∀ x : Bits,
  let t := C * (x.length+1)^k
  let valid := ∃ N : Nat, 0 < N ∧ x = bin N
  (∀ r, ∃ b y, run m t r (initial m x) = some (b,y) ∧ (¬valid → y = [false])) ∧
  (∀ N : Nat, 0 < N → x = bin N → coinsOK m x t (fun result =>
    ∃ f : List (Nat × Nat), f.Pairwise (fun a b => a.1 < b.1) ∧
    (∀ a ∈ f, Nat.Prime a.1 ∧ 0 < a.2) ∧ (f.map (fun a => a.1^a.2)).prod = N ∧
    result.2 = true :: seqCode (fun a => code a.1 ++ code a.2) f))

def entry (n : Nat) := List.replicate (bin n).length true ++ [false] ++ bin n

def dlogInput (x : Bits) (p g h : Nat) := Nat.Prime p ∧ 0 < g ∧ g < p ∧ 0 < h ∧ h < p ∧
  (∀ a, 0 < a → a < p → ∃ e, e < p-1 ∧ g^e % p=a) ∧ x=entry p ++ entry g ++ entry h

def discreteLog : Prop := randomPoly (fun x => ∃ p g h, dlogInput x p g h)
  (fun x y => ∀ p g h, dlogInput x p g h → ∃ e, e < p-1 ∧ g^e % p=h ∧ y=bin e) false

def leastNonresidue : Prop := ∀ ε : ℝ, 0 < ε → ∃ P : Nat, ∀ p, P≤p → Nat.Prime p → p%2=1 →
  ∃ a : Nat, 0 < a ∧ a < p ∧ (∀ z : Nat, z^2%p ≠ a) ∧ (a:ℝ) ≤ (p:ℝ)^ε

/-- The reflexive-symmetric-transitive closure of replacements in all left/right contexts. -/
inductive Rewrite {α : Type} (u v : List α) : List α → List α → Prop where
  | refl (s) : Rewrite u v s s
  | replace (l r) : Rewrite u v (l++u++r) (l++v++r)
  | symm {a b} : Rewrite u v a b → Rewrite u v b a
  | trans {a b c} : Rewrite u v a b → Rewrite u v b c → Rewrite u v a c

def monoidWord : Prop := decidableTM fun x => ∃ (n : Nat) (u v a b : List (Fin n)),
  x=code n ++ (([u,v,a,b].map (seqCode (fun i => code i.val))).flatten) ∧ Rewrite u v a b

abbrev Monom (n : Nat) := Int × (Fin n → Nat)
def polyInput {n : Nat} (p : List (Monom n)) := code n ++ seqCode (fun t => signed t.1 ++ (allFin (fun i => code (t.2 i))).flatten) p

def rationalHilbert10 : Prop := decidableTM fun x => ∃ n, 0 < n ∧ ∃ p : List (Monom n), x=polyInput p ∧
  ∃ y : Fin n → ℚ, (p.map (fun t => (t.1:ℚ) * ∏ i, (y i)^(t.2 i))).sum = 0

end
end TCS500.Full.D
