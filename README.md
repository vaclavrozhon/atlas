# TCS500 in Lean

The [statement index](Atlas500/INDEX.md) follows all 500 cards in benchmark order. Click a card title for the original question and its acceptance criterion, or the target in the next column for the corresponding Lean source. The same records, with fully qualified declaration names, are available in [review.json](Atlas500/review.json). [December 8 statement edition](https://github.com/vaclavrozhon/atlas/tree/39adfd1ddd5a5559ef08cbfb9e9a65746fa2f7ff/data) · [Local copy of the 500 statements and 33 shared definitions](cards.json)

**All 500 cards have Lean targets.** Each card has an individual comparison of its English specification with the selected Lean target. The index also identifies concrete machine models, encoding choices and earlier pilot studies. [Semantic review](Atlas500/SEMANTIC-REVIEW.md) · [Prove2Me import plan for all 500](Atlas500/Hosting/import-plan.json) The December 7 statement edition revisits all 101 earlier qualifications, including the parallel startup convention, the cost of repeated label changes and the input tapes used for integer multiplication. The December 6 selection introduced the NP certificate question for homeomorphism of compact connected 3-manifolds. The historical series retains constant-distortion Steiner point removal under its original ID and Lean declaration. [New target](Atlas500/GroupB/Homeomorphism.lean) · [Historical card TCS-6527](https://vaclavrozhon.github.io/atlas/progress.html#TCS-6527) · [Edition notes](https://github.com/vaclavrozhon/atlas/blob/38f20326aecc0fb50f59faf06b0be3d321a38a65/editorial/selection-2026-12-06.md)

The current edition contains 476 propositions and 24 answer predicates. Seven former classification and growth questions now ask for specific mathematical thresholds. The selection also replaces TCS-6359 with one-dimensional piecewise-affine reachability. [Reachability statement](Atlas500/GroupA/AffineReachability.lean) · [Earlier concurrent Kleene algebra question](https://vaclavrozhon.github.io/atlas/progress.html#TCS-6359)

Clone this branch to work on the statements or adapt them for Prove2Me.

```sh
git clone --depth 1 --single-branch --branch codex/tcs500-lean https://github.com/vaclavrozhon/atlas.git tcs500-lean
cd tcs500-lean
```

## Reading and checking a target

An *original target* records our translation of the benchmark question. A *model or encoding variant* records a concrete choice such as a machine instruction set, input encoding or formal presentation of provability. Read its review note before using a positive or negative result for the benchmark. A *partial target* retains a substantive restriction, such as limiting the input space or weakening the resource model. A *deferred* entry describes what remains to be specified. The earlier *pilot* entries link to their own source, comparison and proof audits. These labels record the authors' assessment of the translation. Lean checks the declarations and any supplied proofs. Mathematical review is still needed to establish that the English and Lean agree.

To inspect a single card from this directory, run `python3 Atlas500/index.py --card TCS-6623`. It prints the benchmark question, the review note and the Lean import or pilot path. The index identifies the selected target where a module also contains preliminary variants.

With elan, Git and Python 3 on the command path, run the checks from this directory.

```sh
./check-atlas.sh
./check-local.sh
./Starling/check-davis.sh
```

The first command checks the 500-card index, compiles the new targets, verifies their types and axiom dependencies, and replays the declarations in all new modules through the Lean kernel using `leanchecker`. The second checks the nine earlier pilot projects and their proof transfers. The third rebuilds the published S-combinator lower bound and its transfer to the card. All three commands accept a shared Mathlib cache through the environment variable `TCS500_PACKAGES`, set to an absolute `.lake/packages` directory. [Verification record](CHECKS.txt)

For interactive work, open `Atlas500` as a Lean project and run `lake build`. For example, the following file shows the question a solver would receive and the type of the trace-reconstruction transfer.

```lean
import GroupD.Extremal
import GroupD.TraceBridge

#print TCS500.Full.D.lonelyRunner
#check TCS500.Full.D.traceNoOfSuperpolynomial
```

For a yes/no card, prove the named proposition or its negation. For a numerical card, specify a value or function and apply the named predicate to it. Where the card requires an independently specified answer, the reviewer must check that requirement as well. For example, for [depolarizing-channel capacity](https://vaclavrozhon.github.io/atlas/index.html#TCS-6519), supplying the defining capacity optimization itself would make the numerical error zero and still leave the requested approximation unanswered. The new collection is prepared for local use and mathematical review. [Prove2Me matches and hosting workflow](Atlas500/PLATFORM.md)

## TCS-0913 · Word problem for the S-combinator

The [Lean statement](Atlas500/GroupA/Starling.lean) asks for a deterministic algorithm deciding convertibility for every pair of closed S-terms. Lean also verifies that convertibility is equivalent to the existence of a common forward reduct. A [checked transfer of a November 2026 result](Starling/README.md) gives convertible inputs with `2k + 9` and `2k + 10` leaves for which every common reduct has at least `3k + 10` leaves. A search bounded by the larger input size plus a fixed constant therefore misses some convertible pairs. General decidability remains open. [Benchmark card](https://vaclavrozhon.github.io/atlas/index.html#TCS-0913)

## Prior pilot results

### Second batch

| TCS500 card | What has been proved | What Lean checked here |
|---|---|---|
| [TCS-7519 · Erdős, distinct subset sums](DistinctSubsetSums/README.md) | **No, for the original statement.** For every positive real $c$, a strictly increasing sequence of $n$ positive integers has distinct subset sums and largest entry below $c2^n$. | The entire published construction, the passage from sets to sequences, and the final theorem were replayed locally. [Staged target with checked proof](DistinctSubsetSums/problem.json) |
| [TCS-6651 · Hadwiger](Hadwiger/README.md) | **No, for the original statement.** The archived counterexample has clique-minor number strictly below its chromatic number. | Lean checked the branch-set definition and that the precise archived theorem implies the negation of our card. Lax records verification of the full construction. [Lax verification](https://github.com/lax-archive/lax/actions/runs/38178299128/job/114585351468) |
| [TCS-0011 · Complete EFX allocations](EFX/README.md) | **Open.** The exact condition holds whenever the number of goods is at most the number of agents. | The proof reuses Prove2Me’s allocation and utility definitions. A four-agent example distinguishes removing a positively valued good from removing any good. [Staged target](EFX/problem.json) |
| [TCS-7514 · Frankl, union-closed families](FranklUnionClosed/README.md) | **Open.** If any member has size one or two, an element lies in at least half the family. The remaining families may contain the empty set. | Replayed the reference proofs. Lean also proves that the TCS500 card and Prove2Me’s rational-density formulation are equivalent. [Existing Prove2Me target](https://prove2.me/theorems/c1306db3-e77b-47c6-93ec-11045fa87a5d) |
| [TCS-6593 · ETH](SAT/README.md) | **No, in the adopted deterministic model.** The optimal exponential rate at clause width three is zero. | Checked the original multitape statement, the adopted rate statement and the implication from the published all-zero theorem. [Proved on Prove2Me](https://prove2.me/theorems/0ad3acfb-83ca-4629-8868-c1f3b253ddb8) |
| [TCS-6595 · SETH](SAT/README.md) | **No, in the same model.** Every fixed clause width at least three has rate zero, hence so does their supremum. | Checked the separate SETH conclusion. The upstream algorithm was checked by its authors’ CI and the all-zero theorem has an accepted Prove2Me proof. [Proof verification](https://github.com/anthropics/formal-math/actions/runs/40442388505/job/121985557508) |

Both SAT versions retain the deterministic quantifiers over machines, rates and formula widths. The adopted code counts declared variables, including unused ones, and allows each clause list at most once. The original code allows repeated clauses, requires all variables to occur and specifies polynomial-time rejection of malformed strings. Deduplicating clauses provably preserves satisfiability. A costed parser and machine simulation would be needed to transfer the published proof to that original input model. [Side-by-side comparison](SAT/README.md) · [Original Lean statements](SAT/BenchmarkSAT.lean)

### First batch

| TCS500 card | Statement and evidence |
|---|---|
| [TCS-0557 · Three-list integer 3SUM](ThreeSum/README.md) | **Yes, in the adopted model.** Keep three ordinary integer lists and decide whether $a+b=c$. Lean checks that a linear-time encoder reads those lists and constructs the input for the published deterministic solver. With a fixed multiple of the benchmark word width, the total is $O(n^{1.9992})$, including preprocessing. A proof for a single program on the original RAM is still outstanding. [Charged three-list theorem](ThreeSum/ChargedStream.lean) · [Accepted solver](https://prove2.me/submissions/25f6d0e8-f754-4566-953f-4f42d2881dc9) |
| [TCS-6558 · Černý](Cerny/README.md) | **Open.** The exact target reuses Prove2Me’s synchronizing-word definitions. Checked the one-state case and a three-state automaton for which the shortest reset word has length four. [Staged target](Cerny/Hosting/problem.json) |
| [TCS-7314 · Komlós](Komlos/REVIEW.md) | **Yes, for the original statement.** Locally replayed Gabriel Dahia’s formalization of the Karingula–Lovett bound and the TCS500 conclusion with $C=36$. [Existing theorem](https://prove2.me/theorems/22be6be2-94e7-47b4-86c2-d6c868541e6c) |

### Reproducing individual pilot results

For hosting, Kunal’s public Prove2Me workspace describes how to bring in a definition by its published module name. The existing 3SUM, ETH/SETH, Frankl, Komlós and Hadwiger platform entries are linked from their card notes. For the two SAT cards, the [platform proof file](SAT/PlatformAnswers.lean) imports Kunal’s verified theorem directly. [Prove2Me workspace](https://github.com/prove2me/prove2me_workspace/tree/f39bc01d026fa67140dbff6732f52d84627593b5) · [Formalpedia exports](https://github.com/prove2me/formalpedia)

Run `./check-local.sh` from this directory with elan, Git and Python 3. It uses one pinned Mathlib checkout for all the Lean 4.30.0 checks and writes each project’s build into a temporary directory. To reuse an existing cache, set `TCS500_PACKAGES` to the absolute path of its `.lake/packages` directory.

`./check-core.sh` runs just the dependency-free Černý and 3SUM checks. Each card’s notes include its individual reproduction commands. SAT, 3SUM and Hadwiger also provide commands for checking the complete external proofs at their original revisions. [Recorded runs](CHECKS.txt)

[Third-party sources and licenses](THIRD_PARTY.md)
