import GroupA.Computation
import Mathlib.Data.Nat.Lattice

namespace AtlasA
inductive Basis | dm | b2 | tc (ties : Bool) | acc (m : Nat) | paidDM deriving DecidableEq
inductive Kind | and | or | neg | majority | mod (m : Nat) | binary (truth : Fin 4 → Bool) | const (v : Bool)
structure Gate where
  kind : Kind
  wires : List Nat
structure Circuit where
  gates : List Gate
  outs : List Nat

def Gate.legal (b : Basis) (g : Gate) : Prop :=
  match g.kind, b with
  | .and, .tc _ | .or, .tc _ | .and, .acc _ | .or, .acc _ | .majority, .tc _ => g.wires ≠ []
  | .mod m, .acc k => m = k ∧ g.wires ≠ []
  | .and, _ | .or, _ => g.wires.length = 2
  | .neg, _ => g.wires.length = 1
  | .binary _, .b2 => g.wires.length = 2
  | .const _, .paidDM => g.wires = []
  | _, _ => False

def initials (b : Basis) (xs : List α) (z o : α) := if b = .paidDM then xs else xs ++ [z,o]
def Circuit.valid (C : Circuit) (n : Nat) (b : Basis) : Prop :=
  let first := n + (if b = .paidDM then 0 else 2)
  (∀ i : Fin C.gates.length, let g := C.gates[i.val]
    g.legal b ∧ ∀ j ∈ g.wires, j < first+i.val) ∧ ∀ j ∈ C.outs, j < first+C.gates.length

def Kind.eval (k : Kind) (strict : Bool) (v : Bits) : Bool :=
  match k with
  | .and => v.all id | .or => v.any id | .neg => !v[0]?.getD false
  | .majority => if strict then 2*v.count true > v.length else 2*v.count true ≥ v.length
  | .mod m => v.count true % m = 0
  | .binary f => f ⟨((v[0]?.getD false).toNat*2+(v[1]?.getD false).toNat)%4, Nat.mod_lt _ (by decide)⟩
  | .const b => b

def Circuit.eval (C : Circuit) (basis : Basis) (xs : Bits) : Bits :=
  let vals := C.gates.foldl (fun prev g => prev ++ [g.kind.eval (basis == .tc false)
    (g.wires.map fun i => prev.getD i false)]) (initials basis xs false true)
  C.outs.map fun i => vals.getD i false
def Circuit.depth (C : Circuit) (b : Basis) (n : Nat) : Nat :=
  let d := C.gates.foldl (fun prev g => prev ++ [1+ (g.wires.map fun i => prev.getD i 0).foldl max 0])
    (initials b (List.replicate n 0) 0 0)
  (C.outs.map fun i => d.getD i 0).foldl max 0
def Circuit.cost (C : Circuit) (withWires : Bool) :=
  C.gates.length + if withWires then (C.gates.map fun g => g.wires.length).sum else 0
def hasCircuit (b : Basis) (wires : Bool) (n size dep : Nat) (L : Lang) :=
  ∃ C : Circuit, C.valid n b ∧ C.cost wires ≤ size ∧ C.depth b n ≤ dep ∧
    C.outs.length = 1 ∧ ∀ x : Bits, x.length = n → (C.eval b x = [true] ↔ L x)
def Ppoly (L : Lang) := ∃ c k, ∀ n, hasCircuit .dm false n (poly c k n) (poly c k n) L
def thresholdClass (ties : Bool) (L : Lang) := ∃ c k d : Nat, ∀ n,
  hasCircuit (.tc ties) true n (poly c k n) d L
def NCone (L : Lang) := ∃ c k d : Nat, ∀ n, hasCircuit .dm true n (poly c k n) (d*logSize n) L

def TCS0021 := ∃ L, NP L ∧ ¬ Ppoly L
def TCS0020 := ∃ L, ExpClass true L ∧ ¬ Ppoly L
def TCS6535 := ∃ L, NCone L ∧ ¬ thresholdClass false L
def TCS7161 := ∃ L, ExpClass false L ∧ ¬ thresholdClass true L
def TCS1056 := ¬ ∃ mod depth c k : Nat, mod ≥ 2 ∧ ∀ n, hasCircuit (.acc mod) false n
  (poly c k n) depth (fun x => 2*x.count true ≥ x.length)

def TCS0015 := ∃ f : Bits → Bits, FP f ∧ (∀ x, (f x).length=x.length) ∧
  ∀ c n₀ : Nat, ∃ n ≥ max 1 n₀, ∀ C : Circuit, C.valid n .b2 →
  (∀ x : Bits, x.length=n → C.eval .b2 x = f x) → C.gates.length > c*n

def allBits : Nat → List Bits
  | 0 => [[]]
  | n+1 => (allBits n).map (false :: ·) ++ (allBits n).map (true :: ·)

def MCSP : Lang := fun x => ∃ (n s : Nat) (t : Bits), n ≥ 1 ∧ t.length = 2^n ∧ s ≤ t.length ∧
  x = pair t (bin s) ∧ ∃ C : Circuit, C.valid n .dm ∧ C.outs.length = 1 ∧ C.gates.length ≤ s ∧
    ((allBits n).map fun a => (C.eval .dm a).getD 0 false) = t
def TCS4786 := CompleteNP MCSP

inductive Formula (n : Nat) where
  | lit (i : Fin n) (polarity : Bool) | const (b : Bool)
  | and (f g : Formula n) | or (f g : Formula n)
def Formula.eval {n} : Formula n → Bits → Bool
  | .lit i b, x => x.getD i.val false == b | .const b, _ => b
  | .and f g, x => f.eval x && g.eval x | .or f g, x => f.eval x || g.eval x
def Formula.leaves {n} : Formula n → Nat
  | .lit .. => 1 | .const _ => 0 | .and f g | .or f g => f.leaves + g.leaves
noncomputable def fs (n : Nat) (f : Bits → Bool) : Nat :=
  sInf {k | ∃ T : Formula n, T.leaves = k ∧ ∀ x : Bits, x.length = n → T.eval x = f x}
def nonconstant (n : Nat) (f : Bits → Bool) := ∃ x y : Bits,
  x.length=n ∧ y.length=n ∧ f x ≠ f y
def TCS0017 := ∃ D : Nat, D ≥ 1 ∧ ∀ n m : Nat, n ≥ 1 → m ≥ 1 → ∀ f g : Bits → Bool,
  nonconstant n f → nonconstant m g → fs m g * fs n f ≤ D * fs (m*n)
    (fun x => g ((List.range m).map fun i => f ((x.drop (i*n)).take n)))
def TCS0019 := ∃ (f : Nat → Bits → Bool) (c : Nat), (∀ n ≥ 1, hasCircuit .dm false n (c*n)
  (c*n) (fun x => f n x = true)) ∧ ∀ k n₀ : Nat, ∃ n ≥ max 1 n₀, fs n (f n) > n^k

def enc3 : Fin 3 → Bits := fun x => [x.val=2, x.val=1]
def TCS7243 := ∃ c : Nat, ∀ n ≥ 1, ∃ C : Circuit, C.valid (2*n) .paidDM ∧ C.gates.length ≤ c*n ∧
  ∀ xs : List (Fin 3), xs.length=n → C.eval .paidDM (xs.flatMap enc3) =
    ((xs.filter (· != 2)) ++ List.replicate (xs.count 2) 2).flatMap enc3

def selections : Nat → List Nat → List (List Nat)
  | 0, _ => [[]]
  | _+1, [] => []
  | k+1, x::xs => (selections k xs).map (x::·) ++ selections (k+1) xs
def clauses (n : Nat) : List (List (Nat × Bool)) :=
  (List.range 4).flatMap fun k => (selections k (List.range n)).flatMap fun ids =>
    (allBits k).map fun signs => ids.zip signs
def truth3SAT (n : Nat) : Lang := fun table => ∃ assignment : Bits, assignment.length=n ∧
  ∀ item ∈ (clauses n).zip table, item.2=true → ∃ l ∈ item.1, assignment.getD l.1 false ≠ l.2
def TCS0016 := ∃ (d n₀ : Nat), d ≥ 1 ∧ ∀ n ≥ max 1 n₀, ∀ C : Circuit,
  C.valid (clauses n).length .b2 → C.outs.length=1 →
  (∀ x : Bits, x.length=(clauses n).length → (C.eval .b2 x = [true] ↔ truth3SAT n x)) →
  2^n ≤ C.gates.length^d

end AtlasA
