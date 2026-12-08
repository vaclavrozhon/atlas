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
    ∃ (p : List (CircuitNode (Fin (m n)) ℂ)) (o : Nat), validNodes p o ∧
      additionsAndProducts p ∧ p.length + nodeWireCount p ≤ (n+2)^a ∧ polyNodes p o=f n) →
  ∃ b : Nat, 1≤b ∧ ∀ n : Nat, 0<n → ∃ ns : List (EdgesTo (m n)), ns≠[] ∧
    (∀ i : Fin ns.length, ∀ e ∈ ns[i], e.1 ≤ i.val) ∧
    ns.length+1+(ns.map fun es => (es.map fun (_,c,v) => 1+(if c=0 then 0 else 1)+
      2*countTrueLocal v).sum).sum ≤ (n+2)^b ∧ abpEval ns=f n
where countTrueLocal {m : Nat} (v : Fin m → ℂ) : Nat := (Finset.univ.filter (fun i => v i≠0)).card

abbrev NCPoly (n : Nat) := List (List (Fin n) × ℂ)
def prodNC {n} (p q : NCPoly n) : NCPoly n := p.flatMap (fun (w,a) => q.map (fun (v,b) => (w++v,a*b)))
def ncEval {n} (p : List (CircuitNode (Fin n) ℂ)) (out : Nat) : NCPoly n :=
  evalNodes [] (fun i => [([i],1)]) (fun z => [([],z)]) (fun op a b => match op with
    | .plus => a ++ b | .times => prodNC a b | .minus => a ++ b.map (fun (w,c) => (w,-c))) p out
def ncLower := ∃ (f : (n : Nat) → List (Fin n) → ℚ) (a b K : Nat) (m : Machine), ∀ n ≥ 2,
  (∀ w, n^a < w.length → f n w=0) ∧
  (∀ w, let data := List.replicate n true ++ [false] ++ w.flatMap (fun i => binWidth n.log2.succ (i.val+1))
        detRun m data (K*(data.length+1)^b)=some (true,ratCode (f n w))) ∧
  ∀ k ≥ 1, ∃ v ≥ n, ∀ (p : List (CircuitNode (Fin v) ℂ)) (o : Nat),
    validNodes p o → additionsAndProducts p →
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


/-- Tape cell offsets are fixed literals; the shift changes the register origin by one. -/
inductive BSSInstr where
  | halt (answer : Bool)
  | constant (dst : Int) (value : ℝ)
  | copy (dst src : Int)
  | binary (dst a b : Int) (op : Atlas500.B.Arith)
  | shift (right : Bool)
  | branch (reg : Int) (negative zero positive : Nat)
  | jump (pc : Nat)

def bssRun (P : List BSSInstr) : Nat → Nat → Int → (Int → ℝ) → Option Bool
  | 0, _, _, _ => none
  | t+1, pc, origin, cells => do
    let read := fun i => cells (origin+i)
    let write := fun i v => bssRun P t (pc+1) origin (Function.update cells (origin+i) v)
    match ← P[pc]? with
    | .halt b => some b
    | .constant dst v => write dst v
    | .copy dst src => write dst (read src)
    | .shift right => bssRun P t (pc+1) (if right then origin+1 else origin-1) cells
    | .branch reg neg zero pos => bssRun P t (if read reg < 0 then neg else if read reg = 0 then zero else pos) origin cells
    | .jump label => bssRun P t label origin cells
    | .binary dst a b op => match op with
      | .plus => write dst (read a + read b) | .minus => write dst (read a - read b)
      | .times => write dst (read a * read b)
      | .divide => if read b = 0 then some false else write dst (read a / read b)

def bssInput (xs : List ℝ) (i : Int) : ℝ := if i < 0 then 0 else xs[i.toNat]?.getD 0

def bssDec (L : List ℝ → Prop) := ∃ (P : List BSSInstr) (K d : Nat), 1 ≤ K ∧ ∀ x : List ℝ,
  ∃ b, bssRun P (K*(x.length+1)^d) 0 0 (bssInput ((x.length:ℝ)::x)) = some b ∧ (b=true ↔ L x)

def bssEq := ∀ L : List ℝ → Prop,
  (∃ (V : List BSSInstr) (C d B k : Nat), 1 ≤ B ∧ ∀ x : List ℝ,
    let check := fun y : List ℝ => bssRun V (B*(x.length+1)^k) 0 0
      (bssInput ([(x.length:ℝ),(y.length:ℝ)] ++ x ++ y))
    (∀ y, y.length ≤ C*(x.length+1)^d → (check y).isSome) ∧
    (L x ↔ ∃ y, y.length ≤ C*(x.length+1)^d ∧ check y = some true)) → bssDec L


end
end TCS500.Full.D
