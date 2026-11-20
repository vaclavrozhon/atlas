# Green-card editorial review, 20 November 2026

The downloaded human selection contained 518 green cards in 35 categories. After the approved removal of TCS-6874, the local edition contains **517 green and 638 red cards**. The category counts use the editors’ current placements, including moves between large and small categories. The Green filter and the `selected-green.json` export use the same selection.

The second pass checked statements, local definitions, notation, answer criteria and shared-definition links across the selection. It changed reader-facing mathematical text on **145 cards**, including 61 formal statements, 102 sets of local definitions and 51 answer criteria. Glossary links changed on 490 cards. The two groups overlap. Seventeen cards kept their wording and links. The first-pass selection and report remain available in the [original editorial record](definitions-2026-11-20/README.md).

## What changed on the cards

| Cards | Previous wording or convention | Reviewed edition |
| --- | --- | --- |
| [ETH](../data/cards/TCS-6593.json), [SETH](../data/cards/TCS-6595.json) | Two long descriptions independently defined how to encode the same bounded-width CNF. | Both use the same literal and clause encoding and rate. The exponential factor depends on distinct variables. The polynomial factor counts every encoded bit, including repeated clauses. ETH fixes width three. In SETH the width may depend on the requested saving. |
| [Superlinear circuit lower bounds](../data/cards/TCS-0015.json), [NP versus P/poly](../data/cards/TCS-0021.json), [Circuit-SAT](../data/cards/TCS-7523.json) | The letter N could denote either an asymptotic threshold or a bit length. Descriptions repeatedly specified basic circuit syntax. | A lower-bound threshold is written n₀. CC with a basis subscript is the minimum over circuits computing the function. On Circuit-SAT, s counts operation gates of the supplied circuit and N counts its encoded bits. |
| [TC⁰ versus NC¹](../data/cards/TCS-6535.json), [NEXP versus TC⁰](../data/cards/TCS-7161.json) | The two majority gates have different rules for an even tie. | Each card names its rule and charges repeated wires. Ties give zero on the first card and one on the second. |
| [Černý conjecture](../data/cards/TCS-6558.json) | Twenty-nine unrelated questions included the same paragraph about ruling out an algorithm. | Each now states its own proof obligation. Here, a refutation consists of one synchronizing automaton for which every word of length at most (n − 1)² fails to reset it. |
| [Critical Ising dynamics](../data/cards/TCS-6668.json), [four-state Potts dynamics](../data/cards/TCS-7481.json) | Separate descriptions of total variation and worst-start mixing time obscured the units of the bounds. | Both refer to the same distance and tolerance. The Ising clock counts individual site updates. The Potts clock counts entire Swendsen–Wang updates. |
| [Exact shortest vector in BQP](../data/cards/TCS-7169.json), [randomized metric distortion](../data/cards/TCS-6634.json) | The shortest-vector norm broke across math boundaries, and stray symbols obscured the distortion infimum and error bound. | The shortest-vector minimization appears in one equation. The voting card defines the social-cost inequality even at zero optimum and requires a certified absolute error of 1/100. |

The edition includes **33 shared entries**. The 15 additions cover the SAT encoding for ETH/SETH, the polynomial hierarchy, parameterized reductions, finite automata, approximation ratios, total variation and mixing, online competitiveness, streaming, cell probes, learning error, uniform quantum computation, string edit distance, relational structures, numerical answer certificates and synchronous distributed rounds. Each card specifies its own model where it specializes a convention. [Shared glossary](../data/definitions.json)

## Archival decision

The 2006 survey bounds every adjacency eigenvalue after the first in absolute value, including the least eigenvalue. Its conjecture asks for arbitrarily large witnesses at each fixed degree. Positive limiting probability for the two-sided Ramanujan property supplies such witnesses. Huang, McKenzie and Yau posted the proof on 28 December 2024, before the benchmark cutoff of 1 January 2026. The archived card preserves the historical source, distinguishes the bipartite result and records the evidence for removal. [Archived card](../data/archive/cards/TCS-6874.json) · [Hoory, Linial and Wigderson](https://www.ias.edu/sites/default/files/math/csdm/05-06/shoory_expander_graphs_and_their_applications.pdf) · [Huang, McKenzie and Yau](https://arxiv.org/abs/2412.20263)

## Coverage by editorial category

The last two columns count surviving cards with changes to their text and glossary links, respectively. A card can be in both columns.

| Category | Green cards | Text edited | Links edited |
| --- | ---: | ---: | ---: |
| Computational complexity | 25 | 17 | 25 |
| Algorithms | 21 | 4 | 20 |
| Automata and formal languages | 24 | 7 | 23 |
| Logic, verification and automated reasoning | 25 | 6 | 21 |
| Distributed, parallel and sublinear algorithms | 25 | 5 | 24 |
| Optimization and numerical computation | 25 | 4 | 21 |
| Geometry, topology and metric spaces | 27 | 7 | 26 |
| Learning theory | 25 | 4 | 25 |
| Cryptography and differential privacy | 25 | 12 | 24 |
| Quantum computation and information | 25 | 0 | 23 |
| Computability and algorithmic information theory | 10 | 1 | 10 |
| Proof complexity | 10 | 1 | 10 |
| Communication complexity and Boolean function analysis | 10 | 3 | 9 |
| Fine-grained complexity | 10 | 2 | 10 |
| Pseudorandomness and derandomization | 10 | 1 | 10 |
| Parameterized complexity and algorithms | 12 | 4 | 12 |
| Approximation algorithms and inapproximability | 12 | 7 | 12 |
| Online algorithms, scheduling and packing | 12 | 11 | 12 |
| Average-case analysis | 10 | 2 | 9 |
| Sampling, Markov chains and mixing times | 11 | 6 | 10 |
| Counting and enumeration | 10 | 4 | 10 |
| Structural graph theory | 10 | 2 | 10 |
| Graph algorithms | 14 | 2 | 14 |
| Data structures | 11 | 4 | 10 |
| Dynamic algorithms | 10 | 0 | 10 |
| String algorithms and computational biology | 10 | 2 | 10 |
| Game theory, social choice and fair division | 10 | 2 | 8 |
| Algebraic algorithms | 12 | 3 | 12 |
| Algebraic complexity | 12 | 0 | 12 |
| Lattices and computational number theory | 11 | 3 | 11 |
| Coding and information theory | 14 | 2 | 14 |
| Property testing and distribution learning | 10 | 3 | 10 |
| Constraint satisfaction | 10 | 6 | 10 |
| Database theory | 10 | 1 | 10 |
| Miscellaneous | 9 | 7 | 3 |
| **Total** | **517** | **145** | **490** |

## Scientific status before publication

Among the surviving cards, 27 carry the `open` label, 433 record openness in their cited source and 49 carry the explicit `uncertain` label. Eight carry a dated resolution after the cutoff and evidence that they were open at the cutoff. The catalogue treats them as eligible historical questions. These counts describe the existing scientific reviews. Catalogue-wide literature checking and Lean proof verification are separate work.

The 49 explicitly uncertain cards are grouped below for the status review. Each link opens the underlying record with its references and status note.

- **Logic, verification and automated reasoning** — [TCS-4245](../data/cards/TCS-4245.json), [TCS-7192](../data/cards/TCS-7192.json).
- **Distributed, parallel and sublinear algorithms** — [TCS-0940](../data/cards/TCS-0940.json).
- **Optimization and numerical computation** — [TCS-0008](../data/cards/TCS-0008.json), [TCS-7314](../data/cards/TCS-7314.json), [TCS-0687](../data/cards/TCS-0687.json), [TCS-0673](../data/cards/TCS-0673.json).
- **Geometry, topology and metric spaces** — [TCS-6528](../data/cards/TCS-6528.json).
- **Learning theory** — [TCS-6542](../data/cards/TCS-6542.json), [TCS-3391](../data/cards/TCS-3391.json), [TCS-5090](../data/cards/TCS-5090.json), [TCS-6543](../data/cards/TCS-6543.json), [TCS-7294](../data/cards/TCS-7294.json), [TCS-4592](../data/cards/TCS-4592.json), [TCS-5088](../data/cards/TCS-5088.json), [TCS-5119](../data/cards/TCS-5119.json), [TCS-5434](../data/cards/TCS-5434.json), [TCS-5847](../data/cards/TCS-5847.json), [TCS-5902](../data/cards/TCS-5902.json), [TCS-5087](../data/cards/TCS-5087.json).
- **Cryptography and differential privacy** — [TCS-6545](../data/cards/TCS-6545.json), [TCS-0465](../data/cards/TCS-0465.json), [TCS-7229](../data/cards/TCS-7229.json).
- **Quantum computation and information** — [TCS-6517](../data/cards/TCS-6517.json), [TCS-6519](../data/cards/TCS-6519.json), [TCS-5077](../data/cards/TCS-5077.json), [TCS-6521](../data/cards/TCS-6521.json).
- **Computability and algorithmic information theory** — [TCS-6647](../data/cards/TCS-6647.json).
- **Communication complexity and Boolean function analysis** — [TCS-5326](../data/cards/TCS-5326.json), [TCS-6450](../data/cards/TCS-6450.json).
- **Pseudorandomness and derandomization** — [TCS-0003](../data/cards/TCS-0003.json), [TCS-6879](../data/cards/TCS-6879.json).
- **Parameterized complexity and algorithms** — [TCS-6734](../data/cards/TCS-6734.json).
- **Online algorithms, scheduling and packing** — [TCS-6575](../data/cards/TCS-6575.json), [TCS-7316](../data/cards/TCS-7316.json).
- **Average-case analysis** — [TCS-6657](../data/cards/TCS-6657.json).
- **Sampling, Markov chains and mixing times** — [TCS-6622](../data/cards/TCS-6622.json).
- **Counting and enumeration** — [TCS-6821](../data/cards/TCS-6821.json).
- **Structural graph theory** — [TCS-6652](../data/cards/TCS-6652.json), [TCS-7216](../data/cards/TCS-7216.json).
- **Graph algorithms** — [TCS-6539](../data/cards/TCS-6539.json).
- **Dynamic algorithms** — [TCS-6625](../data/cards/TCS-6625.json).
- **String algorithms and computational biology** — [TCS-7322](../data/cards/TCS-7322.json).
- **Algebraic algorithms** — [TCS-6615](../data/cards/TCS-6615.json).
- **Coding and information theory** — [TCS-6606](../data/cards/TCS-6606.json).
- **Property testing and distribution learning** — [TCS-6630](../data/cards/TCS-6630.json).
- **Database theory** — [TCS-0482](../data/cards/TCS-0482.json).
- **Miscellaneous** — [TCS-7521](../data/cards/TCS-7521.json), [TCS-7518](../data/cards/TCS-7518.json).

## Verification

`make check` exercises rebuilding, editorial ranking and selection, exports and reversible archival in an isolated copy. `node tests/math.cjs` checks every active card’s formula boundaries and KaTeX rendering. `node tests/check_definition_revision.js` compares the green selection with the downloaded publication, verifies glossary links and checks red content, historical scientific reviews, offline data and ranked exports. Red cards retain their source content. The archive move changes derived positions in Structural graph theory and removes links to the archived card. The built-in browser displayed the 517-card Green filter and opened the shared encoding from SETH.
