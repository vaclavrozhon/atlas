import GroupA.Network
import GroupD.Codes

namespace TCS500.Full.D
namespace JoinMPC
noncomputable section
open scoped Classical BigOperators

structure Schema where
  v : Nat
  r : Nat
  edge : Fin r → Finset (Fin v)
  nonempty : 0 < v
  inhabitedEdges : ∀ i, (edge i).Nonempty
  covers : ∀ j, ∃ i, j ∈ edge i
def rho (Q : Schema) : ℝ := sInf {c | ∃ x : Fin Q.r → ℝ, (∀ i, 0 ≤ x i) ∧
  (∀ j, 1 ≤ ∑ i ∈ Finset.univ.filter (fun i => j ∈ Q.edge i), x i) ∧ c=∑ i, x i}
abbrev W (w : Nat) := Fin (2^w)
structure Row (Q : Schema) (w : Nat) where
  rel : Fin Q.r
  data : {j : Fin Q.v // j ∈ Q.edge rel} → W w
def rowCode {Q w} (s : Row Q w) : Bits := code s.rel.val ++
  (List.finRange Q.v).flatMap fun j => if h : j ∈ Q.edge s.rel then binWidth w (s.data ⟨j,h⟩).val else []
def tupleCode {v w} (x : Fin v → W w) := (List.ofFn fun i => binWidth w (x i).val).flatten
def isJoin {Q w} (db : List (Row Q w)) (x : Fin Q.v → W w) :=
  ∀ i, ∃ s ∈ db, s.rel=i ∧ ∀ j, s.data j=x j.val

/-- Outgoing packets are individually addressed words. Transmitting one extra
word for a sender/header gives equivalent load up to a fixed factor. Destination
labels, saved local state and local tuple emissions are all computed by one TM. -/
structure Reply where
  saved : Bits
  sends : List (Nat × Nat)
  emitted : List Bits
  halt : Bool
def repCode (r : Reply) := seqCode (fun b => [b]) r.saved ++
  seqCode (fun z => code z.1++code z.2) r.sends ++ seqCode (seqCode (fun b => [b])) r.emitted ++ [r.halt]
structure Program where
  M : AtlasA.TM
  act : Bits → (Nat → Bool) → Reply
  realizes : ∀ x coins, ∃ t r, M.exec x coins t (AtlasA.initial M)=some r ∧ r.output=repCode (act x coins)
structure State where
  saved : Bits
  incoming : List (Nat × Nat)
  emitted : List Bits
  halted : Bool

def act {p} (P : Program) (m w : Nat) (t : Nat) (s : Fin p → State) (ω : AtlasA.Coins p) (i : Fin p) :=
  let z := s i
  if z.halted then (⟨z.saved,[],[],true⟩ : Reply) else P.act
    (code p++code m++code w++code t++code i.val++seqCode (fun b => [b]) z.saved++
      seqCode (fun msg => code msg.1++binWidth w msg.2) z.incoming) (ω t i)
def deliver {p} (r : Fin p → Reply) (i : Fin p) := (List.finRange p).flatMap fun j =>
  (r j).sends.filterMap (fun a => if a.1=i.val then some (j.val,a.2) else none)
def states {p} (P : Program) (m w : Nat) (init : Fin p → Bits) (ω : AtlasA.Coins p) : Nat → Fin p → State
  | 0,i => ⟨init i,[],[],false⟩
  | t+1,i => let prev := states P m w init ω t
             let r := act P m w t prev ω
             ⟨(r i).saved,deliver r i,(prev i).emitted++(r i).emitted,(r i).halt⟩

def fullJoin : Prop := ∀ Q : Schema, ∀ a ≥ 1, ∃ (P : Program) (C : ℝ) (R d : Nat),
  0 < C ∧ 1 ≤ R ∧ 1 ≤ d ∧ ∀ m p : Nat, 2 ≤ p → p^3 ≤ m →
  let w := a*((m+1).log2+1)
  ∀ init : Fin p → List (Row Q w),
  let db := (List.ofFn init).flatten
  db.length=m → db.Nodup → (∀ i, (init i).length ≤ 2*((m+p-1)/p)) →
  let src := fun i => seqCode rowCode (init i)
  let run := states P m w src
  (∀ ω, (∀ i, (run ω R i).halted=true) ∧
    ∀ t<R, ∀ i, ∀ z ∈ (act P m w t (run ω t) ω i).sends, z.1<p ∧ z.2<2^w) ∧
  AtlasA.probable R (fun ω =>
    (∀ t < R, ∀ i, (2*(run ω (t+1) i).incoming.length:Nat) ≤
      C*(m:ℝ)/(p:ℝ)^(1/rho Q)*(lg (m+2))^d) ∧
    (∀ i, ∀ y ∈ (run ω R i).emitted, ∃ x, isJoin db x ∧ y=tupleCode x) ∧
    (∀ x, isJoin db x → ∃ i, tupleCode x ∈ (run ω R i).emitted)) (1-1/(p:ℚ)^2)

end
end JoinMPC
end TCS500.Full.D
