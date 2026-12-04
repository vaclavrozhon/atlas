import GroupD.Circuits
import GroupB.RealPrograms
namespace TCS500.Full.D
open scoped Classical BigOperators
noncomputable section
def affine {n} (row : ℂ × (Fin n → ℂ)) : Poly (Fin n) := MvPolynomial.C row.1 +
  ∑ i, MvPolynomial.C (row.2 i)*MvPolynomial.X i
abbrev EdgesTo (n : Nat) := List (Nat × (ℂ × (Fin n → ℂ)))
def abpEval {n} (nodes : List (EdgesTo n)) := (nodes.foldl (fun old es =>
  old ++ [(es.map (fun (j,row) => old.getD j 0 * affine row)).sum]) [1]).getLast?.getD 0
def branchingPrograms := ∀ (m : Nat → Nat) (f : (n : Nat) → Poly (Fin (m n))),
  (∃ a : Nat, 1≤a ∧ ∀ n : Nat, 0<n → m n≤(n+2)^a ∧ (f n).totalDegree≤(n+2)^a ∧
    ∃ (p : List (Gate (Fin (m n)) ℂ)) (o : Source (Fin (m n)) ℂ), goodGates p ∧ o.legal p.length ∧
      (∀ g ∈ p, g.op ≠ .minus) ∧ p.length≤(n+2)^a ∧ cresult p o=f n) →
  ∃ b : Nat, 1≤b ∧ ∀ n : Nat, 0<n → ∃ ns : List (EdgesTo (m n)), ns≠[] ∧
    (∀ i : Fin ns.length, ∀ e ∈ ns[i], e.1 ≤ i.val) ∧
    ns.length+1+(ns.map fun es => (es.map fun (_,c,v) => 1+(if c=0 then 0 else 1)+
      2*countTrueLocal v).sum).sum ≤ (n+2)^b ∧ abpEval ns=f n
where countTrueLocal {m : Nat} (v : Fin m → ℂ) : Nat := (Finset.univ.filter (fun i => v i≠0)).card

abbrev NCPoly (n : Nat) := List (List (Fin n) × ℂ)
def prodNC {n} (p q : NCPoly n) : NCPoly n := p.flatMap (fun (w,a) => q.map (fun (v,b) => (w++v,a*b)))
def ncEval {n} (p : List (Gate (Fin n) ℂ)) (out : Source (Fin n) ℂ) :=
  let term := fun (i : Fin n) => [([i],(1:ℂ))]
  let scalar := fun (z : ℂ) => [([],z)]
  let get := fun (s : Source (Fin n) ℂ) (old : List (NCPoly n)) => match s with
    | .var i => term i | .scalar z => scalar z | .prev j => old.getD j []
  let vs := p.foldl (fun old g =>
    let a := get g.a old
    let b := get g.b old
    old ++ [match g.op with | .times => prodNC a b | _ => a++b]) []
  get out vs
def ncLower := ∃ (f : (n : Nat) → List (Fin n) → ℚ) (a b K : Nat) (m : Machine), ∀ n ≥ 2,
  (∀ w, n^a < w.length → f n w=0) ∧
  (∀ w, let data := List.replicate n true ++ [false] ++ w.flatMap (fun i => binWidth n.log2.succ (i.val+1))
        detRun m data (K*(data.length+1)^b)=some (true,ratCode (f n w))) ∧
  ∀ k ≥ 1, ∃ v ≥ n, ∀ (p : List (Gate (Fin v) ℂ)) (o : Source (Fin v) ℂ),
    goodGates p → o.legal p.length → (∀ g ∈ p, g.op ≠ .minus) →
    (∀ w, (((ncEval p o).filter (fun t => t.1=w)).map Prod.snd).sum=(f v w:ℂ)) → v^k < p.length

def part {n} (v : Fin n → Nat) (k : Nat) := Antitone v ∧ ∑ i, v i=k
def hasEigenlist {n} (A : Fin n → Fin n → ℂ) (evals : Fin n → ℂ) := ∃ U : Fin n → Fin n → ℂ,
  (∀ i j, ∑ s, star (U s i)*U s j = if i=j then 1 else 0) ∧
  ∀ i j, ∑ s, A i s*U s j = U i j * evals j
def kroneckerPoly := inP (fun x => ∃ (n k : Nat) (a b c : Fin n → Nat),
  0<k ∧ part a k ∧ part b k ∧ part c k ∧ x=code n++(List.ofFn (fun v => code (a v))).flatten++
    (List.ofFn (fun v => code (b v))).flatten++(List.ofFn (fun v => code (c v))).flatten ∧
  ∃ Z : Fin n → Fin n → Fin n → ℂ, (∑ i, ∑ j, ∑ s, Complex.normSq (Z i j s))=1 ∧
    hasEigenlist (fun i l => ∑ j, ∑ s, Z i j s*star (Z l j s)) (fun i => (a i:ℂ)/k) ∧
    hasEigenlist (fun j l => ∑ i, ∑ s, Z i j s*star (Z i l s)) (fun j => (b j:ℂ)/k) ∧
    hasEigenlist (fun s l => ∑ i, ∑ j, Z i j s*star (Z i j l)) (fun s => (c s:ℂ)/k))

def bssDec (L : List ℝ → Prop) := ∃ (p : List Atlas500.B.ROp) (K k : Nat), Atlas500.B.noSqrt p ∧
  ∀ x : List ℝ, ∃ b : Bool, Atlas500.B.realDet p ((x.length:ℝ)::x) (K*(x.length+1)^k)=some [if b then 1 else 0] ∧ (b=true ↔ L x)
def bssEq := ∀ L : List ℝ → Prop,
  (∃ (V : List ℝ → Prop) (C d : Nat), bssDec V ∧ ∀ x, L x ↔ ∃ y : List ℝ, y.length≤C*(x.length+1)^d ∧
    V ((x.length:ℝ)::x++y)) → bssDec L
end
end TCS500.Full.D
