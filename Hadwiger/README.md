# Hadwiger’s conjecture · TCS-6651

**The universal assertion has a published counterexample.** The card asks whether, for every nonempty finite simple graph and every positive integer $t$, a chromatic number of at least $t$ forces a complete minor of order $t$. OpenAI's construction gives graphs for which the largest such minor has order strictly below the chromatic number. Édouard Bonnet's Lax project supplies a Lean formalization and reports a successful kernel replay of the proof network. [TCS500 card](https://vaclavrozhon.github.io/atlas/index.html#TCS-6651) · [Counterexample manuscript](https://github.com/openai/math/blob/main/preprints/A-counterexample-to-Hadwigers-conjecture-September-23-2026/paper.pdf) · [Pinned Lax proof archive](https://github.com/EdouardBonnet/hadwiger-counterexample/tree/7681499cc08e2ba78b6470d47d2983fdf3fbaed8)

## Matching the graph definitions

[Card.lean](Card.lean) uses Mathlib's `SimpleGraph (Fin n)` and chromatic number, and directly imports the archive's `HasCliqueMinor`. A witness is a family of $t$ pairwise disjoint vertex sets. Each induces a connected graph, which in Mathlib also requires a vertex. Every two different sets have an edge joining them. They may leave vertices unused. These are the ordinary clique minors specified by TCS500. [Pinned branch-set definitions](https://github.com/EdouardBonnet/hadwiger-counterexample/blob/7681499cc08e2ba78b6470d47d2983fdf3fbaed8/concepts/Lax342547/CliqueMinor.lean)

Prove2Me already hosts the corresponding positive conjecture in its Lean 4.33.1 environment. Its formulation uses an arbitrary finite vertex type and says that the graph cannot be colored with $t-1$ colors. On the card's numbered vertex types, `threshold_iff` proves that the latter condition is exactly the numerical hypothesis. The branch-set clauses agree upon unfolding. Its public page displayed **Open** on December 3, 2026. This is the status of that platform entry; the published counterexample supplies a negative answer to the mathematical question. [Existing Prove2Me entry](https://prove2.me/theorems/8579f7a6-dc13-46f0-99e3-716e54248574)

## Checked implications and the negative answer

[Checks.lean](Checks.lean) proves the $t=1$ case for every nonempty graph. To refute the universal claim, instantiate it at a counterexample graph with $t=χ(G)$. The claimed minor would imply $χ(G)≤h(G)$, contradicting the strict gap. Lean checked this argument against the upstream definition of $h(G)$ and its proved bound on the order of any clique minor. It also checked the implication from the exact type of the archive's arbitrarily-large-counterexamples theorem to the negation of this card.

[Negative.lean](Negative.lean) applies this last implication to the named archive theorem. Our local 4.30.0 run checked the definitions and the transfer lemmas. The source repository documents replay of the graph construction and its intermediate results on Lean 4.33.0. We did not repeat that full replay or compile the final one-line application in the archive environment. The Lax concept package separately declares intermediate statements as axioms; the archive's replay and completion checks link these to their proofs. [Proof of the ordinary counterexample](https://github.com/EdouardBonnet/hadwiger-counterexample/blob/7681499cc08e2ba78b6470d47d2983fdf3fbaed8/proofs/Lax342547Proofs/Counterexample.lean) · [Archive verification status](https://github.com/EdouardBonnet/hadwiger-counterexample/blob/7681499cc08e2ba78b6470d47d2983fdf3fbaed8/README.md)

The archive’s validation job passed for the proof sources. The later submission of our pinned commit reused those validated code artifacts, and Lax registered the archive as immutable. The [upstream declaration](https://github.com/EdouardBonnet/hadwiger-counterexample/blob/7681499cc08e2ba78b6470d47d2983fdf3fbaed8/proofs/Lax342547Proofs/Counterexample.lean#L31-L39) has exactly the hypothesis used by `fromArchivedCounterexamples`, including the lower bound on graph order and the ordinary chromatic number. [Passed validation job](https://github.com/lax-archive/lax/actions/runs/38178299128/job/114585351468) · [Validated artifacts at the pinned commit](https://github.com/lax-archive/lax/issues/191#issuecomment-6116407159) · [Immutable registration](https://github.com/lax-archive/lax/issues/191#issuecomment-6116460575)

## Verify

From the pilot root, run the local check against the shared Lean 4.30.0 Mathlib environment. The two pinned, unmodified files in [Upstream](Upstream) retain their source notices and Apache 2.0 license. The local check verifies their SHA-256 hashes and runs offline after Mathlib is available. One Mathlib import changed its name between the two toolchains. The verifier substitutes its older name and compiles the upstream definitions and clique-minor lemmas with their original bodies.

```sh
cd Komlos
lake exe cache get Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected Mathlib.Data.Fintype.Card Mathlib.Data.Nat.Lattice
lake env python3 ../Hadwiger/check.py
```

To also reproduce the upstream authors' complete verification and check the final application in their own toolchain, use a clean checkout of the pinned archive and its documented Lax installation. From the pilot root, run `./Hadwiger/check-archive.sh /path/to/hadwiger-counterexample`.
