# TCS500 benchmark

The TCS500 benchmark tracks progress on 500 selected open problems in theoretical
computer science. The selection contains questions open on January 1, 2026. [Live progress](https://vaclavrozhon.github.io/atlas/progress.html)

As of December 8, 2026, **101 of 500 problems (20.2%)** have a likely public solution. Of these, 38 have a documented Lean proof and 63 have other public solution evidence. Of the remaining problems, 395 are likely open and four have an uncertain public-solution assessment. [December 8 solution review](editorial/solution-review-2026-12-08.md)

The December 8 selection adds exact reachability for one-dimensional rational piecewise-affine maps (TCS-5682). The archive preserves the negative answer to concurrent Kleene refinement (TCS-6359). The first public date of that deduction remains unverified, so the selection correction contributes no solution to the timeline. The benchmark has 25 green problems in each of ten large categories and 10 in each of twenty-five small categories. The source library has 32 yellow reserves, 622 red cards and 33 shared definitions. [December 8 selection and formulations](editorial/selection-2026-12-08.md) · [December 6 selection and evidence](editorial/selection-2026-12-06.md) · [December 3 edition](editorial/selection-2026-12-03.md) · [November 20 edition](editorial/final-500-2026-11-20/README.md)

The top 50, 100 and 200 are nested selections from those 500, with places allocated across all 35 categories. [Current rankings by category](data/green_subsets.json) · [November 20 ranked subsets](editorial/final-500-2026-11-20/subsets.md)

Each documented solution has a public date. Where a solver is credited, we link the source for that attribution. The November 20 modeling scenario moves academic and independent discoveries two calendar months earlier and adds 50 hypothetical solves to the October 6 OpenAI announcement. [November 20 model inputs and milestones](editorial/final-500-2026-11-20/fit.json)

The preceding formulation audit records a verdict for the 517 cards then marked green,
including the model and answer-criterion changes made during the review.
[Per-card formulation audit](editorial/green-formulation-audit-2026-11-20.md)

The [project manifest](docs/MANIFEST.md) allows proposition, numerical and curve
questions, with Lean-checked answers and default absolute accuracy 0.01 for
numerical targets, including integers. The sequential calibration exponent lies in [0, 1] and uses this tolerance.
BB(6) uses the exact witness specified on its card.
Scientific selection, precise statements, sources, categories and benchmark
success are defined in [docs/RULES.md](docs/RULES.md).
All project-authored content is English.

Only **active** cards in `data/cards/` receive routine editorial work. Inactive
cards keep their full contents in `data/archive/cards/` and are absent from the
reader, exports and benchmark selection. Pruning archives a card instead of
erasing it; reactivation requires an explicit user request. See the
[manifest](docs/MANIFEST.md) for this policy.

## Problem numbers

The reader, map, progress page and Prove2Me missions share the numbers in
[data/problem_numbers.json](data/problem_numbers.json). They follow the original
reading order, cycling through the categories. Filters preserve these numbers.
When replacing a problem, assign its slot to its successor and retain every
other number. Stable source IDs still identify the Lean statements and permalinks.
For example, `#269` and `#TCS-6508` both open the deque conjecture.

## Everyday work

Python 3.10+ and Make are sufficient for publication and data checks.

```sh
make serve      # build and serve at http://127.0.0.1:8766/
make publish    # rebuild the reader and exports in build/
make check      # isolated data, clean rebuild and deployment tests
make check-web  # build and run browser checks (Playwright and Chrome)
make deploy     # build and push the reader to GitHub Pages
```

Choose another port with `make serve PORT=8767`. After building, the reader also
opens directly from [build/index.html](build/index.html).

For the active card completion pass, use the
[unfinished-card inventory](research/card-completion-20260913/unfinished.md) and
[parallel review workflow](research/card-completion-20260913/README.md#parallel-review-workflow).
Before starting a card in a shared checkout, reserve it with
`python3 scripts/review_queue.py claim --worker YOUR_PROCESS_NAME`.

## Repository layout

| Path | Contents |
| --- | --- |
| [data/](data/README.md) | Active cards, a separate inactive archive, category and selection registries. |
| [web/](web/README.md) | Reader source assets. |
| [services/notes/](services/notes/README.md) | Account-free public notes API and durable storage. |
| `build/` | Generated reader and exports, ignored by Git and safe to rebuild. |
| [scripts/](scripts/) | Publication, import, validation and deployment code. |
| [tests/](tests/README.md) | Data, publication and browser checks. |
| [docs/RULES.md](docs/RULES.md) | Current editorial and repository rules. |
| [research/](research/README.md) | Research conclusions, sources and ongoing reviews. |
| [library/](library/README.md) | Independent bibliography, PDFs, texts and annotations. |

Edit `data/cards/TCS-XXXX.json` to change a problem. Its statement, sources,
category, importance and working summary live together. `make publish` derives
the reader without rewriting these inputs or recovering content from old outputs.
See [data/README.md](data/README.md) for imports and removals.

Shared terminology lives in `data/definitions.json`; cards reference stable
entry IDs in `definition_refs`. Keep card-specific models and exceptions in
their `definitions` field. Publication includes the glossary in JSON exports,
builds `definitions.html`, and writes `selected-green.json` and the three `selected-green-top*.json` subsets. To rebuild the complete local editorial exports, run `python3 scripts/publish.py --editorial --output build-editorial`.

## Deployment

The reader is published at [TCS500 benchmark](https://vaclavrozhon.github.io/atlas/).
`make deploy` copies `build/` into a temporary checkout and pushes an ordinary
commit to `origin`'s `gh-pages` branch. The source checkout and index stay unchanged.
In GitHub Settings → Pages, use branch `gh-pages`, directory `/`.

After building, `python3 scripts/deploy_pages.py --dry-run` validates the local
snapshot without uploading it. Library and research files are outside the
published directory.

The public catalogue and map are read-only. Selection labels, categories and ordering come from the published edition. New problem suggestions use the GitHub form. The former collaboration API retains its database and serves HTTP 410 on its retired routes. Public exports include scientific content, sources, and solution assessments. An open assessment recorded with a numeric upper bound refers to the probability that a public solution exists.
