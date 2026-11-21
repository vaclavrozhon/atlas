# TCS500 benchmark

The TCS500 benchmark tracks progress on 500 selected open problems in theoretical
computer science. Its source library documents the problems and their solutions. The catalogue contains candidates at different review stages;
inclusion alone does not certify current openness.

The 20 November 2026 edition contains **500 green problems**, with 25 in each of ten large categories and 10 in each of twenty-five small categories. The 18 yellow cards form a recoverable reserve. The other 638 active cards are red. The catalogue includes 33 shared definitions. The earlier formulation pass covered 517 green cards and archived the pre-cutoff Ramanujan problem. [Final edition and reserve decisions](editorial/final-500-2026-11-20/README.md)

The top 50, 100 and 200 are nested selections from those 500, with places allocated across all 35 categories. Their dated membership is preserved alongside the previous ranking views. [Subsets by category](editorial/final-500-2026-11-20/subsets.md)

Each documented solution has a public date, solver credit and a primary attribution source. The scenario moves academic and independent discoveries two calendar months earlier and adds 50 hypothetical solves to the October 6 OpenAI announcement. [Model inputs and milestones](editorial/final-500-2026-11-20/fit.json)

The preceding formulation audit records a verdict for the 517 cards then marked green,
including the model and answer-criterion changes made during the review.
[Per-card formulation audit](editorial/green-formulation-audit-2026-11-20.md)

The [project manifest](docs/MANIFEST.md) allows proposition, numerical and curve
questions, with Lean-checked answers and default absolute accuracy 0.01 for
numerical targets, including integers. Explicit exact targets such as BB(6)
use the answer representation specified on their card.
Scientific selection, precise statements, sources, categories and benchmark
success are defined in [docs/RULES.md](docs/RULES.md).
All project-authored content is English.

Only **active** cards in `data/cards/` receive routine editorial work. Inactive
cards keep their full contents in `data/archive/cards/` and are absent from the
reader, exports and benchmark selection. Pruning archives a card instead of
erasing it; reactivation requires an explicit user request. See the
[manifest](docs/MANIFEST.md) for this policy.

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
builds `definitions.html`, and writes `selected-green.json`, `selected-yellow.json`, and the three `selected-green-top*.json` files from the editorial selection.

## Deployment

The reader is published at [TCS500 benchmark](https://vaclavrozhon.github.io/atlas/?selection=green).
`make deploy` copies `build/` into a temporary checkout and pushes an ordinary
commit to `origin`'s `gh-pages` branch. The source checkout and index stay unchanged.
In GitHub Settings → Pages, use branch `gh-pages`, directory `/`.

After building, `python3 scripts/deploy_pages.py --dry-run` validates the local
snapshot without uploading it. Library and research files are outside the
published directory.

Votes and shared selection use the separately deployed
[service](services/notes/README.md). Thumbs-up/down scores determine live order
within categories, with editorial priority breaking ties. Selection colors
persist independently and can be edited by everyone directly on each card,
without a login or editor key. Existing community
feedback is preserved in `research/community-feedback-20261105/` and in the
service, but the final reader neither loads nor displays it. New problem proposals
can still be submitted through the GitHub form.
