import GroupD.Interactive
import GroupD.Games
import Mathlib.Topology.Algebra.InfiniteSum.Real

namespace TCS500.Full.D
namespace Auction
noncomputable section
open scoped BigOperators Classical
abbrev Bundle (m : Nat) := Finset (Fin m)
abbrev Value (m : Nat) := Bundle m → ℚ
abbrev Profile (n m : Nat) := Fin n → Value m
abbrev Allocation (n m : Nat) := Fin m → Option (Fin n)
abbrev Outcome (n m : Nat) := Allocation n m × (Fin n → ℚ)
def listOfSets (m : Nat) : List (Bundle m) := (List.finRange m).foldr
  (fun i xs => xs ++ xs.map (insert i)) [∅]
def vec {α : Type} {n : Nat} (enc : α → Bits) (xs : Fin n → α) := (List.ofFn (fun i => enc (xs i))).flatten
def mask {m} (S : Bundle m) := List.ofFn (fun j : Fin m => decide (j ∈ S))
def values {m} (v : Value m) := (listOfSets m).flatMap (fun s => ratCode (v s))
def shares {n m} (a : Allocation n m) (i : Fin n) : Bundle m := Finset.univ.filter (fun j => a j=some i)
def welfare {n m} (v : Profile n m) (a : Allocation n m) := ∑ i, v i (shares a i)
def utility {n m} (v : Value m) (i : Fin n) (z : Outcome n m) := v (shares z.1 i)-z.2 i
def outCode {n m} (z : Outcome n m) : Bits :=
  vec (fun o : Option (Fin n) => code (o.elim 0 (fun i => i.val+1))) z.1 ++ vec ratCode z.2
def adm {m} (B : Nat) (submod : Bool) (v : Value m) := v ∅=0 ∧
  (∀ S, 0 ≤ v S ∧ (v S).num.natAbs < 2^B ∧ (v S).den < 2^B) ∧ Monotone v ∧
  ∀ S T, if submod then v (S ∪ T)+v (S ∩ T) ≤ v S+v T else v (S ∪ T) ≤ v S+v T
def mean {t} (f : (Fin t → Bool) → ℝ) := (∑ r, f r)/(2^t:Nat)
def pub (n m B : Nat) := code n++code m++code B
/-- The scheduler can post its final output, or select the next single-bit sender.
The public random tape is replayed from its start on each call. The fixed fuel is
invisible to both programs. Arbitrary local states can be recomputed from the tape,
public transcript and private table; there is no bound on that computation. -/
def board {n m t} (sched sender : Machine) (B : Nat) (v : Profile n m) (r : Fin t → Bool) :
    Nat → Bits → Option (Bits × Nat)
  | 0,_ => none
  | fuel+1,h => do
    let x := pub n m B ++ seqCode (fun b => [b]) h
    let (_,s) ← run sched t r (initial sched x)
    match s with
    | false::out => return (out,h.length+out.length)
    | true::who =>
      let j ← (List.range (n+1)).find? (fun k => code k=who)
      let privateTable := if hj : j<n then values (v ⟨j,hj⟩) else []
      let (_,ans) ← run sender t r (initial sender (x++code j++privateTable))
      match ans with | [b] => board sched sender B v r fuel (h++[b]) | _ => none
    | [] => none

def universallyTruthful : Prop := ∃ (sched sender : Machine) (C : ℝ) (K d : Nat), 1 ≤ C ∧
  ∀ n m B : Nat, 1 ≤ n → 1 ≤ m → 1 ≤ B →
  ∃ (t : Nat) (out : Profile n m → (Fin t → Bool) → Outcome n m),
  ∀ v, (∀ i, adm B true (v i)) →
    (∀ r, ∃ cost, board sched sender B v r (K*(n+m+B+1)^d+1) []=some (outCode (out v r),cost) ∧
      cost ≤ K*(n+m+B+1)^d) ∧
    (∀ i w, adm B true w → ∀ r, utility (v i) i (out (Function.update v i w) r) ≤ utility (v i) i (out v r)) ∧
    ∀ a, (welfare v a:ℝ) ≤ C*mean (fun r => (welfare v (out v r).1 : ℝ))

/-- The order of listOfSets is lexicographic on characteristic vectors, with false
preceding true. The demand answer encodes the selected bundle followed by its value. -/
def demand {m} (v : Value m) (pr : Fin m → ℚ) : Bundle m :=
  let score (S : Bundle m) := v S-∑ j ∈ S, pr j
  ((listOfSets m).find? (fun S => ∀ T : Bundle m, score T ≤ score S)).getD ∅
def answers {n m} (v : Profile n m) (q ans : Bits) :=
  (∃ i S, q=false::(code i.val++mask S) ∧ ans=ratCode (v i S)) ∨
  (∃ (i : Fin n) (pr : Fin m → ℚ), (∀ j, 0 ≤ pr j) ∧ q=true::(code i.val++vec ratCode pr) ∧
    ans=mask (demand (v i) pr)++ratCode (v i (demand (v i) pr)))
def oracleOf (rel : Bits → Bits → Prop) (q : Bits) : Option Bits :=
  if h : ∃ ans, rel q ans then some h.choose else none

/-- A stateful bit machine with a query buffer and a stream of answer bits. A
successful query costs one instruction plus its entire reply length. Such a charge
also covers reading the reply when the machine skips part of it. Output and query
bits must be emitted one at a time. Each instruction consumes a fair bit. -/
inductive Port where | wait | queryBit (b : Bool) | send | read | emit (b : Bool)
structure OracleProgram where
  q : Nat
  g : Nat
  tapes : Nat
  step : Fin (q+1) → (Fin (tapes+1) → Fin (g+3)) → Option Bool → Bool →
    Option (Fin (q+1) × (Fin (tapes+1) → Fin (g+3)) × (Fin (tapes+1) → Fin 3) × Port)
structure State (M : OracleProgram) where
  st : Fin (M.q+1)
  head : Fin (M.tapes+1) → Int
  tape : Fin (M.tapes+1) → Int → Fin (M.g+3)
  pending : Bits
  reply : Bits
  out : Bits
  seen : List Bits
  readCost : Nat

def start (M : OracleProgram) (x : Bits) : State M :=
  ⟨0,fun _ => 0,fun i p => if i=0 ∧ 0≤p then match x[p.toNat]? with
    | some true => 2 | some false => 1 | none => 0 else 0,[],[],[],[],0⟩
abbrev TraceResult := Bits × List Bits × Nat
def runOracle (M : OracleProgram) (O : Bits → Option Bits) (exactStop : Bool) : Bits → State M → Option TraceResult
  | [],_ => none
  | b::bs,s => do
    match M.step s.st (fun i => s.tape i (s.head i)) s.reply.head? b with
    | none => if !exactStop || bs.isEmpty then return (s.out.reverse,s.seen,s.readCost) else none
    | some (q,w,dir,a) =>
      let z : State M := {s with
        st:=q
        head:=fun i => max 0 (s.head i+(dir i).val-1)
        tape:=fun i p => if i≠0 ∧ p=s.head i then w i else s.tape i p}
      match a with
      | .wait => runOracle M O exactStop bs z
      | .read => runOracle M O exactStop bs {z with reply:=z.reply.tail}
      | .emit bit => runOracle M O exactStop bs {z with out:=bit::z.out}
      | .queryBit bit => runOracle M O exactStop bs {z with pending:=bit::z.pending}
      | .send =>
        let ans ← O z.pending.reverse
        runOracle M O exactStop bs {z with pending:=[],reply:=ans,seen:=ans::z.seen,readCost:=z.readCost+ans.length}

def exactRun (M : OracleProgram) (O : Bits → Option Bits) := runOracle M O true

def truthfulSubadditive : Prop := ∃ (M : OracleProgram) (α : ℝ) (K d : Nat), 0 < α ∧
  ∀ n m L : Nat, 1 ≤ n → 1 ≤ m → 1 ≤ L →
  let t := K*(n+m+L+1)^d
  ∃ out : Profile n m → (Fin t → Bool) → Outcome n m, ∀ v, (∀ i, adm L false (v i)) →
  (∀ r, ∃ replies c, runOracle M (oracleOf (answers v)) false (List.ofFn r) (start M (pub n m L)) =
          some (outCode (out v r), replies, c) ∧ c ≤ t ∧ ∀ i, 0 ≤ (out v r).2 i) ∧
  (∀ i, 0 ≤ mean (fun r => (utility (v i) i (out v r):ℝ))) ∧
  (∀ i w, adm L false w →
    mean (fun r => (utility (v i) i (out (Function.update v i w) r):ℝ)) ≤
    mean (fun r => (utility (v i) i (out v r):ℝ))) ∧
  ∀ a, α*(welfare v a:ℝ) ≤ mean (fun r => (welfare v (out v r).1:ℝ))

structure Prior (n : Nat) where
  size : Fin n → Nat
  value : (i : Fin n) → Fin (size i) → ℚ
  weight : (i : Fin n) → Fin (size i) → ℚ
  distinct : ∀ i, Function.Injective (value i)
  positive : ∀ i j, 0 ≤ value i j ∧ 0 < weight i j
  normalized : ∀ i, ∑ j, weight i j=1
abbrev Report {n} (P : Prior n) := (i : Fin n) → Fin (P.size i)
def priorCode {n} (P : Prior n) := vec (fun i : Fin n => code (P.size i)++
  vec (fun j => ratCode (P.value i j)++ratCode (P.weight i j)) (fun j : Fin (P.size i) => j)) (fun i => i)
def reportCode {n} (P : Prior n) (v : Report P) := vec ratCode (fun i => P.value i (v i))
def singleUtility {n} (i : Fin n) (x : ℚ) (z : (Fin n → ℚ) × (Fin n → ℚ)) := x*z.1 i-z.2 i
def singleWelfare {n} (P : Prior n) (v : Report P) (a : Fin n → ℚ) := ∑ i, P.value i (v i)*a i
/-- Finite, prefix-free halting words are disjoint cylinders of fair-coin
probability 2^(-length); their countable sum accommodates unbounded stopping times. -/
def weighted (go : Bits → Option TraceResult) (f : Bits → TraceResult → ℝ) (r : Bits) : ℝ :=
  match go r with | none => 0 | some a => (1/2:ℝ)^r.length*f r a

def blackBoxTruth : Prop := ∃ (M : OracleProgram) (K d : Nat), ∀ n B : Nat, ∀ P : Prior n,
  ∀ A : Report P → Fin n → ℚ, (∀ v i, 0 ≤ A v i ∧ A v i ≤ 1 ∧ (A v i).num.natAbs < 2^B ∧ (A v i).den < 2^B) →
  let O := oracleOf (fun q a => ∃ v, q=reportCode P v ∧ a=vec ratCode (A v))
  let go v r := exactRun M O r (start M (pub n (priorCode P).length B++priorCode P++reportCode P v))
  ∃ out : Report P → Bits → ((Fin n → ℚ) × (Fin n → ℚ)),
  (∀ v, Summable (weighted (go v) (fun _ _ => 1)) ∧ (∑' r, weighted (go v) (fun _ _ => 1) r)=1 ∧
    let cost := weighted (go v) (fun r a => (r.length+a.2.2:Nat))
    Summable cost ∧ (∑' r, cost r) ≤ K*(n+(priorCode P).length+B+1)^d ∧
    (∀ r y obs c, go v r=some (y,obs,c) →
      y=vec ratCode (out v r).1++vec ratCode (out v r).2 ∧ vec ratCode (out v r).1 ∈ obs) ∧
    ∀ i, Summable (weighted (go v) (fun r _ => |((out v r).2 i:ℝ)|))) ∧
  (∀ v i j, let alt : Report P := Function.update v i j
            let payoff w := ∑' r, weighted (go w) (fun s _ => (singleUtility i (P.value i (v i)) (out w s):ℝ)) r
            payoff alt ≤ payoff v) ∧
  (∑ v : Report P, (∏ i, (P.weight i (v i):ℝ))*(singleWelfare P v (A v):ℝ)) ≤
    ∑ v : Report P, (∏ i, (P.weight i (v i):ℝ))*
      ∑' r, weighted (go v) (fun s _ => (singleWelfare P v (out v s).1:ℝ)) r

end
end Auction
end TCS500.Full.D
