# TCS-0913 · How large must a common reduct be?

Barendregt asked in 1975 whether an algorithm can decide convertibility of two closed S-terms. The atlas proves that two terms are convertible exactly when they have a common forward reduct. One possible decision strategy would search for such a reduct up to a computable bound on its size. This supplement rules out bounds of the form `max(input sizes) + c` for every fixed `c`. The general decision problem remains open. [Barendregt’s problem in the RTA list](https://www.cs.tau.ac.il/~nachum/rtaloop/problems/97.html) · [Atlas definition and confluence theorem](../Atlas500/GroupA/Starling.lean)

## The checked family

Size counts occurrences of S. For every natural number `k`, there are convertible terms with `2k + 9` and `2k + 10` leaves such that **every common forward reduct has at least `3k + 10` leaves**. Choosing `k = c + 1` gives a counterexample to the proposed additive bound. The preprint also exhibits a common reduct of size `6k + 12` and conjectures that this size is optimal for the family. [Preprint by Claude Opus & Fable with N. E. Davis](https://github.com/sigilante/paper-combinators/blob/2eb8594878887dd0cbbfdbb3f61ad45b0c4520f9/s4-word-problem/main.pdf)

The upstream proof uses SKI terms and proves its two inputs contain only S. The local bridge maps their forward reductions into the atlas, using preservation of purity to exclude K and I contractions at every step. Conversely, each atlas reduction embeds into SKI and preserves leaf count, so the upstream lower bound applies to every possible atlas join. The resulting theorems are `AtlasA.Starling.Davis.hard_pairs` and `AtlasA.Starling.Davis.no_uniform_additive_join_bound`. [Bridge](Davis.lean) · [Upstream family and proof](https://github.com/sigilante/lean-ski/blob/18018627681269b1a4f021bf6d39b64c403f98b2/Ski/SmallJoin.lean#L466-L610)

The upstream conditional theorem `WordProblem.smallJoin_decides` proves correctness of a Boolean procedure given a function bounding join size. Supplying a computable such function would give a decision procedure. The local bridge transfers the unconditional family and lower bound. [Conditional theorem and its hypothesis](https://github.com/sigilante/lean-ski/blob/18018627681269b1a4f021bf6d39b64c403f98b2/Ski/SmallJoin.lean#L219-L232)

## Replay

Run the check from `research/tcs500-lean`.

```sh
./Starling/check-davis.sh
```

The script uses the atlas’s Lean 4.30.0 and mathlib lockfile. It fetches release `v1.10.0` of `sigilante/lean-ski` by commit `18018627681269b1a4f021bf6d39b64c403f98b2`, extracts the unchanged source and its MIT license into a temporary directory, and compiles the 16 upstream modules imported by the bridge. The release itself specifies Lean 4.31.0. [Upstream release](https://github.com/sigilante/lean-ski/tree/18018627681269b1a4f021bf6d39b64c403f98b2) · [License](https://github.com/sigilante/lean-ski/blob/18018627681269b1a4f021bf6d39b64c403f98b2/LICENSE)

For an offline replay, set `TCS500_DAVIS_REPO` to a local Git checkout containing the pinned commit and `TCS500_PACKAGES` to the atlas’s prepared `.lake/packages` directory. The script reads the pinned Git objects even if the checkout has local modifications. It audits the imported and transferred theorems using `collectAxioms` and replays the compiled SKI, atlas, and bridge modules with `leanchecker`. The five audited theorems use only `propext` and `Quot.sound`. [Axiom audit](Audit.lean) · [Replay script](check-davis.sh)
