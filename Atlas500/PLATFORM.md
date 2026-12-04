# Reusing Prove2Me statements and proofs

## Trace reconstruction · TCS-6623

**The accepted superpolynomial sample lower bound gives a negative answer to the TCS500 question.** The card asks whether, for every fixed deletion probability, polynomially many independent, complete traces suffice to recover every input word with success at least two thirds. The accepted theorem gives superpolynomial sample complexity at each fixed deletion probability strictly between zero and one, even for randomized estimators. [Benchmark card](https://vaclavrozhon.github.io/atlas/index.html#TCS-6623) · [Platform theorem](https://prove2.me/theorems/e69b1b6e-abd1-4d44-9de0-463a4c9d5012) · [Accepted proof by dbenbenn](https://prove2.me/submissions/20c74fa1-c106-4825-8c29-c4c4692dab38)

The local theorem `TCS500.Full.D.traceNoOfSuperpolynomial` takes the published theorem's type as a hypothesis and proves the negation of our card. It sets deletion probability to one half and success to two thirds. A claimed polynomial budget would then bound the normalized sample complexity by its leading constant, contradicting divergence. The endpoint proof and its quantitative lower-bound dependency were checked externally. Locally, Lean checked the transfer using the upstream definitions of trace, estimator, success and sample complexity. [Checked transfer](GroupD/TraceBridge.lean) · [Original definitions](https://github.com/openai/math/blob/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/ComparatorChallenges/TraceReconstruction.lean) · [Frozen accepted proof](https://github.com/prove2me/formalpedia/blob/d0e720b4634815fa183de15c18b9c9e6a5849849/envs/0df444a/Solutions/hex_e6/hex_9b/Sol_OAI_TraceReconstruction_superpolynomial_sample_complexity.lean)

Once the reviewed atlas modules are available in the platform environment, the hosted theorem supplies the hypothesis directly. We checked this application locally using the original declaration type and the original names for its definitions.

```lean
import GroupD.TraceBridge
import Theorems.hex_e6.hex_9b.Thm_OAI_TraceReconstruction_superpolynomial_sample_complexity

example : ¬ TCS500.Full.D.traceSamples :=
  TCS500.Full.D.traceNoOfSuperpolynomial
    OAI.TraceReconstruction.superpolynomial_sample_complexity
```

## Other comparisons

| Card | Comparison |
|---|---|
| TCS-7517 · Lonely runner | The positive-integer formulation agrees on the speed domain and threshold. The snapshot lists that entry as open. A different entry allows a runner of speed zero, which violates its conclusion at every time. Its disproof does not transfer. [Positive speeds](https://prove2.me/theorems/27e04238-c7d0-4736-9c4b-df5c3b1bf0e6) · [Entry allowing zero](https://prove2.me/theorems/2bac4b37-9ae4-46c0-a030-4f1d7e45b12b) |
| TCS-7520 · Rota's basis conjecture | The benchmark asks for simultaneous rearrangements of all rows into matroid bases in every column. A similarly titled platform entry asks for a single transversal in a real vector space. Its displayed disproof does not settle the benchmark. [Platform statement](https://prove2.me/theorems/12fe52f7-88a6-4276-b888-1ad4e56638a7) |
| TCS-6615 · Group isomorphism | The platform statement takes two valid Cayley tables of the same order as a promise. The benchmark also specifies input validation and different orders. [Promised-input formulation](https://prove2.me/theorems/c438c837-a23e-4147-8879-bc8c8d96867a) |
| TCS-0007 · Matrix multiplication | The platform entry targets an exponent at most 2.25. The benchmark asks about exponent two. [Exponent-2.25 target](https://prove2.me/theorems/f2b5622a-3bca-4b8f-92a1-381d10af16e3) |
| TCS-7516 · Cap sets | The platform entry concerns the exact finite-dimensional value in dimension seven. The benchmark asks for the asymptotic exponent to a numerical tolerance. [Dimension-seven target](https://prove2.me/theorems/38a78c5c-c6c7-4190-81e0-80beafecd860) |

The earlier nine cards include a charged transfer for 3SUM, two SAT transfers in a named encoding, and replayed proofs for Komlós, distinct subset sums and special cases of Frankl. Their notes identify the exact role of the external result. [Pilot results](../README.md#prior-pilot-results)

## Search scope and hosting

We screened all 60 index shards across the three Lean environments in the December 3 Formalpedia export. The first pass used theorem names, titles and card IDs to retrieve possible matches. The entries above were compared by reading their statements and hypotheses. The catalogue has no complete crosswalk to TCS500. A missing match in these notes leaves the proof status undetermined. [Frozen export, scope and licensing](https://github.com/prove2me/formalpedia/tree/d0e720b4634815fa183de15c18b9c9e6a5849849)

The new atlas is a local Lake project pinned to Lean 4.30.0. To stage a card, use the module and fully qualified declaration in its index row. For a yes/no question the two possible solutions have types `P` and `¬ P`. Numerical and classification cards instead take the submitted candidate as an argument. A platform workspace needs the shared definitions available in its selected environment before it can import the target. The pilot includes working examples of the platform's JSON submission format and imports. [Prove2Me workspace](https://github.com/prove2me/prove2me_workspace/tree/f39bc01d026fa67140dbff6732f52d84627593b5) · [EFX submission example](../EFX/problem.json) · [Černý submission example](../Cerny/Hosting/problem.json)
