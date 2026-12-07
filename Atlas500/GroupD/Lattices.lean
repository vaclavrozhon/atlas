import GroupD.GraphTargets
import GroupD.Relational
import GroupB.Quantum
namespace TCS500.Full.D
open scoped Classical BigOperators
noncomputable section
abbrev BasisMat (d n : Nat) := Fin d → Fin n → ℚ
def latticeBasis {d n} (B : BasisMat d n) := 0<n ∧ n≤d ∧
  ∀ v : Fin n → ℚ, (∀ i, ∑ j, B i j*v j=0) → ∀ j, v j=0
def bcode {d n} (B : BasisMat d n) := code d ++ code n ++
  (List.ofFn (fun i => (List.ofFn (fun j => ratCode (B i j))).flatten)).flatten
def normSquare {d n} (B : BasisMat d n) (z : Fin n → Int) := ∑ i, (∑ j, B i j*(z j:ℚ))^2
def zout {n} (z : Fin n → Int) := seqCode signed (List.ofFn z)
def shortest {d n} (B : BasisMat d n) (z : Fin n → Int) := z≠0 ∧ ∀ u : Fin n → Int, u≠0 → normSquare B z ≤ normSquare B u
def approxSVP := ∃ (C K k : Nat) (m : Machine), 1≤C ∧ ∀ d n (B : BasisMat d n), latticeBasis B →
  let x := bcode B
  let t := K*(x.length+1)^k
  (∀ r, ∃ z : Fin n → Int, z≠0 ∧ run m t r (initial m x) = some (true,zout z)) ∧
  coinsOK m x t (fun a => ∃ z : Fin n → Int, z≠0 ∧ a=(true,zout z) ∧ ∀ u : Fin n → Int, u≠0 →
    normSquare B z ≤ (n:ℚ)^(2*C)*normSquare B u)
namespace SVPText

/-- Transport the card's finite text alphabet on the machine's binary tapes. -/
def bytes (s : List Char) : Bits := s.flatMap fun c => binWidth 8 c.toNat

def digits (n : Nat) : List Char := (bin n).map fun b => if b then '1' else '0'

structure Literal where
  positive : Bool
  /-- Zero-based internally; the first external variable is printed as `1`. -/
  index : Nat

abbrev Clause := Fin 3 → Literal

def literal (l : Literal) : List Char :=
  (if l.positive then '+' else '-') :: digits (l.index + 1)

def clause (C : Clause) : Bits :=
  binWidth 8 '('.toNat ++ bytes (List.intercalate [','] ((List.ofFn C).map literal) ++ [')'])

def formula (F : List Clause) : Bits := F.flatMap clause

/-- Precisely the wire encodings of satisfied 3-CNFs. The empty conjunction is allowed. -/
def sat (s : Bits) : Prop :=
  ∃ (F : List Clause) (v : Nat → Bool), s = formula F ∧
    ∀ C ∈ F, ∃ i, v (C i).index = (C i).positive

def rational (q : ℚ) : List Char :=
  (if q.num < 0 then '-' else '+') :: (digits q.num.natAbs ++ ['/'] ++ digits q.den)

def output {n : Nat} (B : BasisMat n n) (b : ℚ) : Bits :=
  let entries := (List.ofFn fun i => List.ofFn fun j => rational (B i j)).flatten
  bytes (List.intercalate [';'] (digits n :: (entries ++ [rational b])))

end SVPText

def svpHard := ∃ (m : Machine) (K k : Nat), 1 ≤ K ∧ 1 ≤ k ∧ ∀ x : Bits,
  ∃ (n : Nat) (B : BasisMat n n) (b : ℚ), latticeBasis B ∧ 0<b ∧
  detRun m x (K*(x.length+1)^k) = some (true, SVPText.output B b) ∧
  (SVPText.sat x ↔ ∃ z : Fin n → Int, z ≠ 0 ∧ normSquare B z ≤ b)
def shortSpaceSVP := ∃ (C d : Nat) (m : AtlasA.TM), 1≤C ∧ 1≤d ∧ ∀ h n (B : BasisMat h n), latticeBasis B →
  let x := bcode B
  let t := 2^(C*n)*(x.length+1)^d
  let outcome := fun (r : Fin t → Bool) => m.exec x (fun j => if h : j<t then r ⟨j,h⟩ else false) t (AtlasA.initial m)
  (∀ r, ∃ a, outcome r=some a ∧ a.work≤(x.length+1)^d) ∧
  2*(2^t) ≤ 3*countTrue (fun r => ∃ a, outcome r=some a ∧ ∃ z, shortest B z ∧ a.output=zout z)
def quantumSVP := ∃ (F : Bits → Atlas500.B.QC) (decode : Bits → Bits) (K d : Nat),
  Atlas500.B.uniformQC (fun _ => 0) (fun _ => 0) F ∧ AtlasA.FP decode ∧
  ∀ h n (Z : Fin h → Fin n → Int),
  let B : BasisMat h n := fun i j => (Z i j : ℚ)
  latticeBasis B →
  let x := code h ++ code n ++ (List.ofFn (fun i => (List.ofFn (fun j => signed (Z i j))).flatten)).flatten
  let c := F x
  let wave := c.gates.foldl Atlas500.B.qgate (Atlas500.B.basis (fun _ : Fin c.wires => false))
  c.gates.length≤K*(x.length+1)^d ∧ 2/3 ≤ ∑ y, if ∃ z, shortest B z ∧ decode (seqCode (fun b => [b]) x ++ List.ofFn y)=zout z
    then Complex.normSq (wave y) else 0
end
end TCS500.Full.D
