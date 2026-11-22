# Checks

`make check` copies current canonical data, web sources and Python code into a temporary
directory, rebuilds the editorial and public editions, and runs category,
ranking, publication, import and deployment regressions. It leaves the working
reader and canonical source files untouched. The deployment test uses a temporary
local bare Git repository.

For the 20 November terminology revision, run `make publish` followed by
`node tests/check_definition_revision.js`. This checks the 518-card scope against
the immutable published commit, unchanged red cards, selection and ranking,
export agreement, glossary links, model distinctions and KaTeX parsing. It does
not launch a browser or contact the selection service. The immutable publication
commit must be available in Git; the ordinary `make check` remains independent
of publication history. The new shared-definition exports are also covered by
the clean publication regression in `make check`.

Inactive card contents are excluded from the routine check snapshot and are not
reviewed or validated. Archival regressions use small isolated fixtures to check
lossless moves, explicit restoration, reserved IDs and removal from live exports.

`make check-web` exercises the reader under a project URL prefix, direct file
opening, category selection, community forms, mobile layout and live deletions.
It checks full-catalogue fallback after missed updates and safe retries while
publication files temporarily disagree about the current version.
It also tests the notes/proposals/votes/selection worker against real SQLite.
The final reader must not fetch or render archived feedback; its GitHub proposal
form preserves browser-local drafts. All test writes go to isolated databases.
The public-reader regression also checks that archived comments, votes and selection editing are absent from page assets and requests.
Install its dependencies with `npm ci --prefix tests`. Install the bundled browser with `cd tests && npx playwright install chromium`, or set `PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH` to an existing headless Chromium executable. These checks do not submit GitHub issues or deploy a site.

`simplified-ui.cjs` provides additional focused UI regressions against the server
specified by `ATLAS_URL`. `community.cjs` starts its own local reader server and checks feedback privacy
and the preserved problem-proposal form.
GitHub issue submissions are mocked.
Historical one-off checks and saved screenshots were removed during cleanup.

`node tests/map.cjs` checks the separate problem map under a project URL prefix
and `file://`: active nodes, relationship deduplication, verbatim saved summaries,
hover and pinned previews, drag/pan/zoom, search, category highlighting, keyboard
access, formula rendering, safe text, consistent live updates and node removal,
empty catalogues, reduced motion and mobile touch. It uses local snapshot fixtures,
performs no external writes and saves review screenshots in a temporary directory.

`math.cjs` validates every LaTeX expression on every active canonical card with
the bundled KaTeX and checks balanced delimiters and formula-safe excerpts.
`math-browser.cjs` renders the summary and expanded statement for every benchmark card, checks parse errors
and unrendered delimiters, then exercises excerpts, reference titles and mobile
width using local fixtures. Both run in `make check-web`.

The archived voting and selection integration fixtures describe the retired collaboration UI. The public Worker regression checks its replacement without accessing D1.
