import GroupA.Models

namespace AtlasA
attribute [local instance] Classical.propDecidable
structure VPA (a q z : Nat) where
  start : Fin q
  final : Fin q → Bool
  role : Fin a → Fin 3
  push : Fin q → Fin a → Option (Fin z) → Option (Fin q × Fin z)
  pop : Fin q → Fin a → Fin z → Option (Fin q)
  internal : Fin q → Fin a → Option (Fin z) → Option (Fin q)
def VPA.step {a q z} (A : VPA a q z) (s : Fin q × List (Fin z)) (c : Fin a) : Option (Fin q × List (Fin z)) :=
  match (A.role c).val with
  | 0 => (A.push s.1 c s.2.head?).map (fun (q,v) => (q,v::s.2))
  | 1 => match s.2 with | [] => none | v::vs => (A.pop s.1 c v).map (·,vs)
  | _ => (A.internal s.1 c s.2.head?).map (·,s.2)
def VPA.accept {a q z} (A : VPA a q z) (w : Word a) := ∃ t, w.foldlM A.step (A.start,[])=some (t,[]) ∧ A.final t=true
inductive AK | and | or | neg | oracle deriving DecidableEq
structure AGate where
  kind : AK
  wires : List Nat
def reducedTo (K L : Lang) := ∃ c d k : Nat, ∀ n, ∃ (gs : List AGate) (out : Nat),
  let mask:=gs.foldl (fun (acc : Bits) g => acc++[g.kind=.oracle || g.wires.any (fun i => acc.getD i false)]) (List.replicate (n+2) false)
  let depth:=gs.foldl (fun (acc : List Nat) g => acc++[1+(g.wires.map (fun i => acc.getD i 0)).foldl max 0]) (List.replicate (n+2) 0)
  gs.length+(gs.map (fun g => g.wires.length)).sum ≤ poly c k n ∧ out<n+2+gs.length ∧ depth.getD out 0 ≤ d ∧
  (∀ i : Fin gs.length, let g:=gs[i]; (∀ j ∈ g.wires, j<n+2+i.val) ∧ (g.kind=.neg → g.wires.length=1) ∧
    (g.kind=.oracle → ∀ j ∈ g.wires, mask.getD j false=false)) ∧
  ∀ x : Bits, x.length=n → let vals:=gs.foldl (fun (vs : Bits) g => let args:=g.wires.map (fun i => vs.getD i false)
    vs++[match g.kind with | .and => args.all id | .or => args.any id | .neg => !args.getD 0 false | .oracle => decide (L args)]) (x++[false,true])
    K x ↔ vals.getD out false=true
def TCS2243 := ∀ (a q z k : Nat) (A : VPA a q z) (code : Fin a → Bits), 0<k → (∀ x, (code x).length=k) →
  Function.Injective code → let L:=fun x => ∃ w, w.flatMap code=x ∧ A.accept w
    thresholdClass false L ∨ NCone L ∧ ∀ K, NCone K → reducedTo K L

structure ClockAtom (k : Nat) where
  lhs : Fin k
  sub : Option (Fin k)
  bound : Int
  op : Fin 5
def ClockAtom.val {k} (a : ClockAtom k) (v : Fin k → ℝ) :=
  let d:=v a.lhs - a.sub.elim 0 v
  match a.op.val with | 0 => d=a.bound | 1 => d<a.bound | 2 => d≤a.bound | 3 => d>a.bound | _ => d≥a.bound
abbrev ClockGuard (k : Nat) := Fml (Option (ClockAtom k))
structure TimedEdge (a n k : Nat) where
  src : Fin n
  dst : Fin n
  sym : Option (Fin a)
  guard : ClockGuard k
  reset : Finset (Fin k)
def TimedEdge.enabled {a n k} (e : TimedEdge a n k) (v : Fin k → ℝ) :=
  e.guard.eval (fun at₀ (_ : Nat → Unit) => at₀.elim True (·.val v)) (fun _=>())
structure Timed (a n k : Nat) where
  start : Fin n → Bool
  final : Fin n → Bool
  edges : List (TimedEdge a n k)
  guards : ∀ e ∈ edges, e.guard.all (fun _=>True) (fun _=>False)
def optFin {k} (v : Option (Fin k)) := v.elim 0 (fun i => i.val+1)
def Timed.code {a n k} (A : Timed a n k) := [a,n,k].flatMap codeNat ++ List.ofFn A.start ++ List.ofFn A.final ++
  tuple (A.edges.map fun e => [e.src.val,e.dst.val,optFin e.sym].flatMap codeNat ++
    e.guard.code (fun x => x.elim [false] (fun t => true::([t.lhs.val,optFin t.sub,t.op.val].flatMap codeNat ++ intCode t.bound))) ++
    List.ofFn fun i => decide (i ∈ e.reset))
inductive TimedRun {a n k} (A : Timed a n k) : Fin n → (Fin k → ℝ) → ℝ → List (Fin a × ℝ) → Prop where
  | start {q} : A.start q=true → TimedRun A q (fun _=>0) 0 []
  | move {q v time w} {e : TimedEdge a n k} {t : ℝ} :
    TimedRun A q v time w → e ∈ A.edges → e.src=q → time≤t →
    e.enabled (fun i => v i+t-time) →
    TimedRun A e.dst (fun i => if i ∈ e.reset then 0 else v i+t-time) t (w++(e.sym.map (·,t)).toList)
def Timed.lang {a n k} (A : Timed a n k) (w : List (Fin a × ℝ)) := ∃ q v t, A.final q=true ∧ TimedRun A q v t w
def Timed.deterministic {a n k} (A : Timed a n k) := (∃! q, A.start q=true) ∧ (∀ e ∈ A.edges, e.sym≠none) ∧
  ∀ e ∈ A.edges, ∀ f ∈ A.edges, ∀ v : Fin k → ℝ, (∀ i, 0≤v i) → e.src=f.src → e.sym=f.sym →
    e.enabled v → f.enabled v → e.dst=f.dst ∧ e.reset=f.reset
def TCS0138 := Recursive fun x => ∃ (a n m k j : Nat) (A : Timed a n k) (B : Timed a m j), x=pair A.code B.code ∧
  ∃ (l r : Nat) (S : Timed a l r), S.deterministic ∧ ∀ w, (A.lang w → S.lang w) ∧ (S.lang w → ¬B.lang w)

inductive PT (S : Type) | var (i : Nat) | sort (s : S) | app (u v : PT S) | lam (a t : PT S) | pi (a t : PT S)
def PT.lift {S} (k : Nat) : PT S → PT S
  | .var i => .var (if k ≤ i then i+1 else i) | .sort s => .sort s
  | .app u v => .app (u.lift k) (v.lift k) | .lam a t => .lam (a.lift k) (t.lift (k+1))
  | .pi a t => .pi (a.lift k) (t.lift (k+1))
def PT.sub {S} (k : Nat) (v : PT S) : PT S → PT S
  | .var i => if i=k then v else .var (if k < i then i-1 else i) | .sort s => .sort s
  | .app a b => .app (PT.sub k v a) (PT.sub k v b)
  | .lam a t => .lam (PT.sub k v a) (PT.sub (k+1) (v.lift 0) t)
  | .pi a t => .pi (PT.sub k v a) (PT.sub (k+1) (v.lift 0) t)
inductive BStep {S} : PT S → PT S → Prop where
  | beta (a t v) : BStep (.app (.lam a t) v) (PT.sub 0 v t)
  | appL {s t} (u) : BStep s t → BStep (.app s u) (.app t u)
  | appR {s t} (u) : BStep s t → BStep (.app u s) (.app u t)
  | lamL {s t} (u) : BStep s t → BStep (.lam s u) (.lam t u)
  | lamR {s t} (u) : BStep s t → BStep (.lam u s) (.lam u t)
  | piL {s t} (u) : BStep s t → BStep (.pi s u) (.pi t u)
  | piR {s t} (u) : BStep s t → BStep (.pi u s) (.pi u t)
inductive Typing {S : Type} (ax : S → S → Prop) (rule : S → S → S → Prop) : List (PT S) → PT S → PT S → Prop where
  | axiom {s t} : ax s t → Typing ax rule [] (.sort s) (.sort t)
  | var {Γ A s} : Typing ax rule Γ A (.sort s) → Typing ax rule (A::Γ) (.var 0) (A.lift 0)
  | weak {Γ t A C s} : Typing ax rule Γ t A → Typing ax rule Γ C (.sort s) → Typing ax rule (C::Γ) (t.lift 0) (A.lift 0)
  | pi {Γ A B s t r} : Typing ax rule Γ A (.sort s) → Typing ax rule (A::Γ) B (.sort t) → rule s t r →
      Typing ax rule Γ (.pi A B) (.sort r)
  | lam {Γ A B t s} : Typing ax rule (A::Γ) t B → Typing ax rule Γ (.pi A B) (.sort s) → Typing ax rule Γ (.lam A t) (.pi A B)
  | app {Γ A B t u} : Typing ax rule Γ t (.pi A B) → Typing ax rule Γ u A → Typing ax rule Γ (.app t u) (PT.sub 0 u B)
  | conv {Γ t A B s} : Typing ax rule Γ t A → Typing ax rule Γ B (.sort s) → Relation.EqvGen BStep A B → Typing ax rule Γ t B
def TCS6583 := ∀ (S : Type) (ax : S→S→Prop) (rules : S→S→S→Prop),
  (∀ Γ t T, Typing ax rules Γ t T → ∃ u, Relation.ReflTransGen BStep t u ∧ ¬∃ w, BStep u w) →
  ∀ Γ t T, Typing ax rules Γ t T → ¬∃ seq : Nat→PT S, seq 0=t ∧ ∀ i, BStep (seq i) (seq (i+1))
end AtlasA
