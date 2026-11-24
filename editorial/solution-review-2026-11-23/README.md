# TCS500 solution review, November 23, 2026

Seven cards crossed the 90% threshold for a public solution. Four independent research results account for the seven changes. All seven were previously in the likely-open group.

| Review | Public solution likely | Likely open | Uncertain |
| --- | ---: | ---: | ---: |
| November 20 | 73 | 418 | 9 |
| November 23 | 80 (16%) | 411 (82.2%) | 9 (1.8%) |

## Results added to the public timeline

| First dated public evidence | Research group | Cards | Why the result meets the benchmark |
| --- | --- | --- | --- |
| November 18 | William M. Hoza, academic | TCS-6533, NL versus UL | A logspace-computable family of isolating weights gives the uniform unambiguous simulation for directed reachability. The author's public website commit contains the early proof files. The ECCC manuscript followed on November 20. [First release](https://github.com/williamhoza/personal-website/commit/46c4dfa53c311e6ac1592e8df7c4a36742dc6972) · [Theorem 1.1](https://eccc.weizmann.ac.il/report/2026/323/) |
| November 20 | Cheng Du and Zongqi Wan, academic | TCS-7388, average-case Shellsort | Corollary 1.2 gives one fixed gap list per input length with an expected comparison count of order n log n for a uniform random permutation. The paper credits LLMs for the proof and the university authors for checking it. The date is the arXiv v1 submission date, the benchmark's proxy for preprint publication. [Paper](https://arxiv.org/abs/2611.27671v1) |
| November 23 | Sanjeev Khanna, Aaron Putterman and Junkai Song, academic | TCS-6536, deterministic linear-time minimum spanning tree | Theorem 1.1 gives linear total worst-case time on a uniform comparison machine via Pettie and Ramachandran. Ties use input edge indices. The university researchers describe directing the work and verifying the ideas found using GPT-6.2 Astra. [Paper and date](https://eccc.weizmann.ac.il/report/2026/339/) |
| November 23 | Claude, Anthropic, AI lab | TCS-0005, TCS-6888, TCS-6611, TCS-6890 | Theorem 1.1 gives an unrestricted circuit lower bound for the permanent over the complex numbers. The three consequences for other computational models are spelled out below. [Paper](https://hexagonmath.org/2611.00954v1) · [Lean development](https://github.com/anthropics/formal-math/tree/918c8e2778aee18b0283dc5a33ed39ab3cd63a96/vp-vnp) |

The graph counts resolved benchmark questions. A paper that settles four questions contributes four events on the same date. The dates shown are the documented dates, with the solver group recorded separately for any subsequent modeling.

## Scope of the permanent lower bound

- **VP versus VNP (TCS-0005).** Over the complex numbers the permanent requires superpolynomial general arithmetic circuits, so the answer to the card's existence question is no. Subtraction can use the field constant −1. For an output circuit of s binary operations, counting the inputs it uses costs at most a linear overhead.
- **Arithmetic formulas (TCS-6888).** Every formula computing the permanent is also a circuit computing it. The lower bound continues to hold when gates form a tree.
- **Permanent versus determinant (TCS-6611).** A polynomial-dimensional affine determinant representation of the permanent would give a polynomial-size circuit by computing its affine entries and applying the division-free determinant algorithm. This establishes the exact determinantal lower bound. Appendix Q identifies the stronger border-determinant remark as the numbered statement omitted from the Lean formalization.
- **Noncommutative circuits (TCS-6890).** Use the first m² of n variables, with m the integer part of the square root of n. Multiply one entry from each row in ascending row order and sum over column permutations. A coefficient is one precisely when a word of length m lists the rows in order and contains every column once, a polynomial-time test on the specified unary input. The degree is m. Making the variables commute takes a circuit for this polynomial to a circuit for the ordinary permanent, with the same gates. Along the subsequence n = m² a polynomial bound would contradict Theorem 1.1.

We checked the public statement's circuit operations, constants and characteristic, and the successful verification job for the release. The authors say no human mathematician had checked the entire proof when they released it. This review did not independently replay the Lean development or formalize the three card-specific deductions. [Lean statement](https://github.com/anthropics/formal-math/blob/918c8e2778aee18b0283dc5a33ed39ab3cd63a96/vp-vnp/Statement.lean) · [Verification run](https://github.com/anthropics/formal-math/actions/runs/45266217321)

P versus NP, VP versus VBP, polynomial-size formulas for the determinant, and deterministic numerical approximation of the nonnegative permanent have different targets. Each retains its prior assessment. [Scope of the arithmetic result](https://hexagonmath.org/2611.00954v1)

## Other claims checked

- The proposed quadratic-time algorithm for sorting X + Y drops nonnegative terms in the upper-bound argument for total pointer advances in Theorem 2.11. The linear-programming algorithm with an exponent linear in the dimension depends on coefficient magnitude, and the simplex pivot bound deals with 0/1-polytopes. These papers leave the respective cards open. [Sorting sumsets](https://arxiv.org/abs/2504.16393v1) · [Integer programs](https://arxiv.org/abs/2610.25955v2) · [Simplex pivots](https://arxiv.org/abs/2611.26830v1)
- The randomized distributed MIS lower bound permits a runtime of order log n / log log n, which would meet the card's target. The learning result on mutual information bounds evaluated CMI for a realizable distribution, while the card requires a proper learner for agnostic data and bounds CMI about its output. [Distributed MIS](https://arxiv.org/abs/2610.18215) · [VC learning](https://arxiv.org/abs/2610.10600v3)
- The authors' results for Tseitin contradictions and a classical-oracle separation of QMA and QCMA concern restricted models. The general weak automatability and unrelativized QMA versus QCMA cards remain likely open. The claimed fixed-parameter counting algorithm for k-matchings was withdrawn by its author. [Resolution](https://eccc.weizmann.ac.il/report/2026/332/) · [Quantum separation](https://arxiv.org/abs/2611.26574v1) · [Withdrawal](https://arxiv.org/abs/2604.16308v2)

## Questions for joint review

| Card | Estimate | What would change the assessment |
| --- | ---: | --- |
| TCS-6678, first-order model checking | 65% | Obtain a computable parameter bound from the effective monadic-dependence hypothesis. Footnote 1 permits a noncomputable bound in the general theorem. [Paper](https://arxiv.org/abs/2611.08143) |
| TCS-0940, streaming versus sketching for CSPs | 40% | Derive the basic-LP gap at the required approximation parameters for every sketching-resistant predicate family. [Streaming theorem](https://eccc.weizmann.ac.il/report/2026/054/) |
| TCS-6528, unknot recognition | 25% | Verify that the locally minimal bridge presentation satisfies the conditions needed for recognition, with polynomial cost from an arbitrary diagram. [Revised preprint](https://arxiv.org/abs/2609.06492v2) |
| TCS-6879, near-optimal vertex expanders | 25% | Obtain the additive loss of at most 2 + δ for every sufficiently large degree. [Lossless expander construction](https://arxiv.org/abs/2504.15087) |
| TCS-0008, strongly polynomial LP | 20% | Verify one of the proposed general algorithms for arbitrary rational input. [Awoniyi](https://arxiv.org/abs/2503.12041v10) · [Truffet](https://arxiv.org/abs/2604.06726v4) |
| TCS-4894, parity after shallow quantum preprocessing | 20% | Cover average-input correlation after arbitrary classical AC⁰ postprocessing of all measurements. [Quantum parity theorem](https://github.com/openai/math/blob/main/preprints/Product-projection-localization-and-the-QAC0-parity-lower-bound-September-24-2026/paper.pdf) |
| TCS-6519, depolarizing-channel capacity | 15% | Certify a single curve to absolute error 0.01 throughout the full noise interval. [Capacity bounds](https://arxiv.org/abs/2509.15106) |
| TCS-6539, sparse triangle detection | 15% | Justify triangle coverage and the near-linear worst-case time bound together. The card needs probability 2/3 and permits additional polylogarithmic overhead. [Section 7](https://arxiv.org/abs/2509.03215v1) |
| TCS-6615, finite-group isomorphism | 15% | Validate the unrestricted general-case algorithm for groups given by their Cayley tables. [Candidate manuscript](https://www.preprints.org/manuscript/202510.0113/v4) · [Class-two result](https://arxiv.org/abs/2611.05920) |

## Coverage and interpretation

All 500 published cards received an individual literature search. We reopened the solution references for the 73 previously green results (64 distinct URLs), checked the candidates on the nine disputed cards, and followed up on close matches using the original mathematical statements. The supplement included the ECCC report index, the OpenAI and Anthropic research repositories, 266 Hexagon records dated November 20–23, and 1,996 arXiv records returned for new or revised computer science, mathematics, quantum physics, economic theory and machine learning papers in the overlapping November 19–23 window. A database can only return papers already indexed when searched.

The per-card log records the search expression, number of returned entries, assessment before and after review, and a reference for the retained or revised judgment. The result count is a search trace, with no role in the probability calculation. A likely-open assessment is a judgment about the available public evidence. [Per-card review log](lookups.jsonl) · [Canonical assessments](../../data/solution_assessments.json)
