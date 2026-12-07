# ETH and SETH

The original TCS500 questions both specify deterministic multitape machines. The closest published Lean proof is already deterministic. The primary index entries are the original multitape propositions `RawETH` and `RawSETH`. The separate proof-compatible versions use the published bit encoding and its convention on valid formulas. [TCS-6593 (ETH)](https://vaclavrozhon.github.io/atlas/index.html#TCS-6593) · [TCS-6595 (SETH)](https://vaclavrozhon.github.io/atlas/index.html#TCS-6595)

## Cards for review

| Card | Original TCS500 question | Adopted Lean target and answer |
|---|---|---|
| ETH | Does one positive exponent rule out every deterministic 3-SAT decider under the specified time bound? | Is the optimal exponential rate for 3-SAT positive? **No.** The published theorem gives rate zero at width three. |
| SETH | For each positive saving below one, is there a fixed width at which every deterministic decider fails to achieve it? | Is the supremum of the fixed-width SAT rates (widths at least three) equal to one? **No.** Every fixed-width rate is zero, so their supremum is zero. |

The width is fixed before the formula. Rate zero permits a machine to depend on the desired positive exponent. There is no uniform algorithm generator in either question. The upstream library also proves rate zero for randomized deciders, including error at most one third. The two adopted cards retain determinism. [Original propositions](BenchmarkSAT.lean) · [Adopted propositions](AlignedSAT.lean) · [Published theorem applications](PublishedAnswers.lean)

## What changes

| Convention | Original TCS500 | Adopted upstream convention |
|---|---|---|
| Encoding | Self-delimiting codes for the variable count, clause count, lengths and one-based literal indices | Unary declared variable count, clause and literal markers, fixed-width literal indices; one encoding for every clause width |
| Formulas | Every declared variable occurs. Repeated clauses are allowed. | Declared variables may be unused. Identical clause lists occur at most once. Empty clauses, repeated literals and both signs of a variable are allowed. |
| Machine and time | Deterministic multitape bit machine. Time is bounded by a constant times the exponential term times a polynomial in the entire bit length. It must also reject malformed strings in polynomial time. | Deterministic Mathlib finite-stack machine with finite alphabets. The decision bound on valid codes is a constant times the exponential in the declared count. Behavior on malformed inputs is unspecified. |

[Original encoding and machine](BenchmarkSAT.lean) · [Upstream encoding and rate definitions](Upstream/KSatFreeCodeStatement.lean)

Lean checks that removing repeated clauses preserves satisfiability, the width bound and the occurrence of every variable. An empty CNF and a CNF containing one empty clause have different encodings and opposite answers. A full proof for the original byte-level targets would also have to construct and time the parser, reject malformed words, and simulate the stack machine on the benchmark tapes. The proof-compatible versions use the published model directly. [Normalization and checks](AlignedSAT.lean)

## Prove2Me reuse

Kunal (@marwahaha) already submitted the proof of `SatFree.allZero : SatFree.AllZero`, and Prove2Me accepted it on Lean 4.33.1. [PlatformAnswers.lean](PlatformAnswers.lean) imports `Theorems.Thm_SatFree_allZero`. Specializing the first conjunct to width three gives `s 3 = 0`; the last conjunct gives `¬ SatFree.SETH` directly. We compared the full declaration bodies in the exported `Sat3`, `SatK` and `SatFree` namespaces to the pinned source after removing comments and normalizing whitespace. They match. The local check treats exactly the accepted theorem type as a hypothesis and verifies that both conclusions match the adopted cards. [Accepted submission](https://prove2.me/submissions/e8bef8c8-9b3e-4101-8133-cf3f9f331d78) · [Published definitions](https://prove2.me/theorems/b4454b6d-1867-466d-86ce-8cf6cf15d845) · [Pinned solution source](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Solutions/hex_0a/hex_d3/Sol_SatFree_allZero.lean)

For platform submission, state each negative answer as its own goal, call its proof `solution`, and use the normal proving workflow. That route accepts imports of proved platform theorems. The separate `disprove` workflow currently accepts definition and Mathlib imports only. [Prove2Me submission guide](https://github.com/prove2me/prove2me_workspace/blob/f39bc01d026fa67140dbff6732f52d84627593b5/references/prove.md)

## Evidence and reproduction

The release by OpenAI is the solution credited in the benchmark. These adapters use the independent Anthropic formalization because it has named Lean theorems for both fixed-width rates. All three vendored statement files are byte-for-byte copies from Anthropic's release. Its CI built the concrete proof module `FromPrinted.FreeCode` and the paper index at the pinned commit. The Comparator check in that CI applies to the two headline challenges. [Upstream deterministic and randomized proofs](https://github.com/anthropics/formal-math/blob/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/eth/proof/consequences/FromPrinted/FreeCode.lean) · [CI run](https://github.com/anthropics/formal-math/actions/runs/40442388505/job/121985557508) · [Source hashes and log excerpt](upstream-check.json) · [Original OpenAI release](https://github.com/openai/math/tree/7ef5c0cc5ca4b0e072b7a050fca09ab24bc6fa3a/preprints/The-Exponential-Time-Hypothesis-is-False-October-25-2026)

Locally, Lean 4.30.0 compiled the three unchanged statement modules, the original bit-model targets, and the proofs that the published all-zero conclusion refutes the two adopted hypotheses. The standalone checker replayed those modules. The complete upstream SAT algorithm and the final import of its proofs were not rebuilt locally. To repeat the local checks, run the following in this directory.

```sh
lake exe cache get
lake build
lake env python3 check-platform.py
lake env leanchecker -v ThreeSatStatement KSatStatement KSatFreeCodeStatement BenchmarkSAT AlignedSAT SATAudit
```

For a full replay at the upstream Lean 4.33.1 pin, run `./check-published.sh`. With an existing checkout, pass its repository root as the first argument. This builds the actual upstream proof dependencies, applies the three final theorem declarations, and checks their transitive axioms. It can require substantially more space than the local statement check.
