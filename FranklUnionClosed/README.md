# TCS-7514 · Frankl's union-closed sets conjecture

**Status.** The unrestricted TCS500 question is open. Lean checks the exact half-frequency conclusion whenever the family contains a set of size one or two. It also checks that the remaining case is equivalent to the full conjecture. [TCS500 card](https://vaclavrozhon.github.io/atlas/index.html#TCS-7514) · [Pinned benchmark text](https://github.com/vaclavrozhon/atlas/blob/8e150bfe9627a1ecbc85ea437ff92637881c4360/selected-green.json)

## What Lean checks

`TCS500.Frankl.P` states that for every finite ground set `U` and every finite family `F` of subsets of `U`, if `F` is closed under pairwise union and has a nonempty member, then some `x ∈ U` belongs to at least half the members of `F`. The cardinality inequality `F.card ≤ 2 * (F.filter (fun A => x ∈ A)).card` covers odd family sizes exactly. Members of `F` are distinct sets, and `F` may contain the empty set. [Card and proofs](FranklCard.lean)

| Checked theorem in `TCS500.Frankl` | Meaning |
| --- | --- |
| `card_iff_reference` | The card is equivalent to Samuel Schlesinger's formulation, which uses the union of the family as its ground set. Any witness in that union belongs to the card's `U`. Conversely one can instantiate the card with the union itself. |
| `of_small_member` | An arbitrary union-closed family containing a singleton or a two-element set has a witness. There is no bound on the sizes of its other sets, the family size, or the ground set. |
| `card_iff_large_members` | To prove the full conjecture it suffices to handle families whose nonempty members all have size at least three. The empty set is still allowed. |
| `card_iff_hosted` | At every type universe, the card is equivalent to the signature of `TenChallenges.challenge_09` on Prove2Me. The proof uses the published definitions of occurrences, rational density, nondegeneracy, and union closure. |

For a singleton `{a}`, adjoining `a` sends distinct members missing `a` to distinct members containing it. For a pair `{a,b}`, taking the union with the pair sends members missing both elements injectively into the members containing both. Counting the appearances of `a` and `b` together then gives at least `|F|` appearances, so one of them reaches half. [Reference Lean proofs](https://github.com/samuelschlesinger/open-conjecture-formalizations/blob/e280a898a462a73f740b6bf0b70050c944bc7ca1/combinatorics/frankl/Frankl/Basic.lean)

## Existing Prove2Me target

The full conjecture already appears as `TenChallenges.challenge_09`, marked **Open** on December 3, 2026, in Lean 4.33.1. It excludes the two families `∅` and `{∅}`, which is equivalent to requiring a nonempty member. Its witness may range over the whole ambient type. A witness of positive density must occur in the family, so it lies in the card's finite ground set. The denominator of the rational density is `max 1 F.card`, equal to `F.card` for every family under consideration. Thus its density bound of one half gives exactly the card's integer inequality. [Existing theorem](https://prove2.me/theorems/c1306db3-e77b-47c6-93ec-11045fa87a5d) · [Pinned definitions](https://github.com/prove2me/formalpedia/blob/d0e720b4634815fa183de15c18b9c9e6a5849849/envs/0df444a/Definitions/hex_dd/hex_7d/Def_TenChallenges_UnionClosed.lean)

## Source and reproduction

Samuel Schlesinger's MIT-licensed definitions and proofs come from revision `e280a898a462a73f740b6bf0b70050c944bc7ca1`. `Frankl/Defs.lean` is byte-identical to that revision. The sole edit in `Frankl/Basic.lean` removes an unused `import Mathlib.Tactic`. The Lake manifest pins mathlib to `c5ea00351c28e24afc9f0f84379aa41082b1188f` for Lean 4.30.0. [Upstream project](https://github.com/samuelschlesinger/open-conjecture-formalizations/tree/e280a898a462a73f740b6bf0b70050c944bc7ca1/combinatorics/frankl) · [License](LICENSE)

[HostedFrankl.lean](HostedFrankl.lean) imports the exported definitions by @utkuokur. The source files `Frankl/HostedDefinitions.lean` and `HostedStatement.lean.txt` are byte-identical to Formalpedia revision `d0e720b4634815fa183de15c18b9c9e6a5849849`. The [signature check](check-hosting.py) validates their hashes and uses Lean to check that the equivalence endpoint has the published binders and conclusion, using an explicit name for the universe parameter. The open platform theorem is never used as an assumption of the equivalence. [Pinned platform theorem](https://github.com/prove2me/formalpedia/blob/d0e720b4634815fa183de15c18b9c9e6a5849849/envs/0df444a/Theorems/hex_c1/hex_30/Thm_TenChallenges_challenge_09.lean) · [Formalpedia license](Frankl/HOSTED-LICENSE)

From this directory with `elan` installed, run

```sh
lake exe cache get Mathlib.Data.Finset.Card Mathlib.Data.Finset.Union Mathlib.Algebra.Order.Field.Rat Mathlib.Tactic.NormNum
lake build
lake env leanchecker -v Frankl.Defs Frankl.Basic Frankl.HostedDefinitions FranklCard HostedFrankl
lake env python3 check-hosting.py
```

On December 3, 2026 the Lean 4.30.0 build and kernel replay passed for all five modules. The signature check passed against the Lean 4.33.1 platform export. The build checks the transitive axiom dependencies of the four card theorems and reports `propext`, `Classical.choice`, and `Quot.sound` for each. An unexpected axiom, including `sorryAx`, fails the build.
