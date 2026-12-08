# Review of the 500 Lean statements

Each TCS500 card links to one primary Lean declaration. We compared each declaration and its definitions with the card's English question, definitions and acceptance criterion. For an algorithmic question, the comparison includes the input representation, accessible operations, quantifier order, resource accounting and the required behavior on every execution. Each row in the index records the conclusion of this editorial comparison. The review used language models. Lean's kernel independently checks the mathematical declarations and submitted proofs. [Side-by-side index](INDEX.md) · [Individual comparisons and source hashes](semantic-review.json) · [Verification record](../CHECKS.txt)

The December 7 review revisited all 101 cards that carried a qualification on December 6. The December 8 editions standardized numerical acceptance criteria and selected single propositions for seven further cards. The selection now includes decidability of rational point-to-point reachability under a piecewise-affine self-map of the real unit interval (TCS-5682). The earlier concurrent Kleene algebra question (TCS-6359) remains in the historical series. The current index records an editorial match for each of the 500 primary targets. The statement edition linked from the repository README pins the English wording and shared glossary.

## Submitting a solution

For 476 cards the target is a proposition. A solver can establish the proposition or its negation. For example, the Černý statement covers every complete deterministic finite automaton with a nonempty alphabet, including the one-state case. [Černý target](../Cerny/Statement.lean)

For 24 cards, supplying an answer is part of the problem. Twenty-two require a number or function within an inclusive absolute tolerance of 1/100, pointwise across the whole stated domain for functions. The Ramsey growth-base card accepts a proof of divergence, or convergence with an independently specified value within 1/100 of the limit. The six-state Busy Beaver card requires an explicit maximizing machine. [Hosting workflow](PLATFORM.md) · [Typed arguments for every card](Hosting/import-plan.json)

## Examples of changes

| Card | English question and Lean target |
|---|---|
| TCS-7349 · Parallel exact maximum flow | The adopted priority-CRCW model starts with one active processor. Spawning another worker is an instruction, its execution begins in a later round, and the model charges work and depth. [Program](GroupA/Parallel.lean) |
| TCS-6112 · An impredicative universe | The function-extensionality and univalence conditions use the canonical maps constructed from identity elimination. [Model](GroupA/ImpredicativeUniverse.lean) |
| TCS-0300 · Randomized online labeling | The formal machine supplies a sequence of writes. Changing a surviving item's label twice and restoring its original label incurs both movement costs. [Movement accounting](GroupD/Labeling.lean) |
| TCS-7113 · Polynomial identity testing | Every variable, constant and arithmetic gate has its own node. The designated output must be the zero element of the integer polynomial ring, and the bit decider must reject malformed encodings. [Circuit representation](GroupD/Circuits.lean) |
| TCS-7174 · Integer multiplication | Both factors have separate, endmarked tapes. The output must occupy exactly twice the input length. A submitted real number is compared with the infimum of attainable exponents. [Multitape target](GroupD/Arithmetic.lean) |

Existing proofs sometimes concern a different variant of an important problem. Such evidence has its own link and statement. For example, the ETH and SETH primary targets require treatment of repeated clauses and malformed inputs. The linked finite-stack proofs specify their own parser and size parameter. [SAT comparison](../SAT/README.md)

To inspect a card, run `python3 Atlas500/index.py --card TCS-0427` at the repository root. Run `python3 Atlas500/index.py --check` to compare the card, acceptance criterion, referenced glossary entries and bound source files against their fingerprints. Pin the Git commit to keep using the same edition.
