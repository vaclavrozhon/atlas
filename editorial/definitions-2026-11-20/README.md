# Shared definitions for the green cards

The first terminology pass uses the Atlas publication and shared human selection
downloaded on **20 November 2026**. It covers **518 green cards** out of 1,156
active cards. The 638 red cards retain their published content exactly. The
current human selection differs from both the initial 504-green proposal and
the historical ranked Top 500; those older views were not used to choose scope.

## Changes

- Added 18 shared entries covering encodings, size parameters, asymptotics,
  uniform bit computation, P/NP/coNP, reductions, SAT, Boolean circuits, formulas,
  space, exponential time, randomness, advice, counting/search, RAM models,
  arithmetic circuits, cryptographic parameters and graph representations.
- Added references to the relevant entries on all 518 selected cards.
- Made 54 individually recorded field edits on 37 cards, primarily replacing
  repeated basic definitions and aligning circuit-size notation.
- Normalized complexity-class typography on 56 cards; this count overlaps with
  the 37 cards above. Source quotations and previous scientific reviews retain
  their original notation.
- Added a Definitions page and links in each card's Model & notation section.
  Every JSON subset carries the full shared glossary. CSV exposes reference IDs;
  `definitions.json` supplies their text. `selected-green.json` exports the actual
  dated human selection, including effective category overrides.
- Saved the selection and public-note snapshots so an offline preview displays
  the current choices. Live responses still provide subsequent updates.

`N` denotes full encoded input length in the common definitions; structural `n`
remains bound locally. Minimum Boolean circuit size uses `CC` with a basis/cost
subscript; a given circuit's size uses `s`. Formula leaf size uses `FS_DM`.
The De Morgan, all-binary-gates and charged-constant conventions remain distinct.
Exact MCSP thresholds, SAT variable counts, promises, uniformity and quantifier
order are preserved. A shared reference is not permission to infer additional
assumptions or convert precise bounds across arbitrary representations.

The reference assignment uses a term scan followed by targeted inspection of
the common definitions and circuit models. It is not a claim that all 518 long
formulations received a new mathematical audit. `definition_revision` records
that narrower scope; existing formulation and open-status reviews were not
promoted.

## Public notes

| Card | Note | Disposition |
| --- | --- | --- |
| TCS-7438 | “Typo Delta.” | Typeset Delta consistently in the statement and local definitions. |
| TCS-7524 | Mention NEXP/poly = coNEXP/poly. | Added context with the cardinality-advice argument and a reference to [Fortnow's 2004 explanation](https://blog.computationalcomplexity.org/2004/01/little-theorem.html). The uniform open question is unchanged. |
| TCS-7532 | F and G should be polynomial-time computable. | Made the existing reduction requirement explicit in the problem statement. |
| TCS-0515 | Statement unclear. | Red in the downloaded selection; outside this pass. |

The original public notes remain intact. No comment, message, color or category
change was sent to the service.

## Remaining issue

**TCS-6874, Ramanujan graphs:** the selected source draft lacks local definitions.
Its graph conventions and current-status issue need a substantive formulation
review before it can be treated as finished. The card now visibly flags this
gap. This pass does not choose a stronger variant on the author's behalf.

## Provenance and review

The downloaded publication is Git commit
`968c45792637fe9daea7103e02c9cb5bd381bee8` (catalogue version
`814ed1ebea0faa62f1a5`). Shared selection version:
`0404eb67813fe7f5dd15`. See [selection.json](selection.json) and
[comments.json](comments.json) for the captured service responses.

The latest available source branch, `codex/crypto-red-20261106`, predates five
published cards and the published origin annotations. A separate local baseline
commit (`c3f8828`) restored those existing additions and reader assets first.
The resulting 1,156 cards, category data and initial selection were checked for
exact equality with the downloaded publication. The
[baseline synchronization record](source-baseline-sync.json) distinguishes that
restoration from this terminology revision.

The editable source is `data/cards/` and `data/definitions.json`; `build/` is
generated with `make publish`. The initial downloaded publication and a working
preview also remain in the sibling `atlas/` checkout, but subsequent editing
should use this `atlas-source/` checkout.

- [edits.json](edits.json): exact before/after values and reasons for the 54 field edits.
- [manifest.json](manifest.json): all green IDs, edited fields, glossary links and typography changes.
- [validation.json](validation.json): targeted invariants and mathematical rendering checks.
- `git diff c3f8828`: complete source changes, including shared definitions and UI.

Validation: `make check` passed the clean rebuild, ranking, selection,
publication/export, import/archive, related-card and local deployment regressions.
The targeted terminology check passed for all 518 green and 638 unchanged red
cards; 22,027 mathematical expressions parsed without errors, as did all shared
entries. The built-in browser confirmed the green count, card links and glossary
layout. This work is local and has not been deployed to the public Atlas.
