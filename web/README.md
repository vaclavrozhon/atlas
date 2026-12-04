# Reader sources

This directory contains `index.html`, `app.js`, `proposal.js`, `math.js`, `style.css`,
`.nojekyll` and local KaTeX assets in `vendor/`.

`map.html`, `map.js` and `map.css` provide the separate interactive problem map.
It reads the same `data.js`, keeps the 500 selected problems (including isolated nodes),
and draws each related-problem pair once. D3's local force simulation combines
relationship springs, repulsion, collision avoidance and a weaker category
attraction. The category force is the normalized sum of pairwise attractions,
computed through category centroids; it does not add invented relationship edges.
Search and category selection highlight the existing layout. Drag nodes or pan
the background, zoom, pause, and use Fit map to return to the whole graph.
Hover previews show a short excerpt from the working summary or the formal statement. Clicking, tapping or keyboard
selection keeps a preview open, with a link to the original catalogue card.
Arrow keys browse problems and Enter focuses the full-card link; Escape dismisses
the preview. Reduced-motion preferences pause the simulation after initial layout.
The map also opens offline and checks consistent live catalogue snapshots online,
preserving positions while removing inactive nodes and their links. Map previews use each problem’s benchmark category.
The locally bundled D3 version and license are documented in `vendor/D3.md`.

Run `make serve` from the repository root to build and view the reader.
`make publish` produces the complete site in ignored `build/`; its `index.html`
also opens directly offline. Generated JSON, CSV, `data.js` and reports belong
only in `build/` and are rebuilt from canonical data.

The reader begins with short problem summaries across the 35 categories. A title
opens the precise statement, dated assessment and sources. Further disclosures hold
definitions, proof criteria, references and related problems. Filters include
category, solution status and the dated top 50, 100 and 200 subsets. About & downloads
includes the glossary, public exports and the GitHub suggestion form.

Progress counts each problem once, starting on the first public date of its solution. When the benchmark has a sourced Lean proof of the full result, the chart moves its share from light to dark green on the proof date. The timeline, research-area bars, map and catalogue use the same status colors. The published solution CSV includes the Lean proof date and source.

The public card schema is in `scripts/public_catalog.py`; the same records feed
the catalogue, downloadable subsets and live updates. `scripts/public_files.py`
lists distributable files. In solution exports, a blank point estimate paired
with `probability_solved_upper_bound` means the probability of an existing public
solution is strictly below that bound.

The reader shows every matching problem on one page. A direct link opens its card
and clears any filters that would hide it. Related links stay inside the published
cohort. Both pages fetch full data snapshots on edition changes.

Mathematical expressions use explicit LaTeX delimiters and the bundled KaTeX.
`math.js` shares formula boundaries between paragraph rendering and compact
previews, so blank lines or excerpt limits cannot split a formula. Source excerpts
and reference titles render math too. Long inline expressions scroll within the
card on small screens. Search uses readable mathematical text rather than requiring
LaTeX command names.
