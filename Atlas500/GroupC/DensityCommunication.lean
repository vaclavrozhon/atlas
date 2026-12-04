import GroupB.Query
import GroupC.Communication

namespace Atlas500.GroupC.DensityCommunication
open AtlasA Atlas500.B
noncomputable section
open Classical

abbrev Wires {w : Nat} (s : Finset (Fin w)) := s → Bool
def restrictTo {w} (s : Finset (Fin w)) (v : Atlas500.B.Cube w) : Wires s := fun i => v i.1
def jointStep {w} {s : Finset (Fin w)} (A : Channel (Wires s) (Wires s))
    (B : Channel (Wires sᶜ) (Wires sᶜ)) (ρ : QM (Atlas500.B.Cube w)) : QM (Atlas500.B.Cube w) :=
  fun i j => ∑ u, ∑ v, ρ u v *
    A (restrictTo s u,restrictTo s i) (restrictTo s v,restrictTo s j) *
    B (restrictTo sᶜ u,restrictTo sᶜ i) (restrictTo sᶜ v,restrictTo sᶜ j)

def bobReads {w} (s : Finset (Fin w)) (E : QM (Wires sᶜ)) (ρ : QM (Atlas500.B.Cube w)) : ℝ :=
  (∑ i, ∑ j, if restrictTo s i = restrictTo s j
    then ρ i j * E (restrictTo sᶜ j) (restrictTo sᶜ i) else 0).re

inductive Rounds {p r w : Nat} : Nat → Finset (Fin w) →
    (Fin p → Fin r → QM (Atlas500.B.Cube w)) → (Fin p → Fin r → ℝ) → Prop
 | done {s ρ} (E : Fin r → QM (Wires sᶜ)) (he : ∀ y, effect (E y)) :
    Rounds 0 s ρ (fun x y => bobReads s (E y) (ρ x y))
 | send {t s ρ acc} (wire : Fin w) (A : Fin p → Channel (Wires s) (Wires s))
    (B : Fin r → Channel (Wires sᶜ) (Wires sᶜ)) (ha : ∀ x, cptp (A x)) (hb : ∀ y, cptp (B y)) :
    Rounds t (if wire∈s then s.erase wire else insert wire s)
      (fun x y => jointStep (A x) (B y) (ρ x y)) acc → Rounds (t+1) s ρ acc

def quantumCost {p r} (f : Fin p → Fin r → Bool) := sInf {t : Nat |
  ∃ (w : Nat) (s : Finset (Fin w)) (ρ : QM (Atlas500.B.Cube w)) (acc : Fin p → Fin r → ℝ), state ρ ∧
    Rounds t s (fun _ _ => ρ) acc ∧ ∀ x y, (if f x y then acc x y else 1-acc x y)≥2/3}

/-- With finite input spaces and bounded communication, fixing all private and public
coins gives one of finitely many deterministic input/output behaviours. Any probability law
on such trees can be sampled from shared fair bits with unrestricted local computation. -/
def classicalCost {p r} (f : Fin p → Fin r → Bool) := sInf {t : Nat |
  ∃ (m : Nat) (prob : Fin m → ℝ) (trees : Fin m → Protocol (Fin p) (Fin r) (Fin r → Bool)),
    (∀ j, 0≤prob j) ∧ ∑ j, prob j=1 ∧
    (∀ j x y, ((trees j).run x y).1≤t) ∧ ∀ x y,
    2/3 ≤ ∑ j, if ((trees j).run x y).2 y=f x y then prob j else 0}

def polynomialRelation : Prop := ∃ C k : Nat, 1≤C ∧ 1≤k ∧
  ∀ p r : Nat, 1≤p → 1≤r → ∀ f : Fin p → Fin r → Bool,
    classicalCost f ≤ C * (quantumCost f + 1)^k
end
end Atlas500.GroupC.DensityCommunication
