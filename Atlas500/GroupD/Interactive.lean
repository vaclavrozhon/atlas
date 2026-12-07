import GroupD.GraphTargets
import GroupD.Databases
namespace TCS500.Full.D
open scoped BigOperators Classical
noncomputable section
/-- Each stage receives the original input and its transcript. With polynomial total
time this replay convention adds at most polynomial overhead; for query counts local work is free. -/
def dialogue (m : Machine) (x : Bits) (oracle : Bits → Option Bits) (localTime : Nat) :
    (fuel : Nat) → (Nat → Bool) → (Nat → Nat) → List Bits → Nat → Option (Bits × Nat)
  | 0,_,_,_,_ => none
  | i+1,r,u,h,c => do
    let (_,msg) ← detRun m (seqCode (fun b => [b]) x ++ seqCode (seqCode (fun b => [b])) h) localTime
    match msg with
    | false::out => return (out,c)
    | [true,false] => dialogue m x oracle localTime i r u (h++[[r i]]) c
    | [true,true,false] => dialogue m x oracle localTime i r u (h++[code (u i)]) (c+1)
    | true::true::true::query => do
        let a ← oracle query
        dialogue m x oracle localTime i r u (h++[a]) (c+1)
    | _ => none
def bitAnswer (out : Bits) : Prop := ∃ b : Bool, out = [b]
def queryRun (m : Machine) (x : Bits) (ref : Bits → Option Bits) (vertexCount budget : Nat)
    (wellFormed spec : Bits → Prop) : Prop :=
  ∃ t : Nat, let U := Fin (max 1 vertexCount)
  let runIt := fun (s : (Fin t → Bool) × (Fin t → U)) => dialogue m x ref t t
    (fun j => if h : j<t then s.1 ⟨j,h⟩ else false)
    (fun j => if h : j<t then (s.2 ⟨j,h⟩).val else 0) [] 0
  (∀ s, ∃ o c, runIt s=some (o,c) ∧ c≤budget ∧ wellFormed o) ∧
  2*Fintype.card ((Fin t → Bool) × (Fin t → U)) ≤ 3*countTrue (fun s => ∃ o c, runIt s=some (o,c) ∧ spec o)

def distProp {n} (P : UG n → Prop) (G : UG n) : ℚ := if n≤1 then 0 else
  ((sInf {k : Nat | ∃ H : UG n, AtlasA.simple H ∧ P H ∧ k=differentEdges G H}:Nat):ℚ)/(n.choose 2)
def adjOracle {n} (G : UG n) (q : Bits) : Option Bits :=
  let pairs := (List.finRange n).flatMap (fun i => (List.finRange n).map (fun j => (i,j)))
  (pairs.find? (fun (i,j) => i≠j ∧ q=code i.val++code j.val)).map (fun (i,j) => [G i j])
def denseTest (P : (n : Nat) → UG n → Prop) (estimate : Bool) := ∃ (m : Machine) (C a : Nat),
  1 ≤ C ∧ 1 ≤ a ∧ ∀ n ≥ 1, ∀ t ≥ 2, ∀ G : UG n, AtlasA.simple G →
  queryRun m (code n++code t) (adjOracle G) 1 (C*t^a)
    (fun o => if estimate then ∃ q : ℚ, o=ratCode q else bitAnswer o) (fun o =>
    if estimate then ∃ q : ℚ, o=ratCode q ∧ |q-distProp (P n) G|≤1/(t:ℚ) else
    (P n G → o=[true]) ∧ (1/(t:ℚ)≤distProp (P n) G → o=[false]))
def testEstimation := ∀ P : (n : Nat) → UG n → Prop,
  (∀ n ≥ 1, ∃ G : UG n, AtlasA.simple G ∧ P n G) →
  (∀ n (G : UG n), AtlasA.simple G → ∀ e : Equiv.Perm (Fin n), P n G ↔ P n (fun i j => G (e i) (e j))) →
  denseTest P false → denseTest P true

abbrev Neighbors (n d : Nat) := Fin n → Fin d → Option (Fin n)
def listsGraph {n d} (R : Neighbors n d) (G : UG n) := ∀ i,
   ((List.ofFn (R i)).filterMap id).Nodup ∧ (∀ a b, a<b → R i a=none → R i b=none) ∧ ∀ j, G i j=true ↔ ∃ k, R i k=some j
def incidence {n d} (R S : Neighbors n d) (bits : Bits) : Option Bits := do
  let flag ← bits.head?
  let entries := (List.finRange n).flatMap (fun i => (List.finRange d).map (fun j => (i,j)))
  let (i,j) ← entries.find? (fun (a,b) => bits=flag::(code a.val++code b.val))
  return match (if flag then S else R) i j with | none => [false] | some v => true::code v.val
def isoTesting := ∃ (m : Machine) (Q : Nat → Nat → Nat → Nat),
  (∀ d ≥ 1, ∀ q ≥ 2, ∀ ε : ℝ, 0<ε → ∃ N : Nat, ∀ n ≥ max 1 N, (Q n d q:ℝ) ≤ ε*n) ∧
  ∀ n ≥ 1, ∀ d ≥ 1, ∀ q ≥ 2, ∀ (G H : UG n) (R S : Neighbors n d),
  AtlasA.simple G → AtlasA.simple H → listsGraph R G → listsGraph S H →
  let diff := fun (e : Equiv.Perm (Fin n)) => differentEdges G (fun i j => H (e i) (e j))
  queryRun m (code n++code d++code q) (incidence R S) n (Q n d q) bitAnswer (fun out =>
    ((∃ e, diff e=0) → out=[true]) ∧ ((∀ e, d*n≤q*diff e) → out=[false]))
/-- Deterministic Turing reduction to a string-valued oracle. No random or sample
instruction is needed: their fixed zero answers can be generated locally. -/
def cook (f g : Bits → Bits) := ∃ (m : Machine) (C k : Nat), ∀ x, let t := C*(x.length+1)^k
  ∃ c, dialogue m x (fun q => some (g q)) t t (fun _ => false) (fun _ => 0) [] 0=some (f x,c)
def bitOf (L : Lang) (x : Bits) := [decide (L x)]
def oligomorphic {σ U} (db : Rel σ U) := ∀ k : Nat, ∃ reps : List (Fin k → U), ∀ t : Fin k → U,
  ∃ s ∈ reps, ∃ e : U ≃ U, (∀ i u, db i u ↔ db i (e ∘ u)) ∧ t=e ∘ s
def omegaCSP := ∀ L : Lang, isNP L → ∃ (σ : Sig) (U : Type) (db : Rel σ U), Nonempty U ∧
  (∃ f : U → Nat, Function.Injective f) ∧ oligomorphic db ∧ cook (bitOf L) (bitOf (csp db)) ∧ cook (bitOf (csp db)) (bitOf L)
end
end TCS500.Full.D
