import GroupD.Arithmetic
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Complex.Basic

namespace TCS500.Full.D
noncomputable section
open scoped BigOperators
inductive Operator where | plus | minus | times deriving DecidableEq
inductive Source (V K : Type) where | var (v : V) | scalar (c : K) | prev (i : Nat)
structure Gate (V K : Type) where
  op : Operator
  a : Source V K
  b : Source V K

def Source.value {V K R : Type} [Zero R] (v : V → R) (c : K → R) (old : List R) : Source V K → R
  | .var i => v i | .scalar z => c z | .prev i => old.getD i 0

def Source.legal {V K} (len : Nat) : Source V K → Prop | .prev i => i < len | _ => True

def gates {V K R : Type} [Ring R] (v : V → R) (c : K → R) (p : List (Gate V K)) : List R :=
  p.foldl (fun old g =>
    let a := g.a.value v c old
    let b := g.b.value v c old
    old ++ [match g.op with | .plus => a+b | .minus => a-b | .times => a*b]) []

def goodGates {V K} (p : List (Gate V K)) := ∀ i (h : i < p.length), (p[i].a.legal i ∧ p[i].b.legal i)

abbrev Vars (n : Nat) := Fin n × Fin n
abbrev Poly (V : Type) := MvPolynomial V ℂ

def cresult {V : Type} (p : List (Gate V ℂ)) (o : Source V ℂ) : Poly V :=
  o.value MvPolynomial.X MvPolynomial.C (gates MvPolynomial.X MvPolynomial.C p)

def permPoly (n : Nat) : Poly (Vars n) := ∑ σ : Equiv.Perm (Fin n), ∏ i, MvPolynomial.X (i,σ i)
def detPoly (n : Nat) : Poly (Vars n) := Matrix.det (fun i j => MvPolynomial.X (i,j))

def matrixMultTwo : Prop := ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, 0 < C ∧ ∀ n : Nat, 2 ≤ n →
  ∃ (p : List (Gate (Bool × Vars n) ℂ)) (out : Vars n → Source (Bool × Vars n) ℂ),
  goodGates p ∧ (p.length:ℝ) ≤ C*(n:ℝ)^(2+ε) ∧ ∀ i j, (out (i,j)).legal p.length ∧
  cresult p (out (i,j)) = ∑ k, MvPolynomial.X (false,(i,k)) * MvPolynomial.X (true,(k,j))

def vpVnp : Prop := ∃ B k : Nat, B>0 ∧ k>0 ∧ ∀ n : Nat, n>0 → ∃ (p : List (Gate (Vars n) ℂ)) (o : Source (Vars n) ℂ),
  goodGates p ∧ o.legal p.length ∧ p.length ≤ B*(n+1)^k ∧ cresult p o = permPoly n

inductive Formula (V : Type) where
  | var (i : V) | const (x : ℂ) | add (a b : Formula V) | mul (a b : Formula V) | sub (a b : Formula V)

def Formula.size {V} : Formula V → Nat
  | .var _ | .const _ => 1
  | .add x y | .mul x y | .sub x y => 1+x.size+y.size

def Formula.eval {V} : Formula V → Poly V
  | .var i => MvPolynomial.X i | .const c => MvPolynomial.C c
  | .add x y => x.eval+y.eval | .sub x y => x.eval-y.eval | .mul x y => x.eval*y.eval

def Formula.noSub {V} : Formula V → Prop
  | .var _ | .const _ => True | .sub _ _ => False
  | .add x y | .mul x y => x.noSub ∧ y.noSub

def permanentFormulas : Prop := ∀ K C : Nat, K>0 → C>0 → ∃ n : Nat, n>0 ∧ ∀ f : Formula (Vars n),
  f.noSub → f.eval=permPoly n → K*n^C < f.size

def determinantFormulas : Prop := ∃ K C : Nat, K>0 ∧ C>0 ∧ ∀ n : Nat, n>0 →
  ∃ f : Formula (Vars n), f.size ≤ K*(n+1)^C ∧ f.eval=detPoly n

def permanentDet : Prop := ¬∃ B k : Nat, 1 ≤ B ∧ 1 ≤ k ∧ ∀ n : Nat, 1 ≤ n →
  ∃ m : Nat, 1 ≤ m ∧ m ≤ B*(n+1)^k ∧ ∃ (a : Fin m → Fin m → ℂ) (b : Fin m → Fin m → Vars n → ℂ),
  permPoly n = Matrix.det (fun i j => MvPolynomial.C (a i j) + ∑ v, MvPolynomial.C (b i j v) * MvPolynomial.X v)

def tau : Prop := ∃ C : Nat, 1 ≤ C ∧ ∀ (p : List (Gate Unit Unit)) (o : Source Unit Unit),
  goodGates p → o.legal p.length →
  let val := fun z : Int => o.value (fun _ => z) (fun _ => 1) (gates (fun _ => z) (fun _ => (1:Int)) p)
  (∃ z, val z ≠ 0) → ∀ roots : Finset Int, (∀ z ∈ roots, val z=0) → roots.card ≤ (1+p.length)^C

def rankAtMost {I : Type} (T : I → I → I → ℂ) (r : Nat) :=
  ∃ a b c : Fin r → I → ℂ, ∀ i j k, T i j k = ∑ h, a h i * b h j * c h k

def tensorSuperlinear : Prop := ∃ (F : (n : Nat) → Fin n → Fin n → Fin n → ℚ) (m : Machine) (C k : Nat),
  (∀ n, 1 ≤ n → detRun m (List.replicate n true) (C*(n+1)^k) = some (true,
    (allFin (fun i => (allFin (fun j => (allFin (fun l => ratCode (F n i j l))).flatten)).flatten)).flatten)) ∧
  ∀ B : ℝ, 0 < B → ∃ N : Nat, 1 ≤ N ∧ ∀ n, N ≤ n → ∀ r, rankAtMost (fun i j k => (F n i j k:ℂ)) r → B*n ≤ r

def concise {n : Nat} (T : Fin n → Fin n → Fin n → ℂ) := ∀ v : Fin n → ℂ,
  ((∀ j k, ∑ i, v i*T i j k = 0) ∨ (∀ i k, ∑ j, v j*T i j k = 0) ∨ (∀ i j, ∑ k, v k*T i j k = 0)) → ∀ i, v i=0

def asymptoticRank : Prop := ∀ n : Nat, 0 < n → ∀ T : Fin n → Fin n → Fin n → ℂ, concise T →
  sInf {v : ℝ | ∃ k : Nat, 0 < k ∧ ∃ r, rankAtMost (fun a b c : Fin k → Fin n => ∏ i, T (a i) (b i) (c i)) r ∧
    v=(r:ℝ)^(1/(k:ℝ))} = n

/-- A topological list includes every input and constant as its own node. -/
inductive CircuitNode (V K : Type) where
  | var (i : V)
  | scalar (z : K)
  | binary (op : Operator) (left right : Nat)

def validNodes {V K : Type} (p : List (CircuitNode V K)) (out : Nat) : Prop :=
  out < p.length ∧ ∀ i : Fin p.length, match p[i] with
    | .binary _ a b => a < i.val ∧ b < i.val
    | _ => True

def additionsAndProducts {V K : Type} (p : List (CircuitNode V K)) : Prop :=
  ∀ g ∈ p, match g with | .binary .minus _ _ => False | _ => True

def nodeWireCount {V K : Type} (p : List (CircuitNode V K)) : Nat :=
  (p.map fun g => match g with | .binary _ _ _ => 2 | _ => 0).sum

def evalNodes {V K R : Type} (zero : R) (var : V → R) (scalar : K → R)
    (applyOp : Operator → R → R → R) (p : List (CircuitNode V K)) (out : Nat) : R :=
  (p.foldl (fun (old : List R) g => old ++ [match g with
    | .var i => var i | .scalar z => scalar z
    | .binary op a b => applyOp op (old.getD a zero) (old.getD b zero)]) []).getD out zero

def polyNodes {V R : Type} [CommRing R] (p : List (CircuitNode V R)) (out : Nat) :
    MvPolynomial V R :=
  evalNodes 0 MvPolynomial.X MvPolynomial.C
    (fun op a b => match op with | .plus => a+b | .minus => a-b | .times => a*b) p out

def nodeCode {n} : CircuitNode (Fin n) Int → Bits
  | .var i => [false,false] ++ code (i.val+1)
  | .scalar z => [false,true] ++ signed z
  | .binary op a b => [true] ++ code (match op with | .plus => 0 | .minus => 1 | .times => 2)
      ++ code a ++ code b

def pit : Prop := inP fun x => ∃ (n : Nat) (p : List (CircuitNode (Fin n) Int)) (o : Nat),
  validNodes p o ∧ x = List.replicate n true ++ [false] ++ seqCode nodeCode p ++ code o ∧
    polyNodes p o = 0

end
end TCS500.Full.D
