# Reader sources

This directory contains `index.html`, `app.js`, `proposal.js`, `math.js`, `style.css`,
`.nojekyll` and local KaTeX assets in `vendor/`.

`map.html`, `map.js` and `map.css` provide the separate interactive problem map.
It reads the same `data.js`, keeps all active records (including isolated nodes),
and draws each related-problem pair once. D3's local force simulation combines
relationship springs, repulsion, collision avoidance and a weaker category
attraction. The category force is the normalized sum of pairwise attractions,
computed through category centroids; it does not add invented relationship edges.
Search and category selection highlight the existing layout. Drag nodes or pan
the background, zoom, pause, and use Fit map to return to the whole graph.
Hover previews reuse the complete saved working summary, falling back to the
existing question excerpt when no summary exists. Clicking, tapping or keyboard
selection keeps a preview open, with a link to the original catalogue card.
Arrow keys browse problems and Enter focuses the full-card link; Escape dismisses
the preview. Reduced-motion preferences pause the simulation after initial layout.
The map also opens offline and checks consistent live catalogue snapshots online,
preserving positions while removing inactive nodes and their links. Map previews use the published category and selection label for each card.
The locally bundled D3 version and license are documented in `vendor/D3.md`.

Run `make serve` from the repository root to build and view the reader.
`make publish` produces the complete site in ignored `build/`; its `index.html`
also opens directly offline. Generated JSON, CSV, `data.js` and reports belong
only in `build/` and are rebuilt from canonical data.

The reader supports search, Compact and Full layouts, category and selection filters,
and the dated top 50, 100 and 200 subsets. Cards carry fixed editorial labels.
The catalogue and map read the same publication. The public service has retired its
collaboration endpoints. GitHub problem suggestions still use a browser-local draft.

The public card schema is in `scripts/public_catalog.py`; the same records feed
the catalogue, downloadable subsets and live updates. `scripts/public_files.py`
lists distributable files. In solution exports, a blank point estimate paired
with `probability_solved_upper_bound` means the probability of an existing public
solution is strictly below that bound.

Both layouts show related active problems by title and stable ID, without inline
explanations. The first five are visible and longer lists can be expanded.
Navigation reveals the target even outside current filters or pagination. Live
updates refresh incoming titles, remove retired targets, and preserve expanded
related lists.

Mathematical expressions use explicit LaTeX delimiters and the bundled KaTeX.
`math.js` shares formula boundaries between paragraph rendering and compact
previews, so blank lines or excerpt limits cannot split a formula. Source excerpts
and reference titles render math too. Long inline expressions scroll within the
card on small screens. Search uses readable mathematical text rather than requiring
LaTeX command names.
