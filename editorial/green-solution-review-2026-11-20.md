# Solution review of the selected green cards

20 November 2026

All 517 green cards in the dated selection are assessed. 75 cross the threshold for a public solution, 433 are judged likely open, and 9 need a closer look. The judgment applies to the precise statement, including its input representation, computational model, quantifiers and accepted numerical tolerance. A refutation settles a yes/no card.

[Open the review queue](http://127.0.0.1:8765/?selection=green&solution=uncertain) · [Browse the solved cards](http://127.0.0.1:8765/?selection=green&solution=solved) · [Download timeline data](http://127.0.0.1:8765/solution-assessments.csv)

## Cases for joint review

| Card | Probability solved | Question to check | Evidence |
| --- | ---: | --- | --- |
| [TCS-6678 · FO model checking on hereditary monadically dependent graph classes](http://127.0.0.1:8765/#TCS-6678) | 65% | Does effective monadic dependence make the parameter bound computable in the construction-sequence and type-counting arguments? | [Source 1](https://arxiv.org/abs/2611.08143) |
| [TCS-0940 · Lifting CSP sketching resistance to sublinear streaming resistance](http://127.0.0.1:8765/#TCS-0940) | 40% | Does sketching resistance always yield the basic-LP gap required for the new streaming lower bound at the same approximation parameters? | [Source 1](https://eccc.weizmann.ac.il/report/2026/054/) |
| [TCS-6528 · Unknot recognition in polynomial time](http://127.0.0.1:8765/#TCS-6528) | 25% | Does the local-minimality lemma hold for every unknot diagram, with a polynomial bound on the compressed updates? | [Source 1](https://arxiv.org/abs/2609.06492v1) |
| [TCS-6879 · Explicit near-optimal vertex expanders](http://127.0.0.1:8765/#TCS-6879) | 25% | Can the relative-loss construction guarantee at least d − 2 − δ neighbors per vertex for the specified degree and quantifier order? | [Source 1](https://www.math.ias.edu/~avi/BOOKS/expanderbookr1.pdf) · [Source 2](https://arxiv.org/abs/2504.15087) |
| [TCS-0008 · Strongly polynomial linear programming](http://127.0.0.1:8765/#TCS-0008) | 20% | Has either general LP preprint’s claimed bound been independently established for arbitrary coefficient matrices? | [Source 1](https://arxiv.org/abs/2503.12041v10) |
| [TCS-4894 · Parity versus $\mathrm{AC}^{0}$ with shallow quantum preprocessing](http://127.0.0.1:8765/#TCS-4894) | 20% | Can the QAC⁰ single-output lower bound cover average correlation after arbitrary AC⁰ processing of all measured qubits? | [Source 1](https://github.com/openai/math/blob/main/preprints/Product-projection-localization-and-the-QAC0-parity-lower-bound-September-24-2026/paper.pdf) |
| [TCS-6519 · Quantum capacity of the qubit depolarizing channel](http://127.0.0.1:8765/#TCS-6519) | 15% | Do computable upper and lower curves certify absolute error 0.01 simultaneously at every depolarizing noise rate? | [Source 1](https://arxiv.org/abs/2509.15106) |
| [TCS-6539 · Almost-linear triangle detection](http://127.0.0.1:8765/#TCS-6539) | 15% | Is there a corrected error-amplification step for the proposed triangle detector within its claimed near-linear total time? | [Source 1](https://arxiv.org/abs/2509.03215v1) |
| [TCS-6615 · Polynomial-time finite-group isomorphism in the Cayley-table model](http://127.0.0.1:8765/#TCS-6615) | 15% | Does the claimed reduction and algorithm handle all Cayley tables within polynomial time, including the unrestricted isomorphism step? | [Source 1](https://www.preprints.org/manuscript/202510.0113/v4) |

## How to read the data

Each card has an independent, nullable `solved` field and an editorial `probability_solved`. Probabilities above 0.90 give true, probabilities below 0.10 give false, and both endpoints belong to the review interval. Estimates are judgments about the existence of a public solution, with no statistical calibration. For routine negative searches, 0.05 denotes the same coarse confidence band.

Every title received an individual literature search. Earlier source reviews supplied the original formulations and prior progress. Candidate solutions were compared to the full card, including conditional assumptions, partial cases and later corrections. The review also covered the OpenAI manuscript collection, Anthropic formalizations and the Hexagon catalogue. A likely-open judgment records the result of this search. The referenced literature does not certify that every possible publication was found.

Confirmed rows have `public_date`, `date_basis`, `date_source` and `solution_url`. The date is the earliest dated record located for a matching result. For arXiv it normally uses the first matching version’s submission date. A dated announcement takes precedence over a private draft date. The estimate and review date are kept separately. Several cards can share a solution. The area at review uses the saved human category choice.

The source of truth is [the assessed records](../data/solution_assessments.json). The publication step attaches each entry to its card as `solution_assessment` and generates a [CSV](http://127.0.0.1:8765/solution-assessments.csv) and [JSON](http://127.0.0.1:8765/solution-assessments.json). Sort nonempty dates to plot resolved cards over time. The dated selection and historical source-status fields preserve the original benchmark cohort.
