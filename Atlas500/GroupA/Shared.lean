import GroupA.Languages

namespace AtlasA.Shared
inductive Action where
  | localStep (s : Bits)
  | read (r : Nat) (s : Bits)
  | write (r : Nat) (v s : Bits)
  | tas (r : Nat) (s : Bits)
  | ret (v s : Bits)
def Action.code : Action → Bits
  | .localStep s => codeNat 0++s | .read r s => codeNat 1++codeNat r++s
  | .write r v s => codeNat 2++codeNat r++pair v s | .tas r s => codeNat 3++codeNat r++s
  | .ret v s => codeNat 4++pair v s
structure Program where
  next : Bits → Action
  effective : Computed (fun s => (next s).code)
inductive Request | enqueue (v : Bits) | dequeue | propose (v : Nat)
def Request.code : Request → Bits | .enqueue v => [false,false]++v | .dequeue => [false,true] | .propose v => true::bin v
structure Call (n : Nat) where
  who : Fin n
  arg : Request
  start : Nat
  result : Option (Nat × Bits)
inductive Sched (n : Nat) | invoke (i : Fin n) (q : Request) | tick (i : Fin n)
structure Sys (n : Nat) where
  priv : Fin n → Bits
  pending : Fin n → Option Nat
  reg : Nat → Bits
  bits : Nat → Bool
  history : List (Call n)
  active : Fin n → Bool
def initial {n} (info : Nat) (init : Nat → Bits) : Sys n := ⟨fun i=>natListCode [n,info,i.val+1],fun _=>none,init,fun _=>false,[],fun _=>false⟩
def execute {n} (p : Program) (bound : Option Nat) (once : Bool) (inputs : Fin n → Fin n) (t : Nat) (ev : Sched n) (s : Sys n) : Sys n :=
  match ev with
  | .invoke i req =>
    let accepted := match req with
      | .enqueue _ | .dequeue => !once
      | .propose v => once && !s.active i && (v=(inputs i).val+1)
    if (s.pending i).isSome || !accepted then s else
      {s with priv:=Function.update s.priv i (tuple [[false],s.priv i,req.code]),
              pending:=Function.update s.pending i (some t), active:=Function.update s.active i true,
              history:=s.history++[⟨i,req,t,none⟩]}
  | .tick i => match s.pending i with
    | none => s
    | some birth =>
      let upd := fun x => {s with priv:=Function.update s.priv i x}
      let legal := fun (r : Nat) => bound.elim true (fun k => decide (r<k))
      match p.next (s.priv i) with
      | .localStep v => upd v
      | .read r h => if legal r then upd (tuple [[true],h,s.reg r]) else s
      | .write r v h => if legal r then {upd h with reg:=Function.update s.reg r v} else s
      | .tas r h => if once then s else {upd (tuple [[true],h,[s.bits r]]) with bits:=Function.update s.bits r true}
      | .ret v h => {upd h with pending:=Function.update s.pending i none, history:=s.history.map fun c =>
          if c.start=birth then {c with result:=some (t,v)} else c}
def config {n} (p : Program) (B : Option Nat) (once : Bool) (I : Fin n → Fin n) (s : Sys n)
    (scheduler : Nat → Sched n) : Nat → Sys n
  | 0 => s | t+1 => execute p B once I t (scheduler t) (config p B once I s scheduler t)
def finished {n} (s : Sys n) (t : Nat) := ∃ c ∈ s.history, c.start=t ∧ c.result.isSome=true
def TCS7337 := ∀ (n k r : Nat), 1≤k → k<n → ∀ (p : Program) (init : Nat → Bits),
  (∀ (I : Fin n → Fin n) (sched : Nat → Sched n) (t : Nat),
    let s:=config p (some r) true I (initial k init) sched t
    let decisions:=s.history.filterMap fun c => c.result.map Prod.snd
    (decisions.toFinset.card≤k ∧ ∀ v ∈ decisions, ∃ c ∈ s.history, ∃ j, c.arg=.propose j ∧ v=bin j) ∧
    ∀ i birth, s.pending i=some birth → ∃ f, finished (config p (some r) true I s (fun _=>.tick i) f) birth) →
  n-k+1≤r
def fifo (queue : List Bits) : Request → Option (Bits × List Bits)
  | .enqueue x => some ([false,false],queue++[x])
  | .dequeue => match queue with | [] => some ([false,true],[]) | x::xs => some (true::x,xs)
  | .propose _ => none
def sequential {n} (queue : List Bits) : List (Call n) → Prop
  | [] => True
  | c::cs => ∃ v q, fifo queue c.arg=some (v,q) ∧ (∀ t b, c.result=some (t,b) → b=v) ∧ sequential q cs
def linearizable {n} (hs : List (Call n)) :=
  ∃ linear : List (Call n), (linear.map Call.start).Nodup ∧ (∀ c ∈ linear, c ∈ hs) ∧
    (∀ c ∈ hs, c.result.isSome=true → c ∈ linear) ∧
    linear.Pairwise (fun a b => ¬∃ t v, b.result=some (t,v) ∧ t<a.start) ∧ sequential [] linear
def TCS3416 := ∀ n ≥ 2, ∃ p : Program, ∀ sched : Nat → Sched n,
  let s := config p none false id (initial 0 (fun _=>[])) sched
  (∀ t, linearizable (s t).history) ∧
  ∀ t i birth, (s t).pending i=some birth → (∀ m, ∃ j ≥ m, sched j=.tick i) → ∃ j ≥ t, finished (s j) birth
end AtlasA.Shared
