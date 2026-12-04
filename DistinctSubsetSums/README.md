# TCS-7519 · Erdős’s distinct subset sums conjecture

**The answer is no.** For every positive real number $c$, there is a strictly increasing sequence of positive integers with distinct subset sums whose largest entry is strictly smaller than $c\,2^n$. Here $n$ is the length of that sequence. This package checks the full counterexample theorem against the sequence used by TCS500. [Benchmark card](https://vaclavrozhon.github.io/atlas/index.html#TCS-7519) · [Pinned benchmark data](https://github.com/vaclavrozhon/atlas/blob/8e150bfe9627a1ecbc85ea437ff92637881c4360/selected-green.json)

## What Lean checks

[SubsetSumCard.lean](SubsetSumCard.lean) defines the benchmark question as `TCS500.DistinctSubsetSums.P`. A length of `k + 1` covers every positive length. The entry at `Fin.last k` is the maximum by strict monotonicity. Injectivity of the sum on finite subsets of the index set includes the empty sum and compares every pair of subsets.

Epoch AI’s published Lean theorem uses a finite set $A\subseteq\{1,\ldots,N\}$ and asks whether some positive $C$ forces $C2^{|A|}<N$. The bridge `epochBound_of_card` derives that claim from a hypothetical positive answer to TCS500. It sorts a nonempty set into increasing order, identifies each index subset with its image in $A$, and uses the fact that the last entry is at most $N$. Replacing $c$ by $\min(c/2,1/2)$ makes the inequality strict and covers $A=\varnothing$ even when $N=1$. This proves the implication in exactly the direction needed to reuse the disproof. [Original benchmark submission](https://github.com/epoch-research/LeanOpenProblems-results/blob/f02efd9a8c5fc6a735d2a90c33e24f7278ce0ffc/runs/bloom68-ultima-e1dhs43ykrmakree/Erdos1.erdos_1/Submission/Spec.lean)

[EpochDisproof.lean](EpochDisproof.lean) contains the primary proof from Tom Adamczewski’s maintained release. It constructs sum-distinct sets by successive lattice constructions. [Disproof.lean](Disproof.lean) applies this result to the bridge and derives both the negation of `P` and the explicit `counterexamples` theorem, preserving the positive length, strict ordering, positivity and injectivity requirements. Its axiom check rejects any dependency outside `propext`, `Classical.choice` and `Quot.sound`. [Pinned upstream proof](https://github.com/tadamcz/erdos1/blob/4b1b079aca49e7fea8ff47cc5a4e95af8285b168/Erdos1/Resolutions/Erdos1_219usd_38h.lean) · [Upstream Comparator run](https://github.com/tadamcz/erdos1/actions/runs/35670030504/job/106564214847)

## Reproduction

On December 3, 2026, the local build, the transitive axiom tests, and the kernel replay of all three modules succeeded. Both endpoint theorems depended only on the three standard axioms.

The package pins Lean 4.30.0 and Mathlib commit `c5ea00351c28e24afc9f0f84379aa41082b1188f`. From this directory, fetch the Mathlib cache for the named imports, compile, and replay all three modules in the Lean kernel.

```sh
awk '/^import Mathlib[.]/ {print $2}' SubsetSumCard.lean EpochDisproof.lean | sort -u | xargs lake exe cache get
lake build
lake env leanchecker -v SubsetSumCard EpochDisproof Disproof
lake env python3 check-hosting.py
```

## Prove2Me target

The [local submission payload](problem.json) asks for explicit counterexamples at every positive scale. Its preamble imports only Mathlib. The public Formalpedia searches for the Erdős conjecture and the published disproof did not turn up a matching entry on December 3, 2026. The payload targets Prove2Me's supported Lean 4.30.0 environment, which uses the same Mathlib revision as this package. [Platform environment manifest](https://github.com/prove2me/formalpedia/blob/d0e720b4634815fa183de15c18b9c9e6a5849849/MANIFEST.json)

The [payload check](check-hosting.py) elaborates the exact platform template, then fills its proof with the bundled theorem `TCS500.DistinctSubsetSums.counterexamples`. Both checks passed locally on that pin. Only the unfilled platform template emits a placeholder warning. The completed declaration reports the three standard axioms. The JSON is ready for review and has not been submitted to Prove2Me.

The original Epoch submission leaves a placeholder for the positive conjecture and proves its negation. The maintained release removes that placeholder and gives the negation a standalone type. This package uses the maintained proof at commit `4b1b079aca49e7fea8ff47cc5a4e95af8285b168`. The local port narrows the imports, updates the spelling of a limit lemma, and makes two determinant equalities explicit in the induction for `CubeGadget.iterate_det`. The proof was produced by a prerelease GPT-6 Astra in the FrontierMath Erdős project. [Provenance and upstream changes](https://github.com/tadamcz/erdos1/blob/4b1b079aca49e7fea8ff47cc5a4e95af8285b168/provenance/Erdos1_219usd_38h.diff) · [Credits](NOTICE) · [License](LICENSE)
