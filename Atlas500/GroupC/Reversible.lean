import GroupC.Machines
namespace Atlas500.GroupC
open AtlasA
noncomputable section
/-- All configurations, including unreachable ones. The first two tapes have fixed
external roles; extra unused tapes or symbols can be added at constant overhead. -/
structure RTM where
  q : ℕ
  g : ℕ
  t : ℕ
  table : Fin (q+1) → (Fin (t+2) → Fin (g+5)) →
    Option (Fin (q+1) × (Fin (t+2) → Fin (g+5)) × (Fin (t+2) → Motion))
structure RTape (M : RTM) where
  q : Fin (M.q+1)
  heads : Fin (M.t+2) → ℤ
  contents : Fin (M.t+2) → ℤ → Fin (M.g+5)
def rUnaryMove : Motion → ℕ | .left => 0 | .stay => 1 | .right => 2
def allScans (t g : ℕ) : List (List ℕ) :=
  (List.range t).foldr (fun _ xs => (List.range g).flatMap (fun a => xs.map (a::·))) [[]]
def RTM.enc (M : RTM) :=
  codeNat M.q++codeNat M.g++codeNat M.t++
  (List.ofFn fun i : Fin (M.q+1) => (allScans (M.t+2) (M.g+5)).flatMap (fun l =>
    let scan (j : Fin (M.t+2)) : Fin (M.g+5) := ⟨l.getD j.val 0 % (M.g+5),Nat.mod_lt _ (by omega)⟩
    match M.table i scan with | none => [false] | some (q,wr,mv) => true::(codeNat q.val++
      (List.ofFn fun a => codeNat (wr a).val++codeNat (rUnaryMove (mv a))).flatten))).flatten
def RTM.next (M : RTM) (s : RTape M) : Option (RTape M) := do
  let (q,wr,mv) ← M.table s.q (fun i => s.contents i (s.heads i))
  return ⟨q,fun i => shift (s.heads i) (mv i),fun i => Function.update (s.contents i) (s.heads i) (wr i)⟩
def tapeWord {M : RTM} (x : Bits) (p : ℤ) : Fin (M.g+5) :=
  if p < 0 then 0 else if p=0 then 3 else if p=(x.length+1:ℕ) then 4 else
  match x[p.toNat-1]? with | some true => 2 | some false => 1 | none => 0
def rtStart (M : RTM) (x : Bits) : RTape M :=
  ⟨0,fun _ => 0,fun i p => if i=0 then tapeWord x p else 0⟩
def RTM.atTime (M : RTM) (x : Bits) : ℕ → Option (RTape M)
  | 0 => some (rtStart M x)
  | n+1 => (M.atTime x n).bind M.next
def RTM.halts (M : RTM) (x : Bits) (t : ℕ) (s : RTape M) := M.atTime x t=some s ∧ M.next s=none
def RTM.used (M : RTM) (x : Bits) (t : ℕ) : ℕ :=
  ∑ i : Fin (M.t+2), ((if i=0 then (Finset.range (x.length+2)).image Int.ofNat else ∅) ∪
    ((List.range (t+1)).filterMap (fun j => (M.atTime x j).map (fun s => s.heads i))).toFinset).card
def RTM.valid (M : RTM) := ∀ x t s, M.halts x t s → ∃ y, ∀ p, s.contents 0 p=tapeWord y p
def RTM.reversible (M : RTM) := ∀ a b c, M.next a=some c → M.next b=some c → a=b
def TCS7256 : Prop := ∃ compiler, Computed compiler ∧ ∀ M : RTM, M.valid →
  ∃ (R : RTM) (c d : ℕ), compiler M.enc=R.enc ∧ R.reversible ∧ 1 ≤ c ∧ 1 ≤ d ∧
  ∀ x, ((∃ t s, M.halts x t s) ↔ ∃ t s, R.halts x t s) ∧
    ∀ t s y, M.halts x t s → (∀ p, s.contents 0 p=tapeWord y p) →
    ∃ u a, R.halts x u a ∧ (∀ p, a.contents 0 p=tapeWord x p ∧ a.contents 1 p=tapeWord y p) ∧
    (∀ i, 2 ≤ i.val → ∀ p, a.contents i p=0) ∧ R.used x u ≤ c*M.used x t ∧
    max 1 (max x.length u) ≤ c*(max 1 (max x.length t))^d
end
end Atlas500.GroupC
