import GroupA.Starling
import Ski.SmallJoin

/-! Transfer of the lower bound in *Join Bounds and the Word Problem for the
Combinator S* (Claude Opus & Fable with N. E. Davis). The original family is
defined in SKI and consists of pure S-terms. The public theorems below quantify
over the atlas's S-only terms and reduction relation. -/
namespace AtlasA.Starling.Davis

open Relation

/-- Number of occurrences of the atom S. -/
def leaves : AtlasA.Starling.Term → Nat
  | .s => 1
  | .app x y => leaves x + leaves y

private def embed : AtlasA.Starling.Term → _root_.Term
  | .s => .S
  | .app x y => .app (embed x) (embed y)

private def erase : _root_.Term → AtlasA.Starling.Term
  | .S | .K | .I => .s
  | .app x y => .app (erase x) (erase y)

private theorem embed_erase {u : _root_.Term} (h : HnfS.PureS u) :
    embed (erase u) = u := by
  induction h with
  | S => rfl
  | app _ _ ihx ihy => simp [erase, embed, ihx, ihy]

private theorem leaves_erase (u : _root_.Term) : leaves (erase u) = HeadRec.sz u := by
  induction u <;> simp [erase, leaves, HeadRec.sz, *]

private theorem size_embed (x : AtlasA.Starling.Term) : HeadRec.sz (embed x) = leaves x := by
  induction x <;> simp [embed, leaves, HeadRec.sz, *]

private theorem step_embed {x y} (h : Step x y) : WStep (embed x) (embed y) := by
  induction h with
  | contract => exact .S _ _ _
  | left _ _ ih => exact .left _ ih
  | right _ _ ih => exact .right _ ih

private theorem steps_embed {x y} (h : ReflTransGen Step x y) : WSteps (embed x) (embed y) := by
  induction h with
  | refl => exact .refl _
  | tail _ h ih => exact ih.trans (.single (step_embed h))

private theorem step_erase {u v} (h : WStep u v) (hp : HnfS.PureS u) :
    Step (erase u) (erase v) := by
  induction h with
  | S => exact .contract _ _ _
  | K => exact (HnfS.PureS.not_K hp.app_inv.1.app_inv.1).elim
  | I => exact (HnfS.PureS.not_I hp.app_inv.1).elim
  | left _ _ ih => exact .left (ih hp.app_inv.1) _
  | right _ _ ih => exact .right _ (ih hp.app_inv.2)

private theorem steps_erase {u v} (h : WSteps u v) (hp : HnfS.PureS u) :
    ReflTransGen Step (erase u) (erase v) := by
  induction h with
  | refl => exact .refl
  | step h _ ih =>
    exact (ReflTransGen.single (step_erase h hp)).trans (ih (HnfS.wstep_pure h hp).1)

open WordProblem.Family

/-- Davis's convertible pairs of size 2k+9 and 2k+10 in the atlas calculus.
They have a common forward reduct of size 6k+12. Every such reduct has at least
3k+10 leaves. -/
theorem hard_pairs (k : Nat) :
    ∃ x y : AtlasA.Starling.Term, leaves x = 2*k+9 ∧ leaves y = 2*k+10 ∧ Convertible x y ∧
      (∃ w, ReflTransGen Step x w ∧ ReflTransGen Step y w ∧ leaves w = 6*k+12) ∧
      ∀ z, ReflTransGen Step x z → ReflTransGen Step y z → 3*k+10 ≤ leaves z := by
  have ht := steps_erase (tk_join k) (pure_tk k)
  have hu := steps_erase (uk_join k) (pure_uk k)
  refine ⟨erase (tk k), erase (uk k), (leaves_erase _).trans (sz_tk k),
    (leaves_erase _).trans (sz_uk k), convertible_iff_common_reduct.mpr ⟨_, ht, hu⟩,
    ⟨_, ht, hu, (leaves_erase _).trans (sz_wk k)⟩, ?_⟩
  intro z hx hy
  have h₁ := steps_embed hx
  have h₂ := steps_embed hy
  rw [embed_erase (pure_tk k)] at h₁
  rw [embed_erase (pure_uk k)] at h₂
  simpa only [size_embed] using family_lower h₁ h₂

/-- No fixed number of extra leaves suffices to accommodate a common reduct
of every convertible pair, relative to the larger input. -/
theorem no_uniform_additive_join_bound (c : Nat) :
    ¬ ∀ x y : AtlasA.Starling.Term, Convertible x y →
        ∃ z, ReflTransGen Step x z ∧ ReflTransGen Step y z ∧
          leaves z ≤ max (leaves x) (leaves y) + c := by
  intro bound
  obtain ⟨x, y, hx, hy, conv, witness, lower⟩ := hard_pairs (c+1)
  obtain ⟨z, hz₁, hz₂, upper⟩ := bound x y conv
  have := lower z hz₁ hz₂
  rw [hx, hy] at upper
  clear witness bound conv hx hy lower hz₁ hz₂
  omega

end AtlasA.Starling.Davis
