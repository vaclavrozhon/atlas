import GroupA.Circuits
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Nat.Factorial.Basic

namespace AtlasA
open scoped BigOperators
abbrev V (n : Nat) := Fin n
abbrev Graph (n : Nat) := V n → V n → Bool
def simple {n} (g : Graph n) := (∀ i, g i i=false) ∧ ∀ i j, g i j=g j i
def matrix {n} (g : Graph n) := (List.ofFn fun i => List.ofFn (g i)).flatten
def graphCode {n} (g : Graph n) := codeNat n ++ matrix g
def fixed (w a : Nat) := (List.range w).reverse.map a.testBit
def directedCode {n} (g : Graph n) (s t : V n) :=
  List.replicate n true ++ [false] ++ matrix g ++ fixed n.log2.succ (s.val+1) ++ fixed n.log2.succ (t.val+1)
def walk {n} (g : Graph n) (s t : V n) (vs : List (V n)) :=
  (s::vs).getLast?=some t ∧ (s::vs).IsChain (fun a b => g a b = true)
def reachable {n} (g : Graph n) (s t : V n) := ∃ vs, walk g s t vs
def ReachLang : Lang := fun x => ∃ (n : Nat) (g : Graph n) (s t : V n), x=directedCode g s t ∧ reachable g s t
/-- Matrix reachability, with a self-delimiting binary size and fixed-width
one-based vertex fields. LogClass bounds space even on malformed strings. -/
def TCS0004 := LogClass true fun x => ∃ (n : Nat) (g : Graph n) (s t : V n),
  x=codeNat n ++ matrix g ++ fixed n.log2.succ (s.val+1) ++ fixed n.log2.succ (t.val+1) ∧
  reachable g s t

/-- Every vertex is listed, including isolated vertices. Edge order and
duplicate edge records have no effect on reachability. UL counts distinct
accepting branches and bounds the space and time of every branch. -/
def TCS6533 := UL fun x => ∃ (n : Nat) (vs : List (V n)) (es : List (V n × V n)) (s t : V n),
  vs.Perm (List.finRange n) ∧
  x=tuple [tuple (vs.map fun v => bin (v.val+1)),
    tuple (es.map fun (i,j) => pair (bin (i.val+1)) (bin (j.val+1))), bin (s.val+1), bin (t.val+1)] ∧
  reachable (fun i j => decide ((i,j) ∈ es)) s t
def TCS6817 := ∃ a k c : Nat, Class true (some (poly c a))
  (some fun n => (c+1)*(logSize n)^(k+1)) ReachLang

def edges {n} (g : Graph n) := ((Finset.univ : Finset (V n × V n)).filter fun p => p.1<p.2 ∧ g p.1 p.2).card
def subgraph {n} (h g : Graph n) := ∀ i j, h i j=true → g i j=true
def connected {n} (g : Graph n) := ∀ i j, reachable g i j
noncomputable def distance {n} (g : Graph n) (i j : V n) : Nat := sInf {d | ∃ p, walk g i j p ∧ p.length=d}
def TCS6783 := ∃ C : Nat, ∀ n ≥ 2, ∀ g : Graph n, simple g → connected g →
  ∃ h : Graph n, simple h ∧ subgraph h g ∧ connected h ∧ (edges h)^3 ≤ C*n^4 ∧
    ∀ i j, distance h i j ≤ distance g i j + 4

def induced {n m} (f : V n → V m) (g : Graph n) (h : Graph m) :=
  Function.Injective f ∧ ∀ i j, g i j = h (f i) (f j)
def forbiddenFree {n} (g : Graph n) (F : List ((k : Nat) × Graph k)) :=
  ∀ f ∈ F, ¬ ∃ e, induced e f.2 g
def deletion (F : List ((k : Nat) × Graph k)) : Lang := fun x =>
  ∃ (n : Nat) (g h : Graph n) (k : Nat), x=graphCode g ++ codeNat k ∧ simple g ∧ simple h ∧
  subgraph h g ∧ edges g - edges h ≤ k ∧ forbiddenFree h F
def TCS7061 := ∀ F, (∀ f ∈ F, simple f.2) → P (deletion F) ∨ CompleteNP (deletion F)
def afterDeletionConnected {n} (g : Graph n) (remove : Finset (V n)) :=
  ∀ i ∉ remove, ∀ j ∉ remove, ∃ vs, walk g i j vs ∧ ∀ v ∈ vs, v ∉ remove
def augments {n} (g h : Graph n) (k : Nat) :=
  simple h ∧ subgraph g h ∧ ∀ del, del.card<k → afterDeletionConnected h del
def TCS7075 := ∃ f, FP f ∧ ∀ (n : Nat) (g : Graph n) (k : Nat), simple g → 1≤k → k<n →
  ∃ h : Graph n, augments g h k ∧ f (graphCode g ++ codeNat k)=bin (edges h-edges g) ∧
    ∀ other : Graph n, augments g other k → edges h-edges g ≤ edges other-edges g

structure Switch (n : Nat) where
  origin : V n
  dest : Bool → V n → V n ⊕ Bool
def destinationCode {n} : V n ⊕ Bool → Nat
  | .inl i => i.val | .inr b => n+b.toNat
def Switch.encode {n} (g : Switch n) := codeNat n ++ codeNat g.origin.val ++
  ([false,true].flatMap fun b => (List.ofFn fun v => codeNat (destinationCode (g.dest b v))).flatten)
def Switch.terminates {n} (g : Switch n) := ∀ v : V n, ∃ choices : Bits,
  ∃ b : Bool, choices.foldl (fun (pos : V n ⊕ Bool) bit => match pos with
    | .inl p => g.dest bit p | .inr d => .inr d) (.inl v) = .inr b
def Switch.pos {n} (g : Switch n) : Nat → (V n ⊕ Bool) × (V n → Bool)
  | 0 => (.inl g.origin, fun _ => false)
  | t+1 => let (p, sw) := g.pos t
           match p with | .inr d => (.inr d, sw)
                        | .inl v => (g.dest (sw v) v, fun u => if u=v then !(sw v) else sw u)
def TCS6006 := P fun x => ∃ (n : Nat) (g : Switch n), x=g.encode ∧ g.terminates ∧ ∃ t, (g.pos t).1 = .inr true

def HWeight (n : Nat) := Finset (V n) → ℝ
noncomputable def cut {n} (h : HWeight n) (s : Finset (V n)) : ℝ :=
  ∑ e : Finset (V n), if (e ∩ s).Nonempty ∧ (e \ s).Nonempty then h e else 0
def goodH {n} (h : HWeight n) := (∀ e, 0 ≤ h e) ∧ ∀ e, e.card<2 → h e=0
def TCS0946 : Prop := ∃ C : ℝ, 0<C ∧ ∀ n ≥ 2, ∀ h : HWeight n, goodH h →
  ∀ ε : ℝ, 0<ε → ε<1/2 → ∃ h' : HWeight n, goodH h' ∧
    (Finset.univ.filter fun e => 0 < h' e).card * ε^2 ≤ C*n ∧
    ∀ s, (1-ε)*cut h s ≤ cut h' s ∧ cut h' s ≤ (1+ε)*cut h s
noncomputable def chainLength {m} (S : Finset (Finset (V m))) := sSup {k : Nat |
  ∃ (a : Fin k → V m) (A : Fin k → Finset (V m)), Function.Injective a ∧ Function.Injective A ∧
  (∀ i, A i ∈ S ∧ a i ∈ A i) ∧ ∀ i j, i<j → a j ∉ A i}
def TCS1338 : Prop := ∃ C : ℝ, 0<C ∧ ∀ m ≥ 1, ∀ S : Finset (Finset (V m)),
  ∀ w : V m → ℝ, (∀ i, 0 ≤ w i) → ∀ ε : ℝ, 0<ε → ε<1 →
  ∃ u : V m → ℝ, (∀ i, 0 ≤ u i) ∧ (Finset.univ.filter (fun i => u i>0)).card * ε^2 ≤ C * chainLength S ∧
    ∀ A ∈ S, (1-ε)*(∑ i ∈ A, w i) ≤ ∑ i ∈ A, u i ∧ (∑ i ∈ A, u i) ≤ (1+ε)*(∑ i ∈ A, w i)

def TCS5705 : Prop := ∀ fam : (n : Nat) → Graph n → Prop,
  (∀ n g, fam n g → simple g) →
  (∀ n m g h, fam m h → (∃ e, induced e g h) → fam n g) →
  (∃ c : Nat, ∀ n ≥ 1, Nat.card {g : Graph n // fam n g} ≤ n.factorial * c^n) →
  ∃ (M : TM) (D : Bits → Bits) (K : Nat), Deterministic M ∧ Computed D ∧
    ∀ n ≥ 1, ∀ g, fam n g → ∃ label : V n → Bits,
      (∀ i, (label i).length ≤ K*logSize n) ∧
      (∃ t r, M.exec (graphCode g) (fun _ => false) t (initial M)=some r ∧ r.output=tuple (List.ofFn label)) ∧
      ∀ i j, i≠j → D (pair (label i) (label j)) = [g i j]

def ucode (n : Nat) := pack (bin (n+1))
def ratCode (r : ℚ) := [decide (r.num < 0)] ++ ucode r.num.natAbs ++ ucode r.den
def TCS6662 : Prop := ∃ (M : TM) (C B b : Nat), Deterministic M ∧ C ≥ 1 ∧ B≥1 ∧ b≥1 ∧
  ∀ N ≥ 2, ∀ s ≥ 2, s ≤ N → ∃ (m : Nat) (A : V m → V N → ℚ) (r : Result),
    1 ≤ m ∧ (m : ℝ) ≤ C * s * (1+Real.log ((N : ℝ)/s)) ∧
    M.exec (ucode N ++ ucode s) (fun _ => false) (B*N^b) (initial M)=some r ∧
    r.output = ucode m ++ (List.ofFn fun i => (List.ofFn fun j => ratCode (A i j)).flatten).flatten ∧
    ∀ x : V N → ℝ, (Finset.univ.filter fun j => x j ≠ 0).card ≤ s →
    let y := ∑ i : V m, (∑ j : V N, (A i j : ℝ)*x j)^2
    (2/3 : ℝ)*(∑ j, x j^2) ≤ y ∧ y ≤ (4/3 : ℝ)*(∑ j, x j^2)
def TCS1012 : Prop := ∀ δ R : ℚ, 0<δ → δ<1/2 → 0<R →
  (R : ℝ)<1+δ*Real.logb 2 δ+(1-δ)*Real.logb 2 (1-δ) →
  ∃ (E D : Bits → Bits) (N : Nat → Nat), FP E ∧ FP D ∧ ∀ (m : Nat), m ≥ 1 →
  (m : ℝ) ≥ R*N m ∧ N m ≥ m ∧ (∀ x : Bits, x.length=m → (E x).length=N m) ∧
  (∀ x y : Bits, x.length=m → y.length=m → E x=E y → x=y) ∧
  ∀ y : Bits, y.length=N m → ∃ xs : List Bits, xs.Nodup ∧ D (pair (List.replicate m true) y)=tuple xs ∧
    ∀ x, x ∈ xs ↔ x.length=m ∧ (((E x).zip y).countP (fun p => p.1 != p.2) : ℝ) ≤ δ*N m

abbrev RawQ := Int × Nat
def rawQCode (q : RawQ) := [decide (q.1<0)] ++ codeNat q.1.natAbs ++ codeNat q.2
noncomputable def rawQVal (q : RawQ) : ℝ := (q.1 : ℝ) / q.2
def TCS6574 : Prop := P fun input => ∃ n m : Nat, n ≥ 1 ∧ ∃ A : V (m+1) → V n → V n → RawQ,
  input = codeNat n ++ codeNat m ++ (List.ofFn fun k => (List.ofFn fun i =>
    (List.ofFn fun j => rawQCode (A k i j)).flatten).flatten).flatten ∧
  (∀ k i j, 0 < (A k i j).2 ∧ rawQVal (A k i j) = rawQVal (A k j i)) ∧
  ∃ x : V m → ℝ, ∀ z : V n → ℝ, 0 ≤ ∑ i, ∑ j, z i * z j *
    (rawQVal (A 0 i j) + ∑ k : V m, x k * rawQVal (A k.succ i j))
end AtlasA
