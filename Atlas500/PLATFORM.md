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

We screened all 60 index shards across the three Lean environments in the December 3 Formalpedia export. The first pass used theorem names, titles and card IDs to retrieve possible matches. The entries above were compared by reading their statements and hypotheses. The December 3 export did not include a complete crosswalk to TCS500. A missing match in these notes leaves the proof status undetermined. [Frozen export, scope and licensing](https://github.com/prove2me/formalpedia/tree/d0e720b4634815fa183de15c18b9c9e6a5849849)

## Handoff for all 500 cards

The import plan contains one entry per card, with its local import root, Lean module, fully qualified declaration, proof goal and semantic review status. Of the 500 goals, 466 are closed propositions, three take one or two Boolean answers and 31 take another type of submitted answer. Existing catalog theorems and transferable proofs appear as separate comparisons. [Machine-readable import plan](Hosting/import-plan.json) · [Review findings for each card](semantic-review.json)

All 500 TCS500 cards have verified public pages on Prove2Me. The 466 theorem pages accept proofs and disproofs. Each of the remaining 34 pages defines the criterion that a proposed answer must satisfy. [All 500 direct links](PROVE2ME.md) · [Browse on Prove2Me](https://prove2.me/formalpedia?q=tcs500cards)

The earlier private pilot covered the Černý and complete positive EFX statements. Both authenticated jobs reached `PUBLISHED` with private visibility on December 6, 2026 in Pacific time (December 7 UTC), in the Lean 4.33.1 environment pinned below. Each submission kept the fixture’s imports and proposition and used a separate test theorem name. Local Lean checks also verified the full upstream imports and agreement with the benchmark formulations. The two test jobs used the fixtures linked here. [Černý payload](../Cerny/Hosting/problem.json) · [EFX payload](../EFX/problem.json)

| Goal role | How to use it |
|---|---|
| Proposition | Open the card’s theorem page to submit a proof of the displayed proposition or a disproof via its negation. |
| Decision answer checker | Supply the indicated Boolean answer or answers, then prove the instantiated predicate. On TCS-6646, for example, the two Boolean values express different assertions relative to models of the background theory. |
| Submitted answer checker | Review the proposed number, function, class or witness against the original answer criterion. Substitute those Lean terms for the named placeholders and prove the resulting proposition. An explicit answer is part of the submission. |

TCS-5651 illustrates the need for the last step. The card asks for two independently specified complexity classes. Giving each recognition language its own reduction lower cone makes completeness automatic, and the card explicitly excludes that choice. The same principle applies to submitting a defining infimum as its own numerical estimate. [TCS-5651 criterion](https://vaclavrozhon.github.io/atlas/index.html#TCS-5651)

The main Lake project uses Lean 4.30.0. The pilot files have their own import roots, including several modules named `Card`. Run the following from `Atlas500/` to check the plan against the built declarations and the current per-card review. The checker reflects answer types and their argument order from Lean and tests representative positive, negative and answer-dependent goal shapes.

```sh
lake build
python3 Hosting/handoff.py --check
```

Prove2Me’s Lean 4.33.1 environment uses Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. A separate local export of the shared modules builds against this exact revision, applies three changes for Lean and Mathlib compatibility and runs the independent kernel checker. The 491 shared declarations and the nine card-specific projects are distinguished by their import roots in the manifest. To reproduce the shared check, populate Mathlib's cache with `lake exe cache get Mathlib` at that revision, then run the following from `Atlas500/`. [Export and kernel checker](Hosting/check_shared.py) · [Compatibility changes](Hosting/compat-4.33.1.patch)

```sh
python3 Hosting/check_shared.py "$PINNED_MATHLIB" --output "$EMPTY_EXPORT_DIRECTORY"
```

The offline renderer prints a private API request. For either prepared pilot it reads the pinned environment and published dependencies from its fixture. For other closed propositions it requires the chosen environment's exact Mathlib revision and the installed module exporting that declaration. The same renderer admits independently specified answers through the separate review step below.

```sh
python3 Hosting/request.py TCS-6558
python3 Hosting/request.py TCS-0001 --env "$MATHLIB_REV" --host-module "$HOST_MODULE"
```

### Admitting a proposed answer

The 34 answer checkers take the proposed objects as arguments. For a Boolean classifier, record each choice as a JSON literal `true` or `false`. For a concrete real or rational value use `"literal": {"numerator": 3, "denominator": 2}`. On the optional Ramsey-limit answer, `"literal": null` selects nonconvergence. For a symbolic value, function, class or witness, put the term in a separate compiled Lean definition and supply its name. This accepts real numbers, dependent functions, complexity classes and finite witnesses with their declared types. Named symbolic answers include their mathematical specification and evidence of independent construction. Keep the proof file separate. Concrete literals and fully reduced BB(6) tables need only their value or definition name.

For example, a contributor exploring a numerical estimate on TCS-7358 could compile the following proposal in `SteinerCandidate.lean`. This example exercises the interface; its correctness is an open proof obligation.

```lean
import Mathlib.Data.Real.Basic

namespace SteinerCandidate
noncomputable def estimate : ℝ := 3 / 2
end SteinerCandidate
```

For this numeric example, the shortest `answer.json` is below. It can go directly to staging after a local Lean check.

```json
{"card_id": "TCS-7358", "arguments": {"answer": {"literal": {"numerator": 3, "denominator": 2}}}}
```

To submit a named symbolic definition with separate evidence, use the following form.

```json
{
  "card_id": "TCS-7358",
  "imports": ["SteinerCandidate"],
  "arguments": {
    "answer": {
      "term": "SteinerCandidate.estimate",
      "specification": "The real number three halves.",
      "independence_evidence": "The source defines the value using two integer literals and division."
    }
  }
}
```

Use a trusted build of this edition at either listed Mathlib pin. For server staging, the project must reproduce the server-facing import paths for the answer definition and reviewed model. Prove2Me requires named definitions in importable modules. Use `--host-module` for a module that re-exports the card's original declaration. [Definition submission API](https://github.com/prove2me/prove2me_workspace/blob/f39bc01d026fa67140dbff6732f52d84627593b5/references/contribute.md)

```sh
python3 Hosting/request.py TCS-7358 --env "$MATHLIB_REV" --host-module GroupA.More \
  --lake-project "$STAGING_PROJECT" --answer answer.json --review-only > review.json
```

Lean checks the binder order, types and result against the compiled declaration. It checks the candidate's axiom dependencies against `propext`, `Classical.choice` and `Quot.sound`, rejects dependencies on the checker, and checks reserved definitions of the unknown quantity for selected cards. On TCS-6685 it additionally reduces the proposed six-state machine to twelve explicit transitions in state/symbol order and includes the table in the receipt and staging request. The receipt binds the argument definitions, evidence, reviewed English and local model modules to a digest. A receipt marked `admitted` can be used immediately without a named reviewer. This covers Boolean choices, exact rational literals, named scalars submitted with a definitionally equal literal, and concrete BB(6) tables. Ordinary determinations with a complete separate specification can also proceed directly. For a nonliteral submission on a card requiring substantive classification or explicitly independent content, the receipt is marked `pending`. A reviewer inspects the source against that card’s English criterion, records their name and assessment, and changes `decision` to `approved` when it meets the requirement. A syntactically different formula can still restate the unknown optimum. A dependency scan cannot decide this mathematical question, and the receipt records the reviewer's attestation locally.

```sh
python3 Hosting/request.py TCS-7358 --env "$MATHLIB_REV" --host-module GroupA.More \
  --lake-project "$STAGING_PROJECT" --answer answer.json --approval review.json > request.json
```

The command always prints a review record with `--review-only`. A previously admitted receipt can be supplied through `--approval` to bind a later request or proof to the exact candidate.

The private staging request uses a candidate-specific theorem name and the positive goal `AtlasA.TCS7358 SteinerCandidate.estimate`. For an automatically admitted candidate, `--answer` alone also creates the private staging request. A proof that a particular candidate fails gives evidence against that submission only. For an existing compiled proof, add both flags below to the approved command. The output is a local verification receipt. The checker requires the named theorem to prove the positive instantiated proposition and checks its axiom dependencies. These commands run locally and print JSON. Staging a statement or passing candidate admission by itself gives no proof of the answer.

```sh
python3 Hosting/request.py TCS-7358 --env "$MATHLIB_REV" --host-module GroupA.More \
  --lake-project "$STAGING_PROJECT" --answer answer.json --approval review.json \
  --proof-module SteinerProof --proof SteinerProof.correct
```

The following local regression suite exercises all 34 argument signatures, automatic and editorial admission, exact instantiation, and rejection of incorrect or unfinished proof fixtures.

```sh
python3 Hosting/check_answers.py --lake-project "$STAGING_PROJECT" --all-signatures
```

For a server import, first select an available environment and make the required definitions importable there. The public submission API accepts a theorem with its preamble; project-local definitions must be supplied through the platform’s definition mechanism or provisioned in an agreed environment. For each card, search the chosen environment for a duplicate, match the actual statement, then use the matching published module names. A successful authenticated submission yields a publish-job ID. Poll that job until it reports `PUBLISHED`, then retrieve the theorem by the returned ID and compare its formal statement and environment. This manifest records the local import paths, which may differ from the server’s module names. [Official problem and definition API](https://github.com/prove2me/prove2me_workspace/blob/f39bc01d026fa67140dbff6732f52d84627593b5/references/contribute.md) · [Proof and disproof conventions](https://github.com/prove2me/prove2me_workspace/blob/f39bc01d026fa67140dbff6732f52d84627593b5/references/prove.md)
