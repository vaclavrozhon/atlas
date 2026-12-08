import GroupB.ExtendedInteractive

namespace Atlas500.B.Extended
noncomputable section
open Classical

/-- A common deterministic transition table for all policies in a given layer model. -/
abbrev DeterministicDynamics {H : ℕ} (s : Layers H) :=
  (j : Fin H) → Fin (s j.castSucc) → Bool → Fin (s j.succ)

/-- State-action pairs reached at one stage by running each listed policy from
the fixed start under the same deterministic transition table. -/
def spannedPairs {H : ℕ} {s : Layers H} (policies : Finset (PolicyF s))
    (start : Fin (s 0)) (dynamics : DeterministicDynamics s) (stage : Fin (H+1)) :
    Finset (Fin (s stage) × Bool) :=
  Finset.univ.filter fun pair =>
    ∃ policy ∈ policies, ∃ path : Path s, path 0 = start ∧
      (∀ j : Fin H, path j.succ =
        dynamics j (path j.castSucc) (policy j.castSucc (path j.castSucc))) ∧
      (path stage, policy stage (path stage)) = pair

/-- Spanning capacity maximizes the number of such pairs over one common
deterministic environment and one stage. Training itself permits stochastic MDPs. -/
def policySpanningCapacity {H : ℕ} {s : Layers H} (policies : Finset (PolicyF s))
    (start : Fin (s 0)) : ℕ :=
  Finset.univ.sup fun dynamics : DeterministicDynamics s =>
    Finset.univ.sup fun stage : Fin (H+1) =>
      (spannedPairs policies start dynamics stage).card

/-- TCS-7447. Is a polynomial in the horizon, spanning capacity and logarithm
of the number of policies always enough for proper agnostic online learning
with additive error 1/100 and success probability at least 2/3? -/
def tcs7447PolynomialEpisodes : Prop :=
  ∃ coefficient exponent : ℕ, 0 < coefficient ∧
    ∀ (H : ℕ) (s : Layers H) (policies : Finset (PolicyF s)) (start : Fin (s 0)),
      (∀ i, 0 < s i) → policies.Nonempty →
      ∃ episodes : ℕ,
        episodes ≤ coefficient *
          ((H+1) + policySpanningCapacity policies start + policies.card.log2 + 1)^exponent ∧
        learnsInEpisodes policies start (1/100) episodes

end
end Atlas500.B.Extended
