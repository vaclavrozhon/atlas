# Longstanding community interest in the TCS500 benchmark

Editorial assessment of the public selection on 24 November 2026.

I would move six questions to the reserve and fold five others into existing cards. I would keep 464 as standalone problems and discuss 25 before deciding. That would free eleven places on the first pass. The six are ranked below in the order I would move them.

I weighed how long the precise question was pursued, independent attempts or substantive partial results, and what answering it would change. I read all 500 public cards across 35 areas and checked the closest calls against primary sources. The recommendations are independent of solution status, previous priority rankings and category quotas. A recent paper can be the latest chapter of a decades-old question. For narrower topics the record of direct attempts carries more weight here than the size of the field.

## Six questions I would move to the reserve

1. **Polynomial-time robust spectral estimation.** Readers might reasonably expect the general robust PCA problem. The card asks for an efficient algorithm attaining a particular spectral-error inequality for the unknown clean matrix, even on inputs for which the existing efficient algorithm may return a corruption certificate. [TCS-5087](https://vaclavrozhon.github.io/atlas/index.html#TCS-5087) [COLT 2021, Proposition 27](https://proceedings.mlr.press/v134/awasthi21a/awasthi21a.pdf)

2. **Near-linear approximation of reachability diameter.** This measures the longest finite directed distance. In June 2026 Bals and colleagues explicitly opened its fine-grained algorithmic study. TCS500 then selected one constant-factor, near-linear target from the accuracy–time tradeoff. [TCS-1141](https://vaclavrozhon.github.io/atlas/index.html#TCS-1141) [Bals et al., 2026](https://arxiv.org/abs/2606.08217)

3. **Compact circuit HSS from DDH.** The 2018 paper calls for homomorphic secret sharing for circuits under new assumptions. The card fixes the decisional Diffie–Hellman assumption (DDH), separately shared input bits and compact additive output shares. I would give a slot to the original broader question before this conjunction. [TCS-7456](https://vaclavrozhon.github.io/atlas/index.html#TCS-7456) [Boyle et al., §6](https://sites.cs.ucsb.edu/~tessaro/papers/hss.pdf)

4. **Stochastic resolvability of ω-automata.** The MFCS 2025 authors introduce this model and study which automata admit a finite-memory random resolver. The card asks both residual Büchi and coBüchi decidability questions. There is contemporary interest, including work on a related quantitative model, and little elapsed history for this exact pair. [TCS-5863](https://vaclavrozhon.github.io/atlas/index.html#TCS-5863) [MFCS 2025, §6](https://doi.org/10.4230/LIPIcs.MFCS.2025.57) [CONCUR 2025](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.CONCUR.2025.32)

5. **Valued CSPs over the countable random graph.** After classifying temporal valued CSPs, the authors nominate the random graph as their next test domain. Their 2024 preprint and 2025 publication make a good case for pursuing it. The general classification programme has the stronger claim on a benchmark slot. [TCS-1555](https://vaclavrozhon.github.io/atlas/index.html#TCS-1555) [2024 preprint, §6](https://arxiv.org/html/2409.07285v1) [MFCS 2025, Question 44](https://doi.org/10.4230/LIPIcs.MFCS.2025.24)

6. **Optimal sparsification in terms of chain length.** The new chain-length characterisation already accounts for the necessary size up to logarithmic factors. Removing the overhead is the 2026 conjecture. This is my closest call among the six because a positive answer would also give stronger results for sparsifying linear codes. [TCS-1338](https://vaclavrozhon.github.io/atlas/index.html#TCS-1338) [ICALP 2026, Conjecture 23](https://drops.dagstuhl.de/storage/00lipics/lipics-vol374-icalp2026/html/LIPIcs.ICALP.2026.44/LIPIcs.ICALP.2026.44.html) [Brakensiek and Guruswami, 2024 preprint](https://arxiv.org/abs/2411.03451)

## Five pairs I would count once

Each pair would keep two explicitly labelled statements or milestones. The parent card is the one I would count in the benchmark.

| Research question | Fold into | Reason |
| --- | --- | --- |
| Edit distance · [TCS-7235](https://vaclavrozhon.github.io/atlas/index.html#TCS-7235) | [TCS-7220](https://vaclavrozhon.github.io/atlas/index.html#TCS-7220) | Rubinstein posed a (1+ε)-approximation in truly subquadratic or near-linear time as one question. Keep both running-time thresholds. [Rubinstein, Open Question 2](https://theorydish.blog/2018/07/20/approximating-edit-distance/) |
| Offline bin packing · [TCS-6721](https://vaclavrozhon.github.io/atlas/index.html#TCS-6721) | [TCS-6640](https://vaclavrozhon.github.io/atlas/index.html#TCS-6640) | A polynomial-time algorithm using at most OPT + 1 bins would also satisfy the constant-additive target with C = 1. The converse need not hold. [Williamson, Problem 3](https://www.davidpwilliamson.net/work/talk/approx11/approx11.pdf) |
| Sample compression · [TCS-4792](https://vaclavrozhon.github.io/atlas/index.html#TCS-4792) | [TCS-6541](https://vaclavrozhon.github.io/atlas/index.html#TCS-6541) | Keep the binary compression conjecture as the main entry. Record the newer transfer to arbitrary label sets as a related open question with a distinct success condition. [Attias et al., Open Problem 3.3](https://arxiv.org/html/2410.13012v3) |
| Online regret · [TCS-2336](https://vaclavrozhon.github.io/atlas/index.html#TCS-2336) | [TCS-5031](https://vaclavrozhon.github.io/atlas/index.html#TCS-5031) | Binary and multiclass prediction face the same proposed square-root dependence on dimension and horizon. Record the extra generality of infinite label sets explicitly. [Hanneke et al., COLT 2023](https://proceedings.mlr.press/v195/hanneke23b.html) |
| Dihedral hidden subgroup · [TCS-4811](https://vaclavrozhon.github.io/atlas/index.html#TCS-4811) | [TCS-6521](https://vaclavrozhon.github.io/atlas/index.html#TCS-6521) | Give the explicit optimal measurement its own paragraph under the dihedral algorithm question. It has a substantial literature as one possible route. A different algorithm could bypass that measurement. [Bacon, Childs and van Dam, 2005 preprint](https://arxiv.org/abs/quant-ph/0501044) [Chia and Hallgren, TQC 2016](https://doi.org/10.4230/LIPIcs.TQC.2016.6) |

## Borderline cases

I would keep these 25 in the selection pending discussion. Learning theory is where a second look would make the biggest difference. Among its 25 cards I would move one to reserve, combine two with other cards, and discuss three more.

### The historical question and the benchmark formulation

| Public card | Reason to discuss |
| --- | --- |
| [KRW formula-size conjecture with constant loss](https://vaclavrozhon.github.io/atlas/index.html#TCS-0017) | The constant-loss bound is a strengthening within the Karchmer–Raz–Wigderson composition programme. I would headline the historical conjecture and give this bound a subordinate place. [Wigderson, Conjecture 5.13](https://www.math.ias.edu/files/mathandcomp.pdf) [Karchmer, Raz and Wigderson](https://doi.org/10.1007/BF01206317) |
| [A dichotomy for edge deletion with finitely many forbidden induced subgraphs](https://vaclavrozhon.github.io/atlas/index.html#TCS-7061) | The hereditary edge-modification programme has history. The finite forbidden-list restriction is the benchmark's choice within the survey's wider classification question. [Crespelle et al., §1](https://arxiv.org/abs/2001.06867) |
| [Minimax sample complexity of proper agnostic online reinforcement learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-7447) | The source asks the important general question of when agnostic online RL is learnable. I would restate that question before using this benchmark-specific constant-factor characterisation of finite policy tables. [Jia et al., NeurIPS 2023](https://arxiv.org/abs/2310.06113) |
| [Uniform convergence under Dobrushin dependence](https://vaclavrozhon.github.io/atlas/index.html#TCS-3691) | VC convergence for dependent samples is widely relevant. The displayed rate under the specific total-variation Dobrushin condition is a quantitative reading of the 2019 authors' proposed extension. [Dagan et al., COLT 2019](https://proceedings.mlr.press/v99/dagan19a.html) |
| [Low-noise LPN hardness from Nearest Codeword hardness](https://vaclavrozhon.github.io/atlas/index.html#TCS-6454) | The worst-case basis for low-noise LPN is important and predates 2026. I would lead with that question and identify the square-dimensional, fixed-noise Nearest Codeword implication as the benchmark's chosen version. [Brakerski et al., 2018](https://eccc.weizmann.ac.il/report/2018/056/) [Low-noise reduction, 2026](https://arxiv.org/abs/2606.05834) |
| [Unconditional zero knowledge for gap circuit complexity](https://vaclavrozhon.github.io/atlas/index.html#TCS-4754) | The card picks one MCSP promise-gap branch of a wider zero-knowledge question. The intersection is interesting, but the separate historical case for that branch is thinner. [Ren and Santhanam, STACS 2022, Question 12](https://doi.org/10.4230/LIPIcs.STACS.2022.54) |

### How much independent history the specific model has

| Public card | Reason to discuss |
| --- | --- |
| [A TC⁰/NC¹ dichotomy for visibly pushdown languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-2243) | A full dichotomy would be interesting. The two circuit classes arise as the next question after the 2024 visibly pushdown classification, and the exact dichotomy has a shorter pedigree than that programme. [Göller and Grosshans, §6](https://doi.org/10.4230/LIPIcs.STACS.2024.38) |
| [Universality of unambiguous register automata over ordered integers](https://vaclavrozhon.github.io/atlas/index.html#TCS-0136) | The integer order, constants and guessing specify a genuine decidability boundary. The Dagstuhl question gives it standing, although most of the algorithmic progress cited is for other domains. [Dagstuhl Seminar 21452, §5.9](https://doi.org/10.4230/DagRep.11.10.57) |
| [Univalence, impredicativity and propositional resizing](https://vaclavrozhon.github.io/atlas/index.html#TCS-6112) | Compatibility of the three axioms matters for foundations. The specific combination has less evident independent standing than internal semisimplicial types on [TCS-6569](https://vaclavrozhon.github.io/atlas/index.html#TCS-6569). [Uemura, TYPES 2018](https://doi.org/10.4230/LIPIcs.TYPES.2018.7) |
| [Deciding MSO-definable choice on the infinite binary tree](https://vaclavrozhon.github.io/atlas/index.html#TCS-7418) | Effective recognition of uniformisable tree relations is a meaningful refinement of classical definable choice. The card needs a clearer history of attempts on this decision version. [Rabinovich, MFCS 2022](https://doi.org/10.4230/LIPIcs.MFCS.2022.77) |
| [Nontrivial agnostic membership-query learning of ACC⁰](https://vaclavrozhon.github.io/atlas/index.html#TCS-5434) | The learning-versus-circuits connection has independent importance. This recent card chooses one agnostic membership-query access model and a weak advantage threshold. [Karchmer, ALT 2024](https://proceedings.mlr.press/v237/karchmer24a.html) |
| [Polynomial-time computationally sound verification of #SAT](https://vaclavrozhon.github.io/atlas/index.html#TCS-1138) | Computationally sound verification of exact counting has a strong motivation. The card's specific prover, verifier and adversary time budgets come from a much younger derandomisation question. [Chen and Tell, Open Problem 4.5](https://eccc.weizmann.ac.il/report/2023/094/) |
| [Parity versus AC⁰ with shallow quantum preprocessing](https://vaclavrozhon.github.io/atlas/index.html#TCS-4894) | Parity is canonical, and there is follow-up work. The 2024 hybrid of shallow quantum preprocessing followed by classical AC⁰ has a younger history than the general quantum parity lower-bound programme. [ITCS 2024, Conjecture 3](https://doi.org/10.4230/LIPIcs.ITCS.2024.92) |
| [Dichotomy for finite-domain restricted CSPs](https://vaclavrozhon.github.io/atlas/index.html#TCS-1807) | A universal dichotomy would be valuable, but the exact 2025 restricted-CSP framework with completion-based hardness is young beside the finite and promise CSP classifications. [Guzmán-Pro and Martin, ICALP 2025](https://doi.org/10.4230/LIPIcs.ICALP.2025.158) |

### How much a particular resource bound adds

| Public card | Reason to discuss |
| --- | --- |
| [Linear-size circuits for stable ternary compaction](https://vaclavrozhon.github.io/atlas/index.html#TCS-7243) | Regan posed this exact stable rearrangement in 2007. Its connection to unrestricted circuit lower bounds is strong, while much subsequent compaction work studies a different stability or circuit model. [Regan’s 2007 problem](https://www.openproblemgarden.org/op/linear_size_circuits_for_stable_0_1_2_sorting) [Asharov, Lin and Shi](https://doi.org/10.1137/20M1380983) |
| [Work-efficient parallel approximate flow](https://vaclavrozhon.github.io/atlas/index.html#TCS-4763) | Vertex capacities give a serious obstacle in parallel approximate flow. This is a recent, closely adjacent endpoint to the much broader parallel-flow programme. [Parallel approximate flow, FOCS 2025](https://arxiv.org/abs/2510.20456) |
| [Polylogarithmic-space streaming Euclidean MST estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7376) | Streaming Euclidean MST has a long approximation history. This card chooses a recent one-pass, high-dimensional, polylogarithmic-space target. [Streaming Euclidean MST to a Constant Factor](https://arxiv.org/abs/2212.06546) |
| [Polynomial-time linear convergence for geodesically convex optimization](https://vaclavrozhon.github.io/atlas/index.html#TCS-0722) | Extending Euclidean cutting-plane convergence to curved spaces is appealing. The 2023 question depends on a particular combination of oracle and per-step computation costs. [Criscitiello, Martínez-Rubio and Boumal, COLT 2023](https://proceedings.mlr.press/v195/criscitiello23b.html) |
| [Deterministic near-linear-query approximation schemes for matroid intersection](https://vaclavrozhon.github.io/atlas/index.html#TCS-5330) | Matroid intersection merits representation. Here the contribution would be to combine near-linear independence queries, determinism and arbitrary approximation accuracy after recent oracle results. [WADS 2025](https://doi.org/10.4230/LIPIcs.WADS.2025.50) |
| [Bipartite maximal matching with polynomial-in-degree volume](https://vaclavrozhon.github.io/atlas/index.html#TCS-0519) | Suomela singles out this exact question on a specialist problem list. Its simultaneous promises of bipartiteness, determinism and connected local exploration make it a borderline choice for a cross-field benchmark. [Suomela’s open problems](https://jukkasuomela.fi/open/#volume) |
| [Fast constant-factor fully dynamic edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7387) | The online edit-update model has an independent motivation and should not be merged with static algorithms automatically. This particular recent approximation target does compete for space in a crowded edit-distance family. [Fully dynamic edit distance, 2023](https://arxiv.org/abs/2307.07175) |
| [Linear-query lower bound for sparse binary matrix rank estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7396) | The sparse-matrix rank problem has a precise 2014 workshop formulation. Global rank from local queries is attractive, but I would like another direct historical reference before prioritising the specific linear lower bound. [Bertinoro 2014, Problem 68](https://sublinear.info/index.php?title=Open_Problems%3A68) |
| [Incremental polynomial-time binary-matroid circuit enumeration](https://vaclavrozhon.github.io/atlas/index.html#TCS-7086) | Matroid circuit enumeration has an older literature. The incremental-time plus polynomial working-space conjunction is most interesting as an example within enumeration complexity. [Strozecki, Open Problem 4.3](https://arxiv.org/abs/2309.17042) |
| [Linear-round convergence over stable semirings](https://vaclavrozhon.github.io/atlas/index.html#TCS-0482) | The linear convergence bound for recursive evaluation over stable semirings has reached a specialist seminar. Its history concerns a recent sharpened rate in one evaluation model. [Dagstuhl 25081, §4.2](https://doi.org/10.4230/DagRep.15.2.89) [Polynomial convergence, 2023 preprint](https://arxiv.org/abs/2312.14063) |
| [Weakly negatively regressive sampling of matroid bases](https://vaclavrozhon.github.io/atlas/index.html#TCS-2861) | Qiu and Singla introduced weak negative regression in 2022, but they also identify a gap in the 2017 Peres–Singh–Vishnoi attempt at the stronger negative-association target. That earlier independent effort gives a substantive reason to preserve the underlying rounding problem. [Peres, Singh and Vishnoi, ITCS 2017](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ITCS.2017.50) [Qiu and Singla, §6](https://doi.org/10.4230/LIPIcs.APPROX/RANDOM.2022.44) |

## Where the date on the card is misleading

- **Gray codes for directed spanning trees.** The 2025 source gives Knuth’s volume 4A exercise number for this exact question and traces an earlier attempted argument to 1967. Its authors also tested the directed problem on small graphs. I would keep this card. [TCS-7488](https://vaclavrozhon.github.io/atlas/index.html#TCS-7488) [STACS 2025, Problem 2 and footnote 1](https://drops.dagstuhl.de/storage/00lipics/lipics-vol327-stacs2025/html/LIPIcs.STACS.2025.16/LIPIcs.STACS.2025.16.html)

- **Exact random asymmetric TSP.** Frieze and Sorkin gave an exact subexponential-time algorithm in 2007. Bell and Frieze trace the related polynomial expected-time branch-and-bound ambition to 1971. Their quasipolynomial paper was already on arXiv in 2023. The exact high-probability target belongs in the selection. [TCS-7379](https://vaclavrozhon.github.io/atlas/index.html#TCS-7379) [Frieze and Sorkin, 2007](https://epubs.siam.org/doi/10.1137/S0097539701391518) [Bell and Frieze, §1](https://doi.org/10.1002/rsa.70052) [2023 preprint history](https://arxiv.org/abs/2308.02946)

- **Isomorphism of tree-automatic ordinals.** Huschenbett’s 2015 dissertation proved decidability on a restricted family of order-only presentations. A later team attacked an addition-enriched version. This sequence explains why a seemingly narrow representation problem belongs here. [TCS-7412](https://vaclavrozhon.github.io/atlas/index.html#TCS-7412) [Huschenbett, dissertation, Ch. 3](https://www.db-thueringen.de/servlets/MCRFileNodeServlet/dbt_derivate_00032701/ilm1-2015000505.pdf) [Jain et al.](https://arxiv.org/abs/1810.13153)

## All 500 cards by research area

Each assessment concerns the exact question on the linked public card. “Discuss” keeps the card in place pending an editorial decision. “Combine” refers to the parent card named above.

### Computational complexity

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0001 · P versus NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0001) | Keep | The starting point for efficient verification, reductions and worst-case hardness. |
| [TCS-0015 · Superlinear Boolean circuit lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-0015) | Keep | A superlinear lower bound for an explicit function would break the unrestricted circuit barrier. |
| [TCS-0004 · L versus NL](https://vaclavrozhon.github.io/atlas/index.html#TCS-0004) | Keep | Directed reachability makes the power of nondeterminism in logarithmic space concrete. |
| [TCS-4786 · Minimum Circuit Size Problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-4786) | Keep | Recognising circuit complexity links hardness, learning and cryptography in its own right. |
| [TCS-6530 · P versus PSPACE](https://vaclavrozhon.github.io/atlas/index.html#TCS-6530) | Keep | Comparing feasible time with reusable workspace is a basic resource separation. |
| [TCS-0021 · NP versus P/poly](https://vaclavrozhon.github.io/atlas/index.html#TCS-0021) | Keep | Separate circuits for each length make this a distinct frontier for NP lower bounds. |
| [TCS-6532 · Strictness of the polynomial hierarchy](https://vaclavrozhon.github.io/atlas/index.html#TCS-6532) | Keep | A collapse would identify whole levels of alternation and change the interpretation of many completeness results. |
| [TCS-7524 · NEXP versus coNEXP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7524) | Keep | Closure under complement is a fundamental question for exponential nondeterminism. |
| [TCS-0020 · Polynomial-size circuits for EXP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0020) | Keep | EXP is a natural explicit class against which to seek an unrestricted circuit lower bound. |
| [TCS-6531 · L versus P](https://vaclavrozhon.github.io/atlas/index.html#TCS-6531) | Keep | Captures the memory requirement of polynomial-time computation. |
| [TCS-6535 · Nonuniform TC⁰ versus NC¹](https://vaclavrozhon.github.io/atlas/index.html#TCS-6535) | Keep | Unbounded threshold counting versus logarithmic depth has an extensive circuit-complexity tradition. |
| [TCS-7161 · NEXP versus nonuniform TC⁰](https://vaclavrozhon.github.io/atlas/index.html#TCS-7161) | Keep | Crossing the threshold-gate barrier is a major test for the algorithmic approach to circuit lower bounds. |
| [TCS-0016 · Exponential circuit lower bounds for 3-SAT](https://vaclavrozhon.github.io/atlas/index.html#TCS-0016) | Keep | Exponential hardness for the canonical satisfiability problem merits a quantitative target alongside polynomial lower bounds. |
| [TCS-0017 · KRW formula-size conjecture with constant loss](https://vaclavrozhon.github.io/atlas/index.html#TCS-0017) | Discuss | The constant-loss bound is a strengthening within the Karchmer–Raz–Wigderson composition programme. I would headline the historical conjecture and give this bound a subordinate place. [Wigderson, Conjecture 5.13](https://www.math.ias.edu/files/mathandcomp.pdf) [Karchmer, Raz and Wigderson](https://doi.org/10.1007/BF01206317) |
| [TCS-1056 · Majority outside constant-depth modular circuits](https://vaclavrozhon.github.io/atlas/index.html#TCS-1056) | Keep | Majority is the benchmark for understanding what constant-depth modular gates can count. |
| [TCS-6534 · Berman–Hartmanis conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6534) | Keep | Asks whether all NP-complete languages have the same effective structure. |
| [TCS-6977 · Ruling out quasilinear-time SAT without a space restriction](https://vaclavrozhon.github.io/atlas/index.html#TCS-6977) | Keep | Even this modest-looking time lower bound would cross the unrestricted-memory barrier for SAT. |
| [TCS-7158 · PH versus PSPACE](https://vaclavrozhon.github.io/atlas/index.html#TCS-7158) | Keep | Fixed alternation depth versus full polynomial space has implications across the hierarchy. |
| [TCS-7532 · Containment of PPAD in PLS](https://vaclavrozhon.github.io/atlas/index.html#TCS-7532) | Keep | Relates two organising classes of total search, parity arguments and local optimisation. |
| [TCS-0018 · P versus NP intersect coNP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0018) | Keep | Efficient verification on both sides gives this comparison a role beyond P versus NP. |
| [TCS-4988 · Existence of TFNP-complete problems](https://vaclavrozhon.github.io/atlas/index.html#TCS-4988) | Keep | Completeness would supply a single universal representative for total NP search. |
| [TCS-6533 · NL versus UL](https://vaclavrozhon.github.io/atlas/index.html#TCS-6533) | Keep | An exact test of how much ambiguity buys in small space. |
| [TCS-0019 · Polynomial formulas versus linear circuits](https://vaclavrozhon.github.io/atlas/index.html#TCS-0019) | Keep | Reuse of intermediate values is the central structural difference between circuits and formulas. |
| [TCS-6006 · Is ARRIVAL solvable in polynomial time?](https://vaclavrozhon.github.io/atlas/index.html#TCS-6006) | Keep | A simple switch process attracted algorithmic and total-search work as a candidate for intermediate complexity. |
| [TCS-7243 · Linear-size circuits for stable ternary compaction](https://vaclavrozhon.github.io/atlas/index.html#TCS-7243) | Discuss | Regan posed this exact stable rearrangement in 2007. Its connection to unrestricted circuit lower bounds is strong, while much subsequent compaction work studies a different stability or circuit model. [Regan’s 2007 problem](https://www.openproblemgarden.org/op/linear_size_circuits_for_stable_0_1_2_sorting) [Asharov, Lin and Shi](https://doi.org/10.1137/20M1380983) |

### Algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6537 · Expected linear-time integer sorting for every word length](https://vaclavrozhon.github.io/atlas/index.html#TCS-6537) | Keep | The word-length quantifier is intrinsic to whether word arithmetic permits optimal integer sorting. |
| [TCS-0388 · Sorting X + Y](https://vaclavrozhon.github.io/atlas/index.html#TCS-0388) | Keep | A classic test of whether implicit arithmetic structure beats the comparison bound for explicit lists. |
| [TCS-7380 · Size-bounded approximate multicommodity-flow sparsifiers](https://vaclavrozhon.github.io/atlas/index.html#TCS-7380) | Keep | Terminal flow sparsification asks what every external routing demand can learn about a large network. |
| [TCS-0946 · Hypergraph cut sparsifiers with O(n/ε²) hyperedges](https://vaclavrozhon.github.io/atlas/index.html#TCS-0946) | Keep | The graph analogue and a sequence of hypergraph bounds give the target a natural size scale. |
| [TCS-7350 · Near-linear output-sensitive Subset Sum](https://vaclavrozhon.github.io/atlas/index.html#TCS-7350) | Keep | Output size is the natural yardstick for listing reachable subset sums and has sustained algorithmic interest. |
| [TCS-6510 · Truly subcubic APSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6510) | Keep | The cubic barrier anchors a large family of fine-grained equivalences. |
| [TCS-7233 · Breaking the 2ⁿ barrier for weighted TSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7233) | Keep | Breaking the Held–Karp base is one of the oldest targets for exact exponential algorithms. |
| [TCS-6662 · Optimal deterministic restricted-isometry matrices](https://vaclavrozhon.github.io/atlas/index.html#TCS-6662) | Keep | Explicit optimal restricted-isometry matrices bridge pseudorandom constructions and sparse recovery. |
| [TCS-4790 · Subset Sum below the meet-in-the-middle exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-4790) | Keep | The meet-in-the-middle barrier for Subset Sum has a long algorithmic record. |
| [TCS-5705 · Small Implicit Graph Conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-5705) | Keep | The small hereditary version replaces a failed conjecture, and an ITCS follow-up already tackles this particular replacement. [ICALP 2024](https://doi.org/10.4230/LIPIcs.ICALP.2024.31) [ITCS 2025](https://doi.org/10.4230/LIPIcs.ITCS.2025.21) |
| [TCS-6783 · Four-additive spanners with four-thirds-power size](https://vaclavrozhon.github.io/atlas/index.html#TCS-6783) | Keep | Four units of additive error mark a recognised gap in the spanner tradeoff. |
| [TCS-6785 · Additive-error exponent of linear-size spanners](https://vaclavrozhon.github.io/atlas/index.html#TCS-6785) | Keep | The distance distortion possible with only linearly many edges has generated both construction and lower-bound work. |
| [TCS-1012 · Explicit binary codes with efficient list decoding up to capacity](https://vaclavrozhon.github.io/atlas/index.html#TCS-1012) | Keep | Efficient decoding at list-decoding capacity is a central coding-theoretic target. |
| [TCS-7358 · Optimal polynomial-time approximation ratio for Steiner Tree](https://vaclavrozhon.github.io/atlas/index.html#TCS-7358) | Keep | The approximation threshold for Steiner Tree governs a standard model of network design. |
| [TCS-0809 · Strongly polynomial planar minimum-cost flow](https://vaclavrozhon.github.io/atlas/index.html#TCS-0809) | Keep | Strong polynomiality on planar networks is a meaningful frontier for exact flow optimisation. |
| [TCS-7075 · Complexity of general vertex-connectivity augmentation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7075) | Keep | Minimum vertex-connectivity augmentation is an independently studied basic network-design objective. |
| [TCS-7351 · Linear-time exact inversion counting](https://vaclavrozhon.github.io/atlas/index.html#TCS-7351) | Keep | Counting inversions faster on the word RAM is linked to offline range counting and a family of fine-grained bounds. |
| [TCS-1141 · Near-linear-time approximation of reachability diameter](https://vaclavrozhon.github.io/atlas/index.html#TCS-1141) | Reserve | In June 2026 Bals and colleagues explicitly initiated the fine-grained study of the maximum finite directed distance. The card picks one near-linear, constant-factor point from their wider tradeoff. [Bals et al., 2026](https://arxiv.org/abs/2606.08217) |
| [TCS-1338 · Set-system sparsifiers of size proportional to chain length](https://vaclavrozhon.github.io/atlas/index.html#TCS-1338) | Reserve | The sharp general set-system bound would have real consequences for code and CSP sparsification. The card isolates removal of the logarithmic overhead from a characterisation developed in 2024–26, a thin historical record for this precise target. [ICALP 2026, Conjecture 23](https://drops.dagstuhl.de/storage/00lipics/lipics-vol374-icalp2026/html/LIPIcs.ICALP.2026.44/LIPIcs.ICALP.2026.44.html) [Brakensiek and Guruswami, 2024 preprint](https://arxiv.org/abs/2411.03451) |
| [TCS-3263 · Polynomial-time minimum-total-length disjoint paths for fixed k](https://vaclavrozhon.github.io/atlas/index.html#TCS-3263) | Keep | The fixed-pair disjoint-paths theorem leaves open whether optimising total length changes tractability. |
| [TCS-7061 · A dichotomy for edge deletion with finitely many forbidden induced subgraphs](https://vaclavrozhon.github.io/atlas/index.html#TCS-7061) | Discuss | The hereditary edge-modification programme has history. The finite forbidden-list restriction is the benchmark's choice within the survey's wider classification question. [Crespelle et al., §1](https://arxiv.org/abs/2001.06867) |
| [TCS-6721 · Additive-one approximation for bin packing](https://vaclavrozhon.github.io/atlas/index.html#TCS-6721) | Combine | Move the one-extra-bin target under [TCS-6640](https://vaclavrozhon.github.io/atlas/index.html#TCS-6640). Any algorithm achieving OPT + 1 also achieves a constant additive bound. Keep both thresholds visible in the history. [Williamson, Problem 3](https://www.davidpwilliamson.net/work/talk/approx11/approx11.pdf) |
| [TCS-7222 · Graph isomorphism in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7222) | Keep | Graph isomorphism is a central candidate for intermediate complexity with a long algorithmic record. |
| [TCS-6536 · Deterministic linear-time minimum spanning tree](https://vaclavrozhon.github.io/atlas/index.html#TCS-6536) | Keep | Linear deterministic time would close the classical gap with randomisation for spanning trees. |
| [TCS-0013 · Efficient explicit constant-rate tree codes](https://vaclavrozhon.github.io/atlas/index.html#TCS-0013) | Keep | Efficient tree codes are a foundational construction for interactive communication. |

### Automata and formal languages

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6558 · Černý conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6558) | Keep | Synchronisation has a sharp conjectured extremal bound and generations of work on restricted cases. |
| [TCS-6560 · Sakoda–Sipser problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-6560) | Keep | Two-way finite automata provide a classical succinctness question for nondeterminism. |
| [TCS-6559 · Generalized star-height problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-6559) | Keep | The generalised star-height hierarchy is an old and surprisingly stubborn problem about regular languages. |
| [TCS-0164 · Decidability of equivalence for unambiguous context-free grammars](https://vaclavrozhon.github.io/atlas/index.html#TCS-0164) | Keep | Equivalence under unique parsing is a basic decision frontier for grammars. |
| [TCS-6564 · First-order definability of regular tree languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-6564) | Keep | An effective characterisation of first-order tree languages would extend a cornerstone of algebraic automata theory. |
| [TCS-6561 · Decidability of every level of the dot-depth hierarchy](https://vaclavrozhon.github.io/atlas/index.html#TCS-6561) | Keep | Decidability at every dot-depth level is the historical hierarchy question. |
| [TCS-6563 · Equivalence of deterministic macro tree transducers](https://vaclavrozhon.github.io/atlas/index.html#TCS-6563) | Keep | Equivalence would give a general correctness test for a well-established class of recursive tree transformations. |
| [TCS-6582 · Equivalence of deterministic higher-order recursion schemes](https://vaclavrozhon.github.io/atlas/index.html#TCS-6582) | Keep | Equality of trees generated by higher-order recursion is a standard verification target. |
| [TCS-7261 · Linear-time minimization of deterministic finite automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-7261) | Keep | Linear DFA minimisation is a natural endpoint of a long algorithmic line, with model-specific barriers. |
| [TCS-7431 · Decidability of the nondeterministic tree-automaton index problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-7431) | Keep | The minimum acceptance index is a central expressive measure for tree automata. |
| [TCS-0154 · Separating words problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-0154) | Keep | The minimum automaton distinguishing two words has a long and concrete extremal history. |
| [TCS-0167 · Primitive words and context-freeness](https://vaclavrozhon.github.io/atlas/index.html#TCS-0167) | Keep | Primitive words form a classical, elementary test of the expressive boundary of context-free grammars. |
| [TCS-7406 · Complement closure of conjunctive languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-7406) | Keep | Complement closure tests the expressive completeness of conjunction in grammars. |
| [TCS-7409 · Dense periodic behavior in surjective one-dimensional cellular automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-7409) | Keep | Surjectivity and density of periodic points relate two basic notions in cellular automata dynamics. |
| [TCS-0128 · Exponential complementation lower bounds for unambiguous automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-0128) | Keep | Complementation of unambiguous automata has independent lower-bound work and links to communication complexity. |
| [TCS-2243 · A TC⁰/NC¹ dichotomy for visibly pushdown languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-2243) | Discuss | A full dichotomy would be interesting. The two circuit classes arise as the next question after the 2024 visibly pushdown classification, and the exact dichotomy has a shorter pedigree than that programme. [Göller and Grosshans, §6](https://doi.org/10.4230/LIPIcs.STACS.2024.38) |
| [TCS-5904 · Equivalence of discounted-sum automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-5904) | Keep | Equivalence is a basic verification operation for quantitative automata with discounting. |
| [TCS-7408 · Deciding pattern avoidance over a prescribed alphabet](https://vaclavrozhon.github.io/atlas/index.html#TCS-7408) | Keep | Prescribing the alphabet is an old, substantive distinction in pattern avoidance. |
| [TCS-7410 · Nondeterminism versus determinism with two two-way heads](https://vaclavrozhon.github.io/atlas/index.html#TCS-7410) | Keep | The two-head case tests the basic power of nondeterminism in a classical automaton model. |
| [TCS-5651 · Recognizing good-for-games and good-for-MDP automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-5651) | Keep | History determinism and compatibility with stochastic environments have a substantial recognition literature. |
| [TCS-7412 · Isomorphism of tree-automatic ordinals without addition](https://vaclavrozhon.github.io/atlas/index.html#TCS-7412) | Keep | Huschenbett's dissertation treats an order-only subfamily, and Jain and coauthors later study presentations supplied with addition. Two independent approaches give the original isomorphism problem a history. [Huschenbett, dissertation, Ch. 3](https://www.db-thueringen.de/servlets/MCRFileNodeServlet/dbt_derivate_00032701/ilm1-2015000505.pdf) [Jain et al.](https://arxiv.org/abs/1810.13153) |
| [TCS-0138 · Deterministic separability of nondeterministic timed languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-0138) | Keep | Timed-language separability bears directly on the longstanding determinisation barrier in verification. |
| [TCS-5863 · Decidability of stochastic resolvability for ω-automata](https://vaclavrozhon.github.io/atlas/index.html#TCS-5863) | Reserve | The MFCS 2025 paper introduces the finite-memory stochastic-resolver setting and singles out Büchi and coBüchi recognition. A companion line studies quantitative success probabilities. The older history-determinism programme already has a representative in [TCS-5651](https://vaclavrozhon.github.io/atlas/index.html#TCS-5651). [MFCS 2025, §6](https://doi.org/10.4230/LIPIcs.MFCS.2025.57) [CONCUR 2025](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.CONCUR.2025.32) |
| [TCS-0136 · Universality of unambiguous register automata over ordered integers](https://vaclavrozhon.github.io/atlas/index.html#TCS-0136) | Discuss | The integer order, constants and guessing specify a genuine decidability boundary. The Dagstuhl question gives it standing, although most of the algorithmic progress cited is for other domains. [Dagstuhl Seminar 21452, §5.9](https://doi.org/10.4230/DagRep.11.10.57) |
| [TCS-6641 · Word problem for one-relation monoids](https://vaclavrozhon.github.io/atlas/index.html#TCS-6641) | Keep | A single relation is a celebrated minimal unresolved case of the monoid word problem. |

### Logic, verification and automated reasoning

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-5773 · Skolem problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-5773) | Keep | The Skolem problem has a long joint history in number theory and verification. |
| [TCS-4245 · Parity games in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-4245) | Keep | Polynomial-time parity games is a defining benchmark for algorithmic verification. |
| [TCS-6562 · Word equations with linear length constraints](https://vaclavrozhon.github.io/atlas/index.html#TCS-6562) | Keep | Combining concatenation with length is a longstanding obstruction for string-constraint solvers. |
| [TCS-7195 · A logic capturing polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7195) | Keep | A logic for polynomial time on unordered structures is a founding question of finite model theory. |
| [TCS-6569 · Internal semisimplicial types in ordinary HoTT](https://vaclavrozhon.github.io/atlas/index.html#TCS-6569) | Keep | Internal semisimplicial types are a fundamental obstacle for expressing coherence in ordinary HoTT. |
| [TCS-7230 · Tarski’s exponential function problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-7230) | Keep | Deciding the real exponential field is a classical model-theoretic boundary. |
| [TCS-6565 · Positivity problem for linear recurrences](https://vaclavrozhon.github.io/atlas/index.html#TCS-6565) | Keep | Positivity of recurrences is a long-running sign problem with independent verification applications. |
| [TCS-6567 · Simple stochastic games in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6567) | Keep | Simple stochastic games are a canonical search problem with short certificates on both sides. |
| [TCS-6568 · Mean-payoff games in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6568) | Keep | Mean-payoff games connect graph algorithms, verification and optimisation. |
| [TCS-6678 · FO model checking on hereditary monadically dependent graph classes](https://vaclavrozhon.github.io/atlas/index.html#TCS-6678) | Keep | This would classify an entire regime of structural graph model checking. |
| [TCS-7232 · Asser’s problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-7232) | Keep | Complement closure of first-order spectra is a historical source of complexity-theoretic questions. |
| [TCS-0163 · NP membership of word-equation satisfiability](https://vaclavrozhon.github.io/atlas/index.html#TCS-0163) | Keep | NP membership of word equations is a basic unresolved complexity classification. |
| [TCS-7192 · Decidability of multiplicative-exponential linear logic](https://vaclavrozhon.github.io/atlas/index.html#TCS-7192) | Keep | Decidability for multiplicative-exponential linear logic is central to proof search with resources. |
| [TCS-1992 · Decidability of Presburger arithmetic with primes](https://vaclavrozhon.github.io/atlas/index.html#TCS-1992) | Keep | Adding the primes to additive arithmetic gives a simple decision question with number-theoretic depth. |
| [TCS-6570 · Scott-continuous lambda models with theory λβ](https://vaclavrozhon.github.io/atlas/index.html#TCS-6570) | Keep | Relates what lambda theory can express to the standard denotational semantics of computation. |
| [TCS-6583 · Barendregt–Geuvers–Klop conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6583) | Keep | Connects weak and strong normalisation throughout a broad family of type systems. |
| [TCS-6643 · Decidability of unification in the basic modal logic K](https://vaclavrozhon.github.io/atlas/index.html#TCS-6643) | Keep | Unification is a central operation and the base modal logic is the natural test case. |
| [TCS-6644 · Decidability of termination for one-rule string rewriting](https://vaclavrozhon.github.io/atlas/index.html#TCS-6644) | Keep | One rewriting rule is the sharp syntactic frontier for a classical termination problem. |
| [TCS-7428 · Commutativity of the full probabilistic powerdomain monad](https://vaclavrozhon.github.io/atlas/index.html#TCS-7428) | Keep | Exchanging the order of probabilistic effects is a fundamental semantic issue studied over decades. |
| [TCS-1649 · Decidability of branching-VASS reachability](https://vaclavrozhon.github.io/atlas/index.html#TCS-1649) | Keep | Branching counter reachability connects two substantial traditions, resource logic and Petri nets. |
| [TCS-6112 · Univalence, impredicativity and propositional resizing](https://vaclavrozhon.github.io/atlas/index.html#TCS-6112) | Discuss | Compatibility of the three axioms matters for foundations. The specific combination has less evident independent standing than internal semisimplicial types on [TCS-6569](https://vaclavrozhon.github.io/atlas/index.html#TCS-6569). [Uemura, TYPES 2018](https://doi.org/10.4230/LIPIcs.TYPES.2018.7) |
| [TCS-6359 · Decidability and completeness of concurrent Kleene algebra with parallel iteration](https://vaclavrozhon.github.io/atlas/index.html#TCS-6359) | Keep | Unbounded parallel iteration has motivated dedicated decidability and completeness work on concurrent Kleene algebra. |
| [TCS-7239 · Greedy CDCL without restarts versus resolution](https://vaclavrozhon.github.io/atlas/index.html#TCS-7239) | Keep | The strength of clause learning without restarts matters for both SAT solving and its proof theory. |
| [TCS-7418 · Deciding MSO-definable choice on the infinite binary tree](https://vaclavrozhon.github.io/atlas/index.html#TCS-7418) | Discuss | Effective recognition of uniformisable tree relations is a meaningful refinement of classical definable choice. The card needs a clearer history of attempts on this decision version. [Rabinovich, MFCS 2022](https://doi.org/10.4230/LIPIcs.MFCS.2022.77) |
| [TCS-7432 · Satisfiability with two variables and one transitive relation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7432) | Keep | One transitive relation is a long-studied boundary for two-variable logic. |

### Distributed, parallel and sublinear algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6504 · Perfect matching in NC](https://vaclavrozhon.github.io/atlas/index.html#TCS-6504) | Keep | Removing randomness from parallel perfect matching is a founding parallel-algorithms problem. |
| [TCS-6554 · Distributed Lovász Local Lemma in O(log log n) rounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6554) | Keep | The optimal round complexity of the distributed local lemma organises a family of symmetry-breaking tasks. |
| [TCS-6505 · One-cycle versus two-cycles conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6505) | Keep | The cycle conjecture supports numerous conditional lower bounds for massively parallel computation. |
| [TCS-6557 · Explicit superconstant lower bounds in the congested clique](https://vaclavrozhon.github.io/atlas/index.html#TCS-6557) | Keep | A superconstant lower bound would break the basic unconditional barrier of the congested clique. |
| [TCS-6499 · Sublogarithmic distributed MIS](https://vaclavrozhon.github.io/atlas/index.html#TCS-6499) | Keep | The locality of maximal independent set is an organising question for distributed symmetry breaking. |
| [TCS-6506 · Logarithmic-round deterministic maximal independent set](https://vaclavrozhon.github.io/atlas/index.html#TCS-6506) | Keep | The cost of deterministic symmetry breaking has its own long history and differs from the randomised target. |
| [TCS-7349 · Almost-linear-work parallel exact maximum flow](https://vaclavrozhon.github.io/atlas/index.html#TCS-7349) | Keep | Matching the sequential work for exact parallel flow is the natural endpoint of decades of parallel flow algorithms. |
| [TCS-6555 · Optimal exact single-source shortest paths in CONGEST](https://vaclavrozhon.github.io/atlas/index.html#TCS-6555) | Keep | Optimal distributed exact shortest paths are a standard test of communication bottlenecks. |
| [TCS-6556 · Directed reachability with nearly linear memory and polylogarithmic passes](https://vaclavrozhon.github.io/atlas/index.html#TCS-6556) | Keep | Directed reachability is the basic hard primitive for multipass graph streaming. |
| [TCS-7172 · Depth-first search in NC](https://vaclavrozhon.github.io/atlas/index.html#TCS-7172) | Keep | Parallel DFS asks how much sequential dependence the canonical traversal actually requires. |
| [TCS-7259 · Two-dimensional sandpile prediction in NC](https://vaclavrozhon.github.io/atlas/index.html#TCS-7259) | Keep | The same two-dimensional sandpile prediction question has survived repeated work since the 1990s. |
| [TCS-5127 · Wait-free solvability of graph approximate agreement](https://vaclavrozhon.github.io/atlas/index.html#TCS-5127) | Keep | Graph approximate agreement tests the topology behind wait-free solvability. |
| [TCS-0940 · Lifting CSP sketching resistance to sublinear streaming resistance](https://vaclavrozhon.github.io/atlas/index.html#TCS-0940) | Keep | This lifting would connect classifications for every finite Boolean CSP family across two natural streaming models. |
| [TCS-0984 · Optimal measurements and near-linear decoding for universal ℓ₂/ℓ₁ sparse recovery](https://vaclavrozhon.github.io/atlas/index.html#TCS-0984) | Keep | Optimal measurements with fast decoding is a basic efficiency question in compressed sensing. |
| [TCS-0998 · Fast merging of summaries for symmetric streaming computations](https://vaclavrozhon.github.io/atlas/index.html#TCS-0998) | Keep | Efficient merging would cover all symmetric streaming computations and has a history in distributed summaries. |
| [TCS-3416 · Wait-free exact FIFO queues in Common₂](https://vaclavrozhon.github.io/atlas/index.html#TCS-3416) | Keep | The exact FIFO queue tests the meaning of consensus number for implementing standard shared objects. |
| [TCS-7400 · One-pass approximation scheme for random-order streaming matching](https://vaclavrozhon.github.io/atlas/index.html#TCS-7400) | Keep | Random arrival order and single-pass matching form an established line with a natural optimal-accuracy target. |
| [TCS-0524 · LOCAL coloring below square-root degree dependence](https://vaclavrozhon.github.io/atlas/index.html#TCS-0524) | Keep | The degree cost of local colouring is a longstanding line, and the square-root frontier appears on a specialist problem list. |
| [TCS-0980 · Full random walks with near-linear streaming space](https://vaclavrozhon.github.io/atlas/index.html#TCS-0980) | Keep | A whole random walk in streaming space was already posed in 2009 and pursued through later pass-space bounds. |
| [TCS-2753 · Fault-adaptive Byzantine agreement at optimal resilience](https://vaclavrozhon.github.io/atlas/index.html#TCS-2753) | Keep | Independent work repeatedly targets actual-fault communication alongside optimal Byzantine resilience. |
| [TCS-6080 · Linear-round weighted APSP in CONGEST](https://vaclavrozhon.github.io/atlas/index.html#TCS-6080) | Keep | Exact all-pairs distances are a natural bandwidth benchmark even when the remaining gap is logarithmic. |
| [TCS-0954 · Subquadratic metric TSP cost estimation below factor two](https://vaclavrozhon.github.io/atlas/index.html#TCS-0954) | Keep | Factor two separates the trivial metric bound from structural information about travelling-salesman cost. |
| [TCS-4763 · Work-efficient parallel approximate flow](https://vaclavrozhon.github.io/atlas/index.html#TCS-4763) | Discuss | Vertex capacities give a serious obstacle in parallel approximate flow. This is a recent, closely adjacent endpoint to the much broader parallel-flow programme. [Parallel approximate flow, FOCS 2025](https://arxiv.org/abs/2510.20456) |
| [TCS-7337 · Sharp register lower bound for obstruction-free set agreement](https://vaclavrozhon.github.io/atlas/index.html#TCS-7337) | Keep | The precise register bound addresses a general resource tradeoff in process coordination with matching constructions. |
| [TCS-7376 · Polylogarithmic-space streaming Euclidean MST estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7376) | Discuss | Streaming Euclidean MST has a long approximation history. This card chooses a recent one-pass, high-dimensional, polylogarithmic-space target. [Streaming Euclidean MST to a Constant Factor](https://arxiv.org/abs/2212.06546) |

### Optimization and numerical computation

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0008 · Strongly polynomial linear programming](https://vaclavrozhon.github.io/atlas/index.html#TCS-0008) | Keep | Strongly polynomial linear programming is a defining question of optimisation. |
| [TCS-7314 · Komlós conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7314) | Keep | Komlós discrepancy has a simple universal statement and deep connections to rounding and geometry. |
| [TCS-6585 · Nearly linear-time solution of general sparse linear systems](https://vaclavrozhon.github.io/atlas/index.html#TCS-6585) | Keep | Near-input-linear sparse linear algebra would affect a wide range of algorithms. |
| [TCS-6574 · Exact semidefinite feasibility in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6574) | Keep | Exact semidefinite feasibility exposes a genuine bit-complexity issue for a standard convex primitive. |
| [TCS-7264 · Single-exponential dependence on dimension for integer programming](https://vaclavrozhon.github.io/atlas/index.html#TCS-7264) | Keep | The dimension dependence of integer programming has been repeatedly improved since fixed-dimensional tractability. |
| [TCS-6579 · Crouzeix’s sharp numerical-range inequality](https://vaclavrozhon.github.io/atlas/index.html#TCS-6579) | Keep | A sharp universal bound for matrix functions is a named, influential numerical-range problem. |
| [TCS-6572 · Polynomial-time simplex pivot rule](https://vaclavrozhon.github.io/atlas/index.html#TCS-6572) | Keep | A polynomial simplex rule would settle a central question about a widely used algorithm. |
| [TCS-7227 · Conforti–Cornuéjols conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7227) | Keep | This is a longstanding structural conjecture about integral packing and covering. |
| [TCS-7231 · P-matrix linear complementarity in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7231) | Keep | P-matrix complementarity is a canonical total search problem with an enduring algorithmic gap. |
| [TCS-7438 · Polynomial-time integer programming with bounded subdeterminants](https://vaclavrozhon.github.io/atlas/index.html#TCS-7438) | Keep | This asks how far integer programming tractability extends beyond totally unimodular matrices. |
| [TCS-7439 · Linear bound in the flatness theorem](https://vaclavrozhon.github.io/atlas/index.html#TCS-7439) | Keep | The flatness bound is central to the geometry and algorithms of integer programming. |
| [TCS-0724 · Limited-memory convex optimization](https://vaclavrozhon.github.io/atlas/index.html#TCS-0724) | Keep | Several groups have developed memory-query tradeoffs since the original limited-memory COLT challenge. |
| [TCS-6578 · Smale’s seventh problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-6578) | Keep | Smale's seventh problem connects discrete configurations with complexity in numerical algebra. |
| [TCS-7283 · Superpolynomial semidefinite extension complexity of perfect matching](https://vaclavrozhon.github.io/atlas/index.html#TCS-7283) | Keep | Perfect matching is the canonical test of the power of semidefinite extended formulations. |
| [TCS-7389 · Nearly quadratic oracle complexity for convex-body volume](https://vaclavrozhon.github.io/atlas/index.html#TCS-7389) | Keep | Quadratic oracle cost is a target in a long sequence of algorithms for estimating volume. |
| [TCS-7286 · CLS versus FP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7286) | Keep | The power of continuous local search is independently important in total search complexity. |
| [TCS-0722 · Polynomial-time linear convergence for geodesically convex optimization](https://vaclavrozhon.github.io/atlas/index.html#TCS-0722) | Discuss | Extending Euclidean cutting-plane convergence to curved spaces is appealing. The 2023 question depends on a particular combination of oracle and per-step computation costs. [Criscitiello, Martínez-Rubio and Boumal, COLT 2023](https://proceedings.mlr.press/v195/criscitiello23b.html) |
| [TCS-5330 · Deterministic near-linear-query approximation schemes for matroid intersection](https://vaclavrozhon.github.io/atlas/index.html#TCS-5330) | Discuss | Matroid intersection merits representation. Here the contribution would be to combine near-linear independence queries, determinism and arbitrary approximation accuracy after recent oracle results. [WADS 2025](https://doi.org/10.4230/LIPIcs.WADS.2025.50) |
| [TCS-5407 · Optimal approximation for nonmonotone submodular maximization over a matroid](https://vaclavrozhon.github.io/atlas/index.html#TCS-5407) | Keep | A general optimal ratio would settle an established submodular maximisation frontier. |
| [TCS-6483 · Superlinear randomized query lower bounds for submodular minimization](https://vaclavrozhon.github.io/atlas/index.html#TCS-6483) | Keep | Information lower bounds for submodular minimisation address a basic gap in oracle optimisation. |
| [TCS-7007 · Input-sparsity relative spectral low-rank approximation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7007) | Keep | Spectral-error low-rank approximation in input-sparsity time is a natural target in randomised linear algebra. |
| [TCS-0687 · Gap-entropy conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-0687) | Keep | Gap entropy aims to describe the sample cost of best-arm identification on every instance. |
| [TCS-7298 · Constant-factor entrywise ℓ₁ rank-k approximation with variable k](https://vaclavrozhon.github.io/atlas/index.html#TCS-7298) | Keep | Variable-rank approximation in entrywise absolute loss is an important robustness and tractability boundary. |
| [TCS-0491 · Log-squared query complexity of fixed-dimensional Tarski fixed points](https://vaclavrozhon.github.io/atlas/index.html#TCS-0491) | Keep | Lower-bound and algorithmic work from several groups makes the fixed-dimensional Tarski query problem substantial. |
| [TCS-0673 · First-order convergence to local minimax optima](https://vaclavrozhon.github.io/atlas/index.html#TCS-0673) | Keep | Local minimax optimality is a significant solution concept, with competing first-order approaches following the original question. |

### Geometry, topology and metric spaces

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6523 · Kannan–Lovász–Simonovits conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6523) | Keep | KLS is one of the organising conjectures of convex geometry and log-concave sampling. |
| [TCS-6525 · Gupta–Newman–Rabinovich–Sinclair conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6525) | Keep | Metric embedding into ℓ₁ and the flow-cut gap give this conjecture two independent motivations. |
| [TCS-6528 · Unknot recognition in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6528) | Keep | Efficient unknot recognition is a fundamental algorithmic-topology problem. |
| [TCS-0318 · Planar k-set growth exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-0318) | Keep | Planar k-sets have an extensive extremal and computational geometry history. |
| [TCS-6573 · Polynomial Hirsch conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6573) | Keep | Polytope diameter remains a central issue after the original linear Hirsch bound. |
| [TCS-6529 · Logarithmic ℓ₁ distortion lower bound for planar Earth Mover Distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-6529) | Keep | Planar transport is a canonical hard metric for embedding into ℓ₁. |
| [TCS-6524 · Lang–Plaut problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-6524) | Keep | The Lang–Plaut question tests whether doubling dimension controls Euclidean embeddability inside Hilbert space. |
| [TCS-6526 · Weak ε-net size exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-6526) | Keep | The size of weak epsilon nets is a central geometric transversal problem. |
| [TCS-7242 · Decidability of PL four-sphere recognition](https://vaclavrozhon.github.io/atlas/index.html#TCS-7242) | Keep | The PL four-sphere marks an exceptional dimension for algorithmic manifold recognition. |
| [TCS-7297 · 2^Ω(√log n) lower bound for binary edit distance in ℓ₁](https://vaclavrozhon.github.io/atlas/index.html#TCS-7297) | Keep | Edit-distance distortion has a major history in embedding and sketching even at this precise lower-bound scale. |
| [TCS-0403 · Near-linear-time exact Euclidean minimum spanning trees](https://vaclavrozhon.github.io/atlas/index.html#TCS-0403) | Keep | Exact Euclidean MST is a classical example of the algorithmic value of fixed dimension. |
| [TCS-0406 · Dürer’s conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-0406) | Keep | Unfolding a convex polyhedron along its edges is an old problem actively pursued in discrete geometry. |
| [TCS-0408 · Near-linear-time exact planar Euclidean matching](https://vaclavrozhon.github.io/atlas/index.html#TCS-0408) | Keep | Exact planar perfect matching has a long line of geometric algorithms and an obvious input-size target. |
| [TCS-6199 · Decidability of contractibility for finite two-dimensional complexes](https://vaclavrozhon.github.io/atlas/index.html#TCS-6199) | Keep | Contractibility in dimension two tests a basic algorithmic boundary in topology. |
| [TCS-6527 · Constant-distortion Steiner point removal](https://vaclavrozhon.github.io/atlas/index.html#TCS-6527) | Keep | Steiner point removal is a standard problem about representing terminal geometry in minors. |
| [TCS-7292 · Polynomial-time recognition of the 3-sphere](https://vaclavrozhon.github.io/atlas/index.html#TCS-7292) | Keep | Three-sphere recognition has deep links to both topology and computational complexity. |
| [TCS-0377 · Linear-size universal point sets for planar graphs](https://vaclavrozhon.github.io/atlas/index.html#TCS-0377) | Keep | Universal point sets for planar graphs link a simple drawing question to a decades-long size gap. |
| [TCS-0381 · Flip graph connectivity in three dimensions](https://vaclavrozhon.github.io/atlas/index.html#TCS-0381) | Keep | Connectivity under flips is fundamental to traversing the triangulations of a point set. |
| [TCS-7006 · Optimal input-sparsity subspace embeddings](https://vaclavrozhon.github.io/atlas/index.html#TCS-7006) | Keep | Optimal input-sparsity embeddings form a basic primitive for sketching and numerical algorithms. |
| [TCS-7184 · Klee’s measure running-time exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-7184) | Keep | Klee's measure problem is one of the standard running-time questions in computational geometry. |
| [TCS-7377 · Truly subquadratic exact Euclidean bipartite matching](https://vaclavrozhon.github.io/atlas/index.html#TCS-7377) | Keep | Geometric bipartite assignment has a distinct optimisation structure from unrestricted Euclidean perfect matching. |
| [TCS-0416 · Polygon visibility graph recognition](https://vaclavrozhon.github.io/atlas/index.html#TCS-0416) | Keep | Recovering a polygon from visibility data is a recognised inverse problem in computational geometry. |
| [TCS-0417 · Near-quadratic Voronoi complexity of lines in three dimensions](https://vaclavrozhon.github.io/atlas/index.html#TCS-0417) | Keep | Line Voronoi diagrams in three dimensions form a classical unresolved arrangement bound. |
| [TCS-0970 · Fast Johnson–Lindenstrauss transforms for sparse vectors](https://vaclavrozhon.github.io/atlas/index.html#TCS-0970) | Keep | Sparsity, optimal dimension and transform speed are independently studied dimensions of the Johnson–Lindenstrauss problem. |
| [TCS-0398 · Exact planar Euclidean maximum TSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0398) | Keep | The Euclidean plane is a long-standing missing case for the maximum travelling salesman problem. |

### Learning theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6541 · Linear-size sample compression](https://vaclavrozhon.github.io/atlas/index.html#TCS-6541) | Keep | The sample-compression conjecture asks for a structural explanation of learning from few examples. |
| [TCS-6542 · Learning parity with noise in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6542) | Keep | Learning parity with noise is a canonical challenge at the intersection of coding, learning and cryptography. |
| [TCS-5358 · Polynomial-time distribution-free PAC learning of DNF](https://vaclavrozhon.github.io/atlas/index.html#TCS-5358) | Keep | Efficient distribution-free learning of DNF is one of the original challenges of computational learning theory. |
| [TCS-3391 · Efficient learning of well-separated Gaussian mixtures](https://vaclavrozhon.github.io/atlas/index.html#TCS-3391) | Keep | The separation needed to learn a mixture efficiently has been approached through several distinct techniques. |
| [TCS-5090 · One-way functions from hardness of learning P/poly](https://vaclavrozhon.github.io/atlas/index.html#TCS-5090) | Keep | Deriving one-wayness from intractability of learning general circuits would bridge two major programmes. |
| [TCS-6543 · Learning Boolean juntas from uniform random examples](https://vaclavrozhon.github.io/atlas/index.html#TCS-6543) | Keep | Learning juntas from examples is a standard test of the cost of discovering relevant variables. |
| [TCS-7294 · Learning decision trees from uniform random examples in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7294) | Keep | Decision trees are a canonical representation whose learnability from samples has a long history. |
| [TCS-5443 · Polynomial-time density learning of Gaussian mixtures](https://vaclavrozhon.github.io/atlas/index.html#TCS-5443) | Keep | Density estimation of unrestricted Gaussian mixtures is a classical instance of the statistical-computational gap. |
| [TCS-1573 · NP-hardness of improper learning of P/poly](https://vaclavrozhon.github.io/atlas/index.html#TCS-1573) | Keep | Hardness against improper learning would place limits on learning circuits even with flexibility of representation. |
| [TCS-4592 · Quasipolynomial accuracy exponent for Gaussian agnostic halfspace learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-4592) | Keep | Algorithms, statistical-query lower bounds and cryptographic barriers all bear on the accuracy cost of agnostically learning halfspaces. |
| [TCS-5088 · Fully polynomial learning of halfspace intersections under Gaussian and uniform inputs](https://vaclavrozhon.github.io/atlas/index.html#TCS-5088) | Keep | Learning intersections of halfspaces under simple inputs has a substantial geometric learning literature. |
| [TCS-7293 · Distribution-free improper learning of two unrestricted halfspaces](https://vaclavrozhon.github.io/atlas/index.html#TCS-7293) | Keep | Two halfspaces form a minimal and historically consequential test of distribution-free learning. |
| [TCS-2336 · Square-root multiclass regret from Littlestone dimension](https://vaclavrozhon.github.io/atlas/index.html#TCS-2336) | Combine | Combine with [TCS-5031](https://vaclavrozhon.github.io/atlas/index.html#TCS-5031). Arbitrary labels introduce real difficulties, but the two cards pursue the same square-root regret law. Preserve the distinction between the binary two-sided claim and the multiclass upper bound. [Hanneke et al., COLT 2023](https://proceedings.mlr.press/v195/hanneke23b.html) |
| [TCS-5011 · Algorithmic threshold for the symmetric binary perceptron](https://vaclavrozhon.github.io/atlas/index.html#TCS-5011) | Keep | The binary perceptron provides an important test of algorithmic barriers in random constraint models. |
| [TCS-5031 · Littlestone-dimension regret bounds for unrestricted classes](https://vaclavrozhon.github.io/atlas/index.html#TCS-5031) | Keep | Make this the home for binary and multiclass regret rates as separately labelled targets within one problem family. |
| [TCS-5119 · Sample-optimal Gaussian graphical model learning in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-5119) | Keep | Efficient recovery from an optimal number of samples is a significant boundary in Gaussian graphical model learning. |
| [TCS-5434 · Nontrivial agnostic membership-query learning of ACC⁰](https://vaclavrozhon.github.io/atlas/index.html#TCS-5434) | Discuss | The learning-versus-circuits connection has independent importance. This recent card chooses one agnostic membership-query access model and a weak advantage threshold. [Karchmer, ALT 2024](https://proceedings.mlr.press/v237/karchmer24a.html) |
| [TCS-5847 · Linear conditional-information bounds for VC learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-5847) | Keep | Conditional information as an explanation for VC learnability has prompted several approaches. |
| [TCS-5902 · PAC learning of finite automata under the uniform distribution](https://vaclavrozhon.github.io/atlas/index.html#TCS-5902) | Keep | Learning an automaton from uniformly random examples is an old average-case challenge for automata learning. |
| [TCS-7447 · Minimax sample complexity of proper agnostic online reinforcement learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-7447) | Discuss | The source asks the important general question of when agnostic online RL is learnable. I would restate that question before using this benchmark-specific constant-factor characterisation of finite policy tables. [Jia et al., NeurIPS 2023](https://arxiv.org/abs/2310.06113) |
| [TCS-0664 · Dimension complexity of distribution-independent SQ learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-0664) | Keep | A COLT invited problem followed quickly by independent work on precisely the proposed separation. The representation question is broad enough to earn a place despite its recent date. [Feldman, Kamath and Srebro, COLT 2026](https://proceedings.mlr.press/v336/feldman26a.html) [Patel, 2026](https://arxiv.org/abs/2609.19780) |
| [TCS-2339 · Recursive teaching dimension conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-2339) | Keep | Recursive teaching dimension has a recognised conjecture, partial bounds and follow-up work. |
| [TCS-4792 · Multiclass sample compression from binary compression](https://vaclavrozhon.github.io/atlas/index.html#TCS-4792) | Combine | Place the multiclass transfer under [TCS-6541](https://vaclavrozhon.github.io/atlas/index.html#TCS-6541). The new problem asks whether an arbitrary binary compression guarantee transfers without a label-count penalty. It is a distinct theorem in the same research programme. [Attias et al., Open Problem 3.3](https://arxiv.org/html/2410.13012v3) |
| [TCS-5087 · Polynomial-time robust spectral estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-5087) | Reserve | The card requires the clean-matrix spectral-error guarantee of Proposition 27 of the COLT 2021 paper, for every fixed perturbation norm in the stated range, in polynomial time and without a corruption certificate. This is a follow-up to one particular robust PCA result. [COLT 2021, Proposition 27](https://proceedings.mlr.press/v134/awasthi21a/awasthi21a.pdf) |
| [TCS-3691 · Uniform convergence under Dobrushin dependence](https://vaclavrozhon.github.io/atlas/index.html#TCS-3691) | Discuss | VC convergence for dependent samples is widely relevant. The displayed rate under the specific total-variation Dobrushin condition is a quantitative reading of the 2019 authors' proposed extension. [Dagan et al., COLT 2019](https://proceedings.mlr.press/v99/dagan19a.html) |

### Cryptography and differential privacy

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0022 · One-way functions from P ≠ NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0022) | Keep | The gap between worst-case hardness and cryptographic one-wayness is foundational. |
| [TCS-6545 · Public-key encryption from one-way functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-6545) | Keep | Public-key encryption from the fundamental private-key assumption has a long reduction and separation literature. |
| [TCS-6550 · Circuit obfuscation from polynomial-hard LWE](https://vaclavrozhon.github.io/atlas/index.html#TCS-6550) | Keep | Basing general obfuscation on standard polynomial-hardness assumptions would reorganise cryptographic foundations. |
| [TCS-0465 · Sub-square-root share-size exponents in perfect secret sharing](https://vaclavrozhon.github.io/atlas/index.html#TCS-0465) | Keep | The share-size exponent quantifies a central upper-bound frontier for secret sharing on arbitrary access structures. |
| [TCS-7167 · Existence of one-way functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-7167) | Keep | The very existence of efficiently computable functions that resist inversion is a foundational question. |
| [TCS-7526 · Exponential share-size lower bounds for perfect secret sharing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7526) | Keep | Strong information-theoretic lower bounds for general secret sharing have been pursued for decades. |
| [TCS-7527 · Polylogarithmic communication for two-server private information retrieval](https://vaclavrozhon.github.io/atlas/index.html#TCS-7527) | Keep | Short two-server private retrieval is a central tradeoff between communication and privacy. |
| [TCS-7528 · Sub-two-thirds exponent for random-function inversion](https://vaclavrozhon.github.io/atlas/index.html#TCS-7528) | Keep | The two-thirds exponent comes from a classical time-memory tradeoff in function inversion. |
| [TCS-6549 · Oblivious transfer from public-key encryption](https://vaclavrozhon.github.io/atlas/index.html#TCS-6549) | Keep | The generic relation between public-key encryption and oblivious transfer has implications across secure computation. |
| [TCS-7229 · Key agreement from one-way functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-7229) | Keep | Public agreement from one-wayness is a fundamental minimal-assumption question. |
| [TCS-6547 · Collision-resistant hashing from one-way functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-6547) | Keep | Collision resistance versus one-wayness captures a well-studied boundary in black-box cryptography. |
| [TCS-7277 · Fully homomorphic encryption from public-key encryption](https://vaclavrozhon.github.io/atlas/index.html#TCS-7277) | Keep | Enabling arbitrary encrypted computation from ordinary public-key encryption is a substantial generic implication. |
| [TCS-7236 · Polynomial-time private release of all marginals](https://vaclavrozhon.github.io/atlas/index.html#TCS-7236) | Keep | Releasing marginals efficiently with privacy is a standard test of statistical versus computational privacy. |
| [TCS-6548 · Chosen-ciphertext security from ordinary public-key encryption](https://vaclavrozhon.github.io/atlas/index.html#TCS-6548) | Keep | The cost of upgrading encryption to withstand chosen-ciphertext attacks has an established reductions literature. |
| [TCS-5793 · Pseudorandom functions from worst-case hardness of learning](https://vaclavrozhon.github.io/atlas/index.html#TCS-5793) | Keep | Linking worst-case learning difficulty to pseudorandom functions within the same class bears on a general cryptographic principle. |
| [TCS-6454 · Low-noise LPN hardness from Nearest Codeword hardness](https://vaclavrozhon.github.io/atlas/index.html#TCS-6454) | Discuss | The worst-case basis for low-noise LPN is important and predates 2026. I would lead with that question and identify the square-dimensional, fixed-noise Nearest Codeword implication as the benchmark's chosen version. [Brakerski et al., 2018](https://eccc.weizmann.ac.il/report/2018/056/) [Low-noise reduction, 2026](https://arxiv.org/abs/2606.05834) |
| [TCS-7272 · Noninteractive SZK versus SZK](https://vaclavrozhon.github.io/atlas/index.html#TCS-7272) | Keep | Removing interaction from statistical zero knowledge is an independently important classification question. |
| [TCS-7274 · One-way functions in NC⁰ from one-way functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-7274) | Keep | Locality of one-way functions connects minimal cryptographic assumptions to constant-depth computation. |
| [TCS-7455 · Verifiable random functions from one-way functions alone](https://vaclavrozhon.github.io/atlas/index.html#TCS-7455) | Keep | Verifiability of pseudorandom outputs raises a distinct minimal-assumption question with a long history. |
| [TCS-7460 · Blind signatures from one-way functions alone](https://vaclavrozhon.github.io/atlas/index.html#TCS-7460) | Keep | Blind signatures are a standard primitive, and the single-assumption question identifies their cryptographic cost. |
| [TCS-7225 · PZK versus SZK](https://vaclavrozhon.github.io/atlas/index.html#TCS-7225) | Keep | Perfect versus statistical zero knowledge tests whether approximation changes the power of an entire proof model. |
| [TCS-7456 · Compact general-circuit homomorphic secret sharing from DDH](https://vaclavrozhon.github.io/atlas/index.html#TCS-7456) | Reserve | The foundations paper asks for circuit HSS under new assumptions. The card selects DDH alone, separately shared inputs and compact additive reconstruction. I would recover the broader question before giving this combination a benchmark slot. [Boyle et al., §6](https://sites.cs.ucsb.edu/~tessaro/papers/hss.pdf) |
| [TCS-1138 · Polynomial-time computationally sound verification of #SAT](https://vaclavrozhon.github.io/atlas/index.html#TCS-1138) | Discuss | Computationally sound verification of exact counting has a strong motivation. The card's specific prover, verifier and adversary time budgets come from a much younger derandomisation question. [Chen and Tell, Open Problem 4.5](https://eccc.weizmann.ac.il/report/2023/094/) |
| [TCS-4754 · Unconditional zero knowledge for gap circuit complexity](https://vaclavrozhon.github.io/atlas/index.html#TCS-4754) | Discuss | The card picks one MCSP promise-gap branch of a wider zero-knowledge question. The intersection is interesting, but the separate historical case for that branch is thinner. [Ren and Santhanam, STACS 2022, Question 12](https://doi.org/10.4230/LIPIcs.STACS.2022.54) |
| [TCS-5013 · Sublinear communication for perfectly secure two-party computation](https://vaclavrozhon.github.io/atlas/index.html#TCS-5013) | Keep | Online communication below circuit size with preprocessing would have broad implications for information-theoretic secure computation. |

### Quantum computation and information

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6446 · Quantum PCP conjecture with classical reductions](https://vaclavrozhon.github.io/atlas/index.html#TCS-6446) | Keep | Quantum PCP is an organising conjecture for Hamiltonian complexity and quantum verification. |
| [TCS-0036 · BPP versus BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0036) | Keep | The computational power of quantum algorithms versus classical randomisation is a defining issue for decision problems. |
| [TCS-6516 · Area law for gapped two-dimensional Hamiltonians](https://vaclavrozhon.github.io/atlas/index.html#TCS-6516) | Keep | A two-dimensional area law for gapped systems is central to both physics and Hamiltonian complexity. |
| [TCS-6580 · Information-theoretic classical verification of quantum computation](https://vaclavrozhon.github.io/atlas/index.html#TCS-6580) | Keep | Classical verification of a quantum computation is an established frontier with several resource tradeoffs. |
| [TCS-6518 · NPT bound entanglement](https://vaclavrozhon.github.io/atlas/index.html#TCS-6518) | Keep | Whether negative partial transpose guarantees distillability is a longstanding entanglement question. |
| [TCS-6515 · Asymptotically good quantum locally testable stabilizer codes](https://vaclavrozhon.github.io/atlas/index.html#TCS-6515) | Keep | Good quantum locally testable codes connect fault tolerance, coding and local Hamiltonians. |
| [TCS-6517 · Passive quantum memory in three dimensions](https://vaclavrozhon.github.io/atlas/index.html#TCS-6517) | Keep | Three-dimensional passive quantum memories address a basic physical limit on stable quantum information. |
| [TCS-0037 · NP outside BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0037) | Keep | NP in quantum polynomial time would change what a quantum computer can do for classical search. |
| [TCS-6448 · QMA versus QCMA](https://vaclavrozhon.github.io/atlas/index.html#TCS-6448) | Keep | Quantum versus classical witnesses are a natural and longstanding distinction in verification. |
| [TCS-6519 · Quantum capacity of the qubit depolarizing channel](https://vaclavrozhon.github.io/atlas/index.html#TCS-6519) | Keep | The depolarising channel is a canonical noise model whose capacity anchors quantum coding theory. |
| [TCS-6520 · Computability of quantum channel capacity](https://vaclavrozhon.github.io/atlas/index.html#TCS-6520) | Keep | Computability of capacity asks whether the operational definition of reliable communication can be evaluated at all. |
| [TCS-2229 · QMA versus QMA(2)](https://vaclavrozhon.github.io/atlas/index.html#TCS-2229) | Keep | Independent quantum witnesses have a substantial standalone complexity and entanglement literature. |
| [TCS-4615 · Quantum entropy inequalities beyond strong subadditivity](https://vaclavrozhon.github.io/atlas/index.html#TCS-4615) | Keep | Completeness of universal quantum entropy inequalities concerns the structure of multipartite information. |
| [TCS-5077 · Exponential repetition of two-player entangled games](https://vaclavrozhon.github.io/atlas/index.html#TCS-5077) | Keep | Parallel repetition for entangled players controls amplification throughout quantum protocols. |
| [TCS-6521 · Dihedral hidden subgroup problem in BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6521) | Keep | The dihedral hidden subgroup problem is a central nonabelian algorithmic challenge and the natural home for the measurement subproblem. |
| [TCS-6522 · Graph isomorphism in BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6522) | Keep | Graph isomorphism has long served as a test of the reach of quantum algorithms. |
| [TCS-7308 · Bell nonlocality from finitely many copies of every entangled state](https://vaclavrozhon.github.io/atlas/index.html#TCS-7308) | Keep | Whether every entangled state reveals Bell nonlocality through repeated copies is a wide foundational question. |
| [TCS-0029 · Maximum randomized-versus-quantum gap for total functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-0029) | Keep | The largest quantum speedup for total functions is a general yardstick for the power of queries. |
| [TCS-3709 · Quantum query-to-communication lifting](https://vaclavrozhon.github.io/atlas/index.html#TCS-3709) | Keep | A quantum lifting theorem would transfer a large body of query lower bounds into communication complexity. |
| [TCS-6449 · Quantum versus classical nonuniform advice](https://vaclavrozhon.github.io/atlas/index.html#TCS-6449) | Keep | Quantum versus classical advice asks what information a short reusable description can encode for computation. |
| [TCS-6933 · Classical hardness of approximate Boson Sampling](https://vaclavrozhon.github.io/atlas/index.html#TCS-6933) | Keep | Classical simulation of approximate Boson Sampling underpins a major line of quantum advantage work. |
| [TCS-0027 · Black-box unitary synthesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-0027) | Keep | Black-box unitary synthesis expresses a general obstruction to reducing quantum transformations to state or function problems. |
| [TCS-4811 · Efficient approximation of the optimal dihedral measurement](https://vaclavrozhon.github.io/atlas/index.html#TCS-4811) | Combine | Keep the optimal measurement as a named route under [TCS-6521](https://vaclavrozhon.github.io/atlas/index.html#TCS-6521). Bacon, Childs and van Dam give it a genuine history, but a different dihedral algorithm could settle the parent challenge without implementing this measurement. [Bacon, Childs and van Dam, 2005 preprint](https://arxiv.org/abs/quant-ph/0501044) [Chia and Hallgren, TQC 2016](https://doi.org/10.4230/LIPIcs.TQC.2016.6) |
| [TCS-4927 · A finite quantum gate set with decision power strictly between P and BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-4927) | Keep | Classification of the computational power of finite gate sets is a broad structural quantum question. |
| [TCS-4894 · Parity versus AC⁰ with shallow quantum preprocessing](https://vaclavrozhon.github.io/atlas/index.html#TCS-4894) | Discuss | Parity is canonical, and there is follow-up work. The 2024 hybrid of shallow quantum preprocessing followed by classical AC⁰ has a younger history than the general quantum parity lower-bound programme. [ITCS 2024, Conjecture 3](https://doi.org/10.4230/LIPIcs.ITCS.2024.92) |

### Computability and algorithmic information theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6646 · Martin’s conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6646) | Keep | Martin's conjecture organises the structure of invariant operations on Turing degrees. |
| [TCS-6685 · Busy Beaver BB(6)](https://vaclavrozhon.github.io/atlas/index.html#TCS-6685) | Keep | Six states is a canonical Busy Beaver frontier that has sustained independent collaborative effort. |
| [TCS-6647 · Rigidity of the Turing degrees](https://vaclavrozhon.github.io/atlas/index.html#TCS-6647) | Keep | Rigidity is a founding structural question about relative computability. |
| [TCS-6648 · Kolmogorov–Loveland randomness versus Martin-Löf randomness](https://vaclavrozhon.github.io/atlas/index.html#TCS-6648) | Keep | Whether nonmonotone computable betting captures Martin-Löf randomness is a classic equivalence problem. |
| [TCS-6105 · Computability of the Mandelbrot set](https://vaclavrozhon.github.io/atlas/index.html#TCS-6105) | Keep | Effective approximation of the Mandelbrot set connects a familiar dynamical system with computable analysis. |
| [TCS-6649 · Reversal of Hindman’s theorem to the ω-jump](https://vaclavrozhon.github.io/atlas/index.html#TCS-6649) | Keep | The precise reversal of Hindman's theorem is a substantial challenge in reverse mathematics. |
| [TCS-5010 · Unconditional coding theorem for randomized Kolmogorov complexity](https://vaclavrozhon.github.io/atlas/index.html#TCS-5010) | Keep | The unconditional coding theorem would connect sampling probabilities and short efficient descriptions for all samplers. |
| [TCS-7193 · Mortality of 2×2 integer matrix semigroups](https://vaclavrozhon.github.io/atlas/index.html#TCS-7193) | Keep | Two-by-two matrix mortality is a longstanding sharp dimension boundary for algorithmic decidability. |
| [TCS-7159 · Hartmanis–Stearns conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7159) | Keep | The Hartmanis–Stearns conjecture connects real-time computation with arithmetic structure. |
| [TCS-7256 · Reversible simulation in polynomial time and linear space](https://vaclavrozhon.github.io/atlas/index.html#TCS-7256) | Keep | Simultaneous time and space efficiency for reversible simulation matters across computation models. |

### Proof complexity

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6601 · Superpolynomial Extended Frege lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6601) | Keep | Extended Frege lower bounds form one of the principal benchmarks of propositional proof complexity. |
| [TCS-7162 · Existence of p-optimal proof systems](https://vaclavrozhon.github.io/atlas/index.html#TCS-7162) | Keep | A p-optimal system would change how all efficient proof systems are related. |
| [TCS-6663 · Frege versus Extended Frege](https://vaclavrozhon.github.io/atlas/index.html#TCS-6663) | Keep | Frege versus Extended Frege asks whether reusable definitions can make proofs superpolynomially shorter. |
| [TCS-5332 · Weak automatability of Resolution](https://vaclavrozhon.github.io/atlas/index.html#TCS-5332) | Keep | Weak automatability tests the algorithmic significance of short resolution refutations. |
| [TCS-6602 · Superpolynomial AC⁰\[p\]-Frege lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6602) | Keep | Modular counting adds a fundamental obstacle to the established bounded-depth Frege lower bounds. |
| [TCS-1099 · Separating levels of bounded arithmetic](https://vaclavrozhon.github.io/atlas/index.html#TCS-1099) | Keep | Strictness of bounded arithmetic levels bears on how much induction efficient reasoning requires. |
| [TCS-1253 · Superpolynomial Res(⊕) lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-1253) | Keep | Parity reasoning is a small but consequential extension of resolution with a recognised lower-bound challenge. |
| [TCS-1098 · PV₁ nonprovability of polynomial-time SAT solvers](https://vaclavrozhon.github.io/atlas/index.html#TCS-1098) | Keep | Whether feasible arithmetic can establish a SAT algorithm has an independent bounded-arithmetic history. |
| [TCS-5114 · Lovász–Schrijver simulation of Cutting Planes](https://vaclavrozhon.github.io/atlas/index.html#TCS-5114) | Keep | Comparing cutting planes with Lovász–Schrijver reasoning connects two foundational approaches to integer proof systems. |
| [TCS-6766 · Polynomial resolution length from logarithmic clause space](https://vaclavrozhon.github.io/atlas/index.html#TCS-6766) | Keep | The length-space relationship for resolution is an established proof-complexity question supported by pebbling work. |

### Communication complexity and Boolean function analysis

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6603 · Log-rank conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6603) | Keep | The log-rank conjecture is one of the main structural predictions in communication complexity. |
| [TCS-6604 · Fourier Entropy–Influence conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6604) | Keep | The entropy–influence relation connects two fundamental measures of Boolean functions. |
| [TCS-6581 · Mansour’s conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6581) | Keep | Mansour's conjecture links Fourier concentration of DNF to efficient learning. |
| [TCS-6605 · Aaronson–Ambainis conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6605) | Keep | The Aaronson–Ambainis conjecture links influential variables to classical simulation of quantum queries. |
| [TCS-5326 · Interactive compression with logarithmic input-length overhead](https://vaclavrozhon.github.io/atlas/index.html#TCS-5326) | Keep | Interactive compression asks whether actual information reveals the true communication cost. |
| [TCS-6450 · Polynomial relation between classical and quantum communication](https://vaclavrozhon.github.io/atlas/index.html#TCS-6450) | Keep | Classical versus quantum communication for total functions measures a general form of quantum advantage. |
| [TCS-6664 · Asymptotic Gotsman–Linial conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6664) | Keep | The asymptotic version of Gotsman–Linial asks how degree limits the sensitivity of threshold functions. |
| [TCS-7219 · Aanderaa–Karp–Rosenberg conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7219) | Keep | Evasiveness of monotone graph properties is a classic connection between decision trees and topology. |
| [TCS-5892 · Constant-factor randomized direct sums for total Boolean functions](https://vaclavrozhon.github.io/atlas/index.html#TCS-5892) | Keep | A direct-sum principle for all total functions is a foundational information-cost question. |
| [TCS-6710 · Fixed-player number-on-forehead disjointness exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-6710) | Keep | Disjointness is the standard multi-party test for communication lower bounds in the number-on-forehead model. |

### Fine-grained complexity

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6595 · Strong Exponential Time Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-6595) | Keep | SETH underlies a large network of fine-grained lower bounds. |
| [TCS-0557 · Truly subquadratic algorithms for 3SUM](https://vaclavrozhon.github.io/atlas/index.html#TCS-0557) | Keep | 3SUM has independently anchored algorithm design and conditional lower bounds since the 1990s. |
| [TCS-7523 · Subexponential-time Circuit-SAT](https://vaclavrozhon.github.io/atlas/index.html#TCS-7523) | Keep | General Circuit-SAT is a natural frontier for exact algorithms and their lower-bound consequences. |
| [TCS-6503 · Online matrix–vector multiplication conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6503) | Keep | The online matrix-vector conjecture is a major source of conditional hardness for dynamic problems. |
| [TCS-7179 · Truly subquadratic exact edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7179) | Keep | Exact edit distance anchors the quadratic barrier for sequence comparison. |
| [TCS-6596 · Orthogonal Vectors Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-6596) | Keep | Orthogonal Vectors is a central fine-grained hypothesis connecting numerous search problems. |
| [TCS-6597 · Algebraic k-Clique Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-6597) | Keep | The clique exponent is tied to the power of algebraic methods for subgraph detection. |
| [TCS-6598 · Min-Plus Convolution Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-6598) | Keep | Min-plus convolution captures the quadratic bottleneck in many dynamic programmes. |
| [TCS-6937 · Randomized APSP hypothesis for polynomial integer weights](https://vaclavrozhon.github.io/atlas/index.html#TCS-6937) | Keep | Bounded integer weights on a word RAM sustain a widely used fine-grained hypothesis distinct from real-weight APSP. |
| [TCS-6946 · A fine-grained reduction from integer APSP to 3SUM](https://vaclavrozhon.github.io/atlas/index.html#TCS-6946) | Keep | A reduction between the APSP and 3SUM families would reorganise two major sources of conditional lower bounds. |

### Pseudorandomness and derandomization

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0003 · P versus BPP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0003) | Keep | Whether randomness speeds up general decision computation is foundational. |
| [TCS-0026 · L versus BPL](https://vaclavrozhon.github.io/atlas/index.html#TCS-0026) | Keep | Whether random bits add power to logarithmic space is a classical derandomisation target. |
| [TCS-6600 · Optimal explicit pseudorandom generators for read-once branching programs](https://vaclavrozhon.github.io/atlas/index.html#TCS-6600) | Keep | Optimal generators for branching programs would explain how to remove randomness in bounded space. |
| [TCS-6699 · AM versus NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6699) | Keep | AM versus NP asks whether public-coin verification adds power to ordinary certificates. |
| [TCS-1005 · Unconditional subexponential simulation of BPP](https://vaclavrozhon.github.io/atlas/index.html#TCS-1005) | Keep | Even subexponential deterministic simulation would represent an important unconditional derandomisation. |
| [TCS-5341 · Pseudorandom generators from hitting-set generators](https://vaclavrozhon.github.io/atlas/index.html#TCS-5341) | Keep | The connection between hitting sets and generators is a central distinction in constructing pseudorandomness. |
| [TCS-6879 · Explicit near-optimal vertex expanders](https://vaclavrozhon.github.io/atlas/index.html#TCS-6879) | Keep | Near-optimal explicit vertex expansion is a standard construction problem with coding applications. |
| [TCS-7271 · Two-source extraction at log n plus constant entropy](https://vaclavrozhon.github.io/atlas/index.html#TCS-7271) | Keep | The logarithmic entropy threshold is dictated by the existence frontier in the long-running two-source extractor programme. |
| [TCS-1015 · Seeded extraction with constant total entropy loss](https://vaclavrozhon.github.io/atlas/index.html#TCS-1015) | Keep | Constant total entropy loss is a natural optimality target for general seeded extraction. |
| [TCS-6693 · Subpolynomial-seed pseudorandom generators for AC⁰\[2\]](https://vaclavrozhon.github.io/atlas/index.html#TCS-6693) | Keep | Fooling constant-depth circuits with parity is a recognised limitation of explicit pseudorandom generators. |

### Parameterized complexity and algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6592 · FPT versus W\[1\]](https://vaclavrozhon.github.io/atlas/index.html#TCS-6592) | Keep | FPT versus W[1] is the basic dividing line of parameterised intractability. |
| [TCS-6593 · Exponential Time Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-6593) | Keep | ETH underlies quantitative complexity assumptions throughout algorithms. |
| [TCS-6594 · Set Cover conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6594) | Keep | Exact Set Cover is a benchmark for exponential bases and conditional parameterised lower bounds. |
| [TCS-6731 · Strictness of the W-hierarchy](https://vaclavrozhon.github.io/atlas/index.html#TCS-6731) | Keep | The relationships among W-hierarchy levels organise the classification of parameterised problems. |
| [TCS-6660 · Polynomial kernel for Edge Multiway Cut](https://vaclavrozhon.github.io/atlas/index.html#TCS-6660) | Keep | Edge Multiway Cut is a standard test problem for the limits of polynomial kernelisation. |
| [TCS-6734 · Polynomial compression versus polynomial kernelization](https://vaclavrozhon.github.io/atlas/index.html#TCS-6734) | Keep | Compression versus kernelisation asks whether the output representation has intrinsic power. |
| [TCS-6974 · General Formula-SAT with a fixed exponential saving](https://vaclavrozhon.github.io/atlas/index.html#TCS-6974) | Keep | Satisfiability for general Boolean formulas is a long-standing intermediate frontier between CNF and circuits. |
| [TCS-7035 · Single-exponential Directed Feedback Vertex Set](https://vaclavrozhon.github.io/atlas/index.html#TCS-7035) | Keep | The dependence on solution size for directed cycle deletion has sustained a dedicated parameterised algorithms literature. |
| [TCS-7181 · Exact recognition of bounded clique-width](https://vaclavrozhon.github.io/atlas/index.html#TCS-7181) | Keep | Exact clique-width recognition bears on a major structural parameter for dense graph algorithms. |
| [TCS-6728 · Chromatic number in 2ⁿ time and polynomial space](https://vaclavrozhon.github.io/atlas/index.html#TCS-6728) | Keep | Achieving the classical exponential colouring time in polynomial space is a longstanding time-space challenge. |

### Approximation algorithms and inapproximability

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-7268 · Sliding-scale PCP conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7268) | Keep | Sliding-scale PCP is a central open direction in verification and hardness of approximation. |
| [TCS-0006 · Unique Games Conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-0006) | Keep | Unique Games underlies sharp approximation thresholds across algorithmic problems. |
| [TCS-6587 · Constant-factor approximation for Densest k-Subgraph](https://vaclavrozhon.github.io/atlas/index.html#TCS-6587) | Keep | Constant approximation for Densest k-Subgraph is a central gap in approximation algorithms. |
| [TCS-7160 · Small-Set Expansion Hypothesis](https://vaclavrozhon.github.io/atlas/index.html#TCS-7160) | Keep | Small-set expansion ties graph partitioning to foundational hardness conjectures. |
| [TCS-6588 · Polylogarithmic approximation for Directed Steiner Tree](https://vaclavrozhon.github.io/atlas/index.html#TCS-6588) | Keep | Polylogarithmic approximation for Directed Steiner Tree is a long-running network-design frontier. |
| [TCS-7266 · Constant-factor approximation for uniform Sparsest Cut](https://vaclavrozhon.github.io/atlas/index.html#TCS-7266) | Keep | Uniform Sparsest Cut connects graph algorithms, metric embeddings and multicommodity flow. |
| [TCS-7282 · Vertex Cover approximation below factor two](https://vaclavrozhon.github.io/atlas/index.html#TCS-7282) | Keep | Factor two for Vertex Cover is among the standard approximation barriers. |
| [TCS-7281 · Unconditional NP-hardness at the Goemans–Williamson Max-Cut threshold](https://vaclavrozhon.github.io/atlas/index.html#TCS-7281) | Keep | Unconditional optimality at the SDP threshold for Max-Cut has considerable independent significance. |
| [TCS-7356 · Four-thirds approximation for metric TSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7356) | Keep | The four-thirds target for metric TSP is recognised independently of any one rounding method. |
| [TCS-6590 · Factor-two subtour-LP gap for asymmetric TSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6590) | Keep | The subtour relaxation for asymmetric TSP is a standard test of directed routing integrality gaps. |

### Online algorithms, scheduling and packing

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6575 · Deterministic k-server conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6575) | Keep | The k-server conjecture is foundational to competitive analysis. |
| [TCS-7316 · Matroid secretary conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7316) | Keep | The matroid secretary conjecture generalises the central secretary problem across independence systems. |
| [TCS-6576 · Square-root-dimensional Euclidean convex body chasing](https://vaclavrozhon.github.io/atlas/index.html#TCS-6576) | Keep | The Euclidean dimension dependence is a longstanding benchmark for online convex body chasing. |
| [TCS-6638 · Breaking factor two for unrelated-machine makespan](https://vaclavrozhon.github.io/atlas/index.html#TCS-6638) | Keep | Factor two for unrelated machines is a classical scheduling approximation barrier. |
| [TCS-7317 · Squared-logarithmic randomized k-server competitiveness](https://vaclavrozhon.github.io/atlas/index.html#TCS-7317) | Keep | The square-log target reflects the revised lower-bound landscape of an independently major randomised k-server programme. |
| [TCS-6577 · Near-optimal dimension dependence in bandit convex optimization](https://vaclavrozhon.github.io/atlas/index.html#TCS-6577) | Keep | The dimension cost of bandit feedback is central to online convex optimisation. |
| [TCS-6640 · Constant additive error for one-dimensional bin packing](https://vaclavrozhon.github.io/atlas/index.html#TCS-6640) | Keep | Additive loss in offline bin packing is a classical approximation problem. I would record the one-extra-bin target from [TCS-6721](https://vaclavrozhon.github.io/atlas/index.html#TCS-6721) alongside the constant-loss target. |
| [TCS-7473 · Optimal competitive ratio of online bin packing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7473) | Keep | The optimal online bin-packing ratio measures a decades-long packing barrier. |
| [TCS-7478 · Polynomial-time constant approximation for the General Scheduling Problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-7478) | Keep | The general scheduling objective collects many independently important completion-time problems. |
| [TCS-7479 · Optimal prophet-secretary constant](https://vaclavrozhon.github.io/atlas/index.html#TCS-7479) | Keep | The prophet-secretary constant has generated multiple independent algorithms and impossibility bounds. |

### Average-case analysis

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0012 · Average-case NP hardness from P ≠ NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0012) | Keep | The connection between worst-case and samplable average-case hardness is a founding question of average-case complexity. |
| [TCS-6656 · Planted clique conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6656) | Keep | Planted Clique is a widely used model of the gap between information and computation. |
| [TCS-6657 · Computational threshold for tensor PCA](https://vaclavrozhon.github.io/atlas/index.html#TCS-6657) | Keep | Tensor PCA is a standard inference problem around which multiple algorithmic-threshold methods have developed. |
| [TCS-6684 · Computational Kesten–Stigum threshold](https://vaclavrozhon.github.io/atlas/index.html#TCS-6684) | Keep | The Kesten–Stigum threshold is an organising prediction for efficient recovery in networks. |
| [TCS-7238 · Polynomial-time refutation of random 3-SAT at constant density](https://vaclavrozhon.github.io/atlas/index.html#TCS-7238) | Keep | Sparse random SAT refutation underlies numerous average-case reductions and proof-complexity barriers. |
| [TCS-6658 · Polynomial smoothed complexity of FLIP for Max-Cut](https://vaclavrozhon.github.io/atlas/index.html#TCS-6658) | Keep | FLIP on Max-Cut is a canonical example in the smoothed analysis of local search. |
| [TCS-7378 · Asymptotically optimal algorithms for random three-dimensional assignment](https://vaclavrozhon.github.io/atlas/index.html#TCS-7378) | Keep | Random three-dimensional assignment has a natural optimal-cost target and a history in probabilistic combinatorial optimisation. |
| [TCS-7379 · Polynomial-time exact optimization of random asymmetric TSP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7379) | Keep | Frieze and Sorkin already analysed an exact subexponential-time algorithm in 2007. The 2026 quasipolynomial paper advances a much older polynomial-time ambition. [Frieze and Sorkin, 2007](https://epubs.siam.org/doi/10.1137/S0097539701391518) [Bell and Frieze, §1](https://doi.org/10.1002/rsa.70052) |
| [TCS-7388 · Average-case optimality of standard Shellsort](https://vaclavrozhon.github.io/atlas/index.html#TCS-7388) | Keep | Optimal gaps for standard Shellsort are a classic average-case question for a concrete algorithm. |
| [TCS-7381 · Asymptotic random-order ratio of Best Fit bin packing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7381) | Keep | Random-order Best Fit has its own long competitive-analysis tradition. |

### Sampling, Markov chains and mixing times

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6621 · Rapid mixing of Glauber dynamics with Δ + 2 colours](https://vaclavrozhon.github.io/atlas/index.html#TCS-6621) | Keep | Two colours beyond maximum degree is a natural irreducibility frontier for Glauber dynamics. |
| [TCS-6668 · Polynomial mixing of critical three-dimensional Ising dynamics](https://vaclavrozhon.github.io/atlas/index.html#TCS-6668) | Keep | Critical slowing down in three-dimensional Ising dynamics is a basic question in mathematical physics. |
| [TCS-6622 · Kannan–Tetali–Vempala conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6622) | Keep | The switch chain for degree-constrained graphs is a central sampler with a named mixing conjecture. |
| [TCS-6843 · Cutoff for bounded-degree transitive expanders](https://vaclavrozhon.github.io/atlas/index.html#TCS-6843) | Keep | Cutoff on transitive expanders is a general structural prediction about random walks. |
| [TCS-7480 · Stationary-start cover-time lower bound](https://vaclavrozhon.github.io/atlas/index.html#TCS-7480) | Keep | A sharp universal lower bound for reversible cover time appears in the Aldous–Fill problem tradition. |
| [TCS-7485 · A single hard-core uniqueness threshold on the square lattice](https://vaclavrozhon.github.io/atlas/index.html#TCS-7485) | Keep | A single hard-core transition on the square lattice is fundamental to the equilibrium phase diagram. |
| [TCS-6857 · Polynomial mixing of the self-avoiding-walk pivot chain](https://vaclavrozhon.github.io/atlas/index.html#TCS-6857) | Keep | The pivot algorithm is a longstanding practical sampler whose speed is a recognised theoretical problem. |
| [TCS-2861 · Weakly negatively regressive sampling of matroid bases](https://vaclavrozhon.github.io/atlas/index.html#TCS-2861) | Discuss | Qiu and Singla introduced weak negative regression in 2022, but they also identify a gap in the 2017 Peres–Singh–Vishnoi attempt at the stronger negative-association target. That earlier independent effort gives a substantive reason to preserve the underlying rounding problem. [Peres, Singh and Vishnoi, ITCS 2017](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ITCS.2017.50) [Qiu and Singla, §6](https://doi.org/10.4230/LIPIcs.APPROX/RANDOM.2022.44) |
| [TCS-7404 · Exact uniform spanning-tree sampling in linear time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7404) | Keep | Linear-time uniform spanning-tree sampling is a natural endpoint for a classic exact sampling problem. |
| [TCS-6851 · Deterministic approximation scheme for graph cover times](https://vaclavrozhon.github.io/atlas/index.html#TCS-6851) | Keep | Computing cover times deterministically is a longstanding algorithmic counterpart to random-walk simulation. |

### Counting and enumeration

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6628 · FPRAS for counting perfect matchings](https://vaclavrozhon.github.io/atlas/index.html#TCS-6628) | Keep | Approximate perfect-matching counting in general graphs is the major remaining scope beyond the bipartite permanent. |
| [TCS-6820 · FP versus #P](https://vaclavrozhon.github.io/atlas/index.html#TCS-6820) | Keep | FP versus #P is the fundamental exact counting separation. |
| [TCS-6629 · Deterministic FPTAS for the nonnegative permanent](https://vaclavrozhon.github.io/atlas/index.html#TCS-6629) | Keep | A deterministic FPTAS for the nonnegative permanent is a recognised derandomisation challenge. |
| [TCS-6821 · FP = #P from P = NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6821) | Keep | Decision collapse versus counting collapse asks an independent foundational question about the number of witnesses. |
| [TCS-1004 · Deterministic relative counting for DNF](https://vaclavrozhon.github.io/atlas/index.html#TCS-1004) | Keep | DNF is a canonical problem for comparing deterministic and randomised approximate counting. |
| [TCS-7112 · Output-polynomial hypergraph transversal enumeration](https://vaclavrozhon.github.io/atlas/index.html#TCS-7112) | Keep | Minimal hypergraph transversals are a longstanding hub of output-sensitive enumeration and dualisation. |
| [TCS-7240 · Output-polynomial vertex enumeration](https://vaclavrozhon.github.io/atlas/index.html#TCS-7240) | Keep | Output-polynomial vertex enumeration is a classical problem about converting polyhedral representations. |
| [TCS-7086 · Incremental polynomial-time binary-matroid circuit enumeration](https://vaclavrozhon.github.io/atlas/index.html#TCS-7086) | Discuss | Matroid circuit enumeration has an older literature. The incremental-time plus polynomial working-space conjunction is most interesting as an example within enumeration complexity. [Strozecki, Open Problem 4.3](https://arxiv.org/abs/2309.17042) |
| [TCS-7488 · Edge-exchange Gray codes for directed spanning trees](https://vaclavrozhon.github.io/atlas/index.html#TCS-7488) | Keep | Knuth gives precisely the directed listing problem in exercise 102 of §7.2.1.6 by 2011. The 2025 authors also identify a flawed 1967 attempt and test small instances. [STACS 2025, Problem 2 and footnote 1](https://drops.dagstuhl.de/storage/00lipics/lipics-vol327-stacs2025/html/LIPIcs.STACS.2025.16/LIPIcs.STACS.2025.16.html) |
| [TCS-0805 · Exact counting of linear extensions below base two](https://vaclavrozhon.github.io/atlas/index.html#TCS-0805) | Keep | Exact counting of linear extensions is a standard benchmark for exponential counting algorithms. |

### Structural graph theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6651 · Hadwiger’s conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6651) | Keep | Hadwiger's conjecture is a defining connection between colouring and graph minors. |
| [TCS-6652 · Erdős–Hajnal conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6652) | Keep | Erdős–Hajnal has driven a large literature on structure in hereditary graphs. |
| [TCS-7248 · Tutte’s 5-flow conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7248) | Keep | Tutte's five-flow conjecture is a classical frontier for graph flows and colouring. |
| [TCS-2783 · Erdős girth conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-2783) | Keep | The girth conjecture ties extremal graph density to spanners and other algorithms. |
| [TCS-6653 · Gyárfás–Sumner conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6653) | Keep | Gyárfás–Sumner is central to how induced subgraphs control chromatic number. |
| [TCS-7216 · Vertex reconstruction conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7216) | Keep | Vertex reconstruction is a longstanding question about what the deck determines. |
| [TCS-7218 · List edge-coloring conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7218) | Keep | Edge list colouring is a central conjecture comparing constrained and ordinary colourings. |
| [TCS-7251 · Caccetta–Häggkvist conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7251) | Keep | Caccetta–Häggkvist has long organised work on short directed cycles. |
| [TCS-6683 · Excluded-grid treewidth exponent](https://vaclavrozhon.github.io/atlas/index.html#TCS-6683) | Keep | Quantitative grid minors control the scope of structural and algorithmic graph-minor results. |
| [TCS-7289 · Lovász conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7289) | Keep | Hamiltonian paths in vertex-transitive graphs form a classical conjecture relating symmetry and spanning structure. |

### Graph algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6817 · Directed reachability in polynomial time and polylogarithmic space](https://vaclavrozhon.github.io/atlas/index.html#TCS-6817) | Keep | Simultaneous small space and polynomial time for directed reachability is a classical resource tradeoff. |
| [TCS-5969 · Complexity of planar 3-edge-colorability](https://vaclavrozhon.github.io/atlas/index.html#TCS-5969) | Keep | Planar three-edge-colourability has a long history at the intersection of colouring and complexity. |
| [TCS-0519 · Bipartite maximal matching with polynomial-in-degree volume](https://vaclavrozhon.github.io/atlas/index.html#TCS-0519) | Discuss | Suomela singles out this exact question on a specialist problem list. Its simultaneous promises of bipartiteness, determinism and connected local exploration make it a borderline choice for a cross-field benchmark. [Suomela’s open problems](https://jukkasuomela.fi/open/#volume) |
| [TCS-6538 · Almost-linear-time exact maximum matching in general graphs](https://vaclavrozhon.github.io/atlas/index.html#TCS-6538) | Keep | General nonbipartite matching remains a foundational optimisation primitive beyond flow-based methods. |
| [TCS-7525 · Near-linear-time short cycle decomposition](https://vaclavrozhon.github.io/atlas/index.html#TCS-7525) | Keep | Short cycle decompositions are a reusable primitive with algorithmic consequences and direct follow-up work. |
| [TCS-6511 · Deterministic Exact Matching](https://vaclavrozhon.github.io/atlas/index.html#TCS-6511) | Keep | Exact Matching is a classic example at the boundary of randomised and deterministic graph algorithms. |
| [TCS-7228 · Exact directed maximum flow in O((m+n) polylog n) time](https://vaclavrozhon.github.io/atlas/index.html#TCS-7228) | Keep | Time within polylogarithmic factors of input size is a natural milestone in the long history of maximum flow. |
| [TCS-6539 · Almost-linear triangle detection](https://vaclavrozhon.github.io/atlas/index.html#TCS-6539) | Keep | Triangle detection is the canonical test case for cycle-finding time in sparse graphs. |
| [TCS-7263 · Linear-time directed shortest paths with nonnegative real weights](https://vaclavrozhon.github.io/atlas/index.html#TCS-7263) | Keep | The role of sorting in directed shortest paths with real edge weights is a classical algorithms question. |
| [TCS-7343 · Deterministic almost-linear vertex connectivity](https://vaclavrozhon.github.io/atlas/index.html#TCS-7343) | Keep | Exact vertex connectivity is a standard graph invariant, with derandomisation pursued across multiple algorithms. |

### Data structures

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6498 · Dynamic optimality conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6498) | Keep | Dynamic optimality is a principal organising conjecture for self-adjusting data structures. |
| [TCS-6540 · Superlogarithmic static cell-probe lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6540) | Keep | Breaking the logarithmic static cell-probe frontier is a general data-structure lower-bound challenge. |
| [TCS-6586 · Deterministic linear-time static dictionaries](https://vaclavrozhon.github.io/atlas/index.html#TCS-6586) | Keep | Optimal deterministic dictionary construction is a classical counterpart to perfect hashing. |
| [TCS-7398 · Polynomial lower bounds for adaptive dynamic data structures](https://vaclavrozhon.github.io/atlas/index.html#TCS-7398) | Keep | Polynomial lower bounds for adaptive dynamic data structures would cross a field-wide barrier. |
| [TCS-0949 · Superlinear cell-probe lower bounds for succinct Boolean matrix-vector products](https://vaclavrozhon.github.io/atlas/index.html#TCS-0949) | Keep | Boolean matrix-vector multiplication is an established cell-probe test with separate succinct and systematic results. |
| [TCS-7334 · Strong SetDisjointness conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7334) | Keep | Strong SetDisjointness is widely used to explain conditional space-query tradeoffs. |
| [TCS-0300 · Logarithmic randomized online labeling](https://vaclavrozhon.github.io/atlas/index.html#TCS-0300) | Keep | Randomised file maintenance asks how much movement ordered storage intrinsically requires. |
| [TCS-6508 · Deque conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6508) | Keep | The deque conjecture is a classic test of adaptivity in splay trees. |
| [TCS-7328 · Log-log amortized decrease-key in standard pairing heaps](https://vaclavrozhon.github.io/atlas/index.html#TCS-7328) | Keep | Pairing heaps are a case where the complexity of one specific operation has sustained decades of research. |
| [TCS-7497 · Sorting-bound external-memory breadth-first search](https://vaclavrozhon.github.io/atlas/index.html#TCS-7497) | Keep | Sorting-bound breadth-first search is a longstanding external-memory graph traversal target. |

### Dynamic algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6625 · Deterministic fully dynamic connectivity with polylogarithmic worst-case updates](https://vaclavrozhon.github.io/atlas/index.html#TCS-6625) | Keep | Worst-case deterministic dynamic connectivity is a fundamental measure of update efficiency. |
| [TCS-6627 · Fully dynamic near-optimal matching with polylogarithmic updates](https://vaclavrozhon.github.io/atlas/index.html#TCS-6627) | Keep | Maintaining nearly optimal matchings is a standard benchmark for dynamic graph algorithms. |
| [TCS-0478 · Dynamic APSP with edge-linear updates](https://vaclavrozhon.github.io/atlas/index.html#TCS-0478) | Keep | Dynamic exact all-pairs distances have sustained algorithms, conditional barriers and update-query tradeoff work. |
| [TCS-6626 · Polylogarithmic worst-case updates for exact dynamic minimum spanning forests](https://vaclavrozhon.github.io/atlas/index.html#TCS-6626) | Keep | Worst-case dynamic spanning forests are a central test of dynamic graph optimisation. |
| [TCS-6670 · Polylogarithmic maintenance of the exact global minimum cut](https://vaclavrozhon.github.io/atlas/index.html#TCS-6670) | Keep | Maintaining exact global connectivity strength is a major dynamic graph problem in its own right. |
| [TCS-7339 · Near-linear incremental topological ordering](https://vaclavrozhon.github.io/atlas/index.html#TCS-7339) | Keep | Updating a topological order is a classic incremental graph task with applications beyond cycle detection. |
| [TCS-7437 · Polynomial-time query outside DynFO](https://vaclavrozhon.github.io/atlas/index.html#TCS-7437) | Keep | The expressive limit of first-order update rules is foundational for dynamic descriptive complexity. |
| [TCS-7495 · Worst-case polylogarithmic fully dynamic planarity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7495) | Keep | Efficient fully dynamic planarity builds on a long dynamic embedding and planarity literature. |
| [TCS-7387 · Fast constant-factor fully dynamic edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7387) | Discuss | The online edit-update model has an independent motivation and should not be merged with static algorithms automatically. This particular recent approximation target does compete for space in a crowded edit-distance family. [Fully dynamic edit distance, 2023](https://arxiv.org/abs/2307.07175) |
| [TCS-7326 · Worst-case logarithmic dynamic planar convex hulls](https://vaclavrozhon.github.io/atlas/index.html#TCS-7326) | Keep | Worst-case optimal updates for planar convex hulls are a classic dynamic geometry frontier. |

### String algorithms and computational biology

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6623 · Polynomial-sample worst-case trace reconstruction](https://vaclavrozhon.github.io/atlas/index.html#TCS-6623) | Keep | Worst-case trace reconstruction is a central question in learning from deletions. |
| [TCS-6624 · Constant-factor edit-distance approximation in O(n polylog n) time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6624) | Keep | Constant distortion in near-linear time is a historically distinct objective from arbitrarily accurate edit approximation. |
| [TCS-6513 · Constant-factor approximation of the smallest grammar](https://vaclavrozhon.github.io/atlas/index.html#TCS-6513) | Keep | Approximating the smallest grammar is a basic bridge between algorithmic compression and optimisation. |
| [TCS-7235 · Almost-linear-time (1+ε)-approximation of edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7235) | Combine | Use the almost-linear version as a stronger milestone on [TCS-7220](https://vaclavrozhon.github.io/atlas/index.html#TCS-7220). Rubinstein explicitly put the subquadratic and near-linear possibilities in the same open question in 2018. [Rubinstein, Open Question 2](https://theorydish.blog/2018/07/20/approximating-edit-distance/) |
| [TCS-6669 · Breaking two for sum-of-pairs multiple sequence alignment](https://vaclavrozhon.github.io/atlas/index.html#TCS-6669) | Keep | The factor-two barrier for aligning many sequences is a recognised challenge in computational biology. |
| [TCS-7220 · Truly subquadratic (1+ε)-approximation of edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7220) | Keep | Retain the subquadratic approximation-scheme question as the main entry, with the near-linear endpoint from [TCS-7235](https://vaclavrozhon.github.io/atlas/index.html#TCS-7235). |
| [TCS-7322 · Factor-two approximation for shortest common superstring](https://vaclavrozhon.github.io/atlas/index.html#TCS-7322) | Keep | Factor two for shortest superstring is a classic conjectural threshold. |
| [TCS-7367 · Text-to-pattern Hamming distances below the square-root barrier](https://vaclavrozhon.github.io/atlas/index.html#TCS-7367) | Keep | Computing all alignment mismatch counts is a basic string primitive with a longstanding square-root barrier. |
| [TCS-7374 · Almost-quadratic unweighted tree edit distance](https://vaclavrozhon.github.io/atlas/index.html#TCS-7374) | Keep | The near-quadratic endpoint is recent, but exact tree edit distance has a long research record and links to fine-grained complexity. |
| [TCS-7375 · Fully functional suffix trees in BWT-run-linear total space](https://vaclavrozhon.github.io/atlas/index.html#TCS-7375) | Keep | Space linear in BWT runs is a central measure in repetitive indexing and has prompted diverse compressed suffix-tree approaches. |

### Game theory, social choice and fair division

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0011 · Existence of complete EFX allocations for additive valuations](https://vaclavrozhon.github.io/atlas/index.html#TCS-0011) | Keep | EFX has attracted sustained independent attention as a general fairness concept since its comparatively recent formulation. |
| [TCS-6632 · Constant-factor universally truthful auctions for submodular bidders](https://vaclavrozhon.github.io/atlas/index.html#TCS-6632) | Keep | Truthful combinatorial auctions under submodularity are a canonical strategic welfare problem. |
| [TCS-6674 · Constant-factor truthful-in-expectation scheduling](https://vaclavrozhon.github.io/atlas/index.html#TCS-6674) | Keep | Truthful scheduling is a classic setting for understanding the cost of incentive compatibility. |
| [TCS-7507 · Constant-factor truthful subadditive combinatorial auctions](https://vaclavrozhon.github.io/atlas/index.html#TCS-7507) | Keep | Truthful welfare under subadditive valuations marks a major boundary in algorithmic mechanism design. |
| [TCS-7510 · Black-box conversion to dominant-strategy truthfulness without expected-welfare loss](https://vaclavrozhon.github.io/atlas/index.html#TCS-7510) | Keep | The contributing researcher connects the precise expected-welfare question to BIC, MIDR and worst-case DSIC results from 2009–19. It represents a substantive remaining case. [Lucier’s problem statement](https://github.com/aieconcs/econcs-bench/blob/main/black-box-dsic-mechanism-design/PROBLEM.md) [Gergatsouli, Lucier and Tzamos, 2019](https://arxiv.org/abs/1906.10794) |
| [TCS-0056 · Universal maximin-share approximation for additive goods](https://vaclavrozhon.github.io/atlas/index.html#TCS-0056) | Keep | Maximin shares are an independently studied fairness guarantee with a natural universal threshold. |
| [TCS-6633 · Polynomial query complexity of exact envy-free cake cutting](https://vaclavrozhon.github.io/atlas/index.html#TCS-6633) | Keep | The query complexity of exact envy-free cake cutting is a classical fair division problem. |
| [TCS-7508 · Constant price of stability for undirected network design](https://vaclavrozhon.github.io/atlas/index.html#TCS-7508) | Keep | The price of stability in undirected network design has an established equilibrium selection literature. |
| [TCS-0571 · Pure positional Nash equilibria in reachability games](https://vaclavrozhon.github.io/atlas/index.html#TCS-0571) | Keep | Positional equilibria for simple reachability objectives are a natural test within a long multiplayer games programme. |
| [TCS-6634 · Randomized metric distortion in social choice](https://vaclavrozhon.github.io/atlas/index.html#TCS-6634) | Keep | Optimal randomised distortion asks how much welfare can be inferred from ordinal preferences. |

### Algebraic algorithms

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-7363 · ∃ℝ versus NP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7363) | Keep | The place of real feasibility relative to NP matters throughout computational geometry and exact optimisation. |
| [TCS-0007 · Matrix multiplication exponent two](https://vaclavrozhon.github.io/atlas/index.html#TCS-0007) | Keep | The matrix multiplication exponent is foundational and has many algorithmic consequences. |
| [TCS-7174 · Logarithmic exponent of integer multiplication](https://vaclavrozhon.github.io/atlas/index.html#TCS-7174) | Keep | The exponent for integer multiplication is a long-running frontier in the cost of basic arithmetic. |
| [TCS-7113 · Derandomizing polynomial identity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7113) | Keep | Polynomial identity testing is one of the central explicit problems in derandomisation. |
| [TCS-6614 · Deterministic polynomial-time factorization over finite fields](https://vaclavrozhon.github.io/atlas/index.html#TCS-6614) | Keep | Removing randomness from finite-field factorisation is a classical computer algebra challenge. |
| [TCS-0055 · Sum-of-square-roots problem](https://vaclavrozhon.github.io/atlas/index.html#TCS-0055) | Keep | Comparing sums of square roots is a familiar exact-computation obstruction in geometric algorithms. |
| [TCS-6615 · Polynomial-time finite-group isomorphism in the Cayley-table model](https://vaclavrozhon.github.io/atlas/index.html#TCS-6615) | Keep | Cayley-table group isomorphism remains a classic structural computation problem. |
| [TCS-7223 · Linear-size circuits for integer multiplication](https://vaclavrozhon.github.io/atlas/index.html#TCS-7223) | Keep | Linear-size circuits for multiplication connect integer arithmetic to explicit Boolean circuit lower bounds. |
| [TCS-4949 · Tensor decomposition at Kruskal’s uniqueness threshold](https://vaclavrozhon.github.io/atlas/index.html#TCS-4949) | Keep | Kruskal's uniqueness threshold is a natural boundary for the computational recovery of tensor factors. |
| [TCS-0047 · Exact Kronecker-polytope membership in polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-0047) | Keep | Efficient Kronecker-polytope membership connects representation-theoretic multiplicities to the quantum marginal problem. |

### Algebraic complexity

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0005 · VP versus VNP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0005) | Keep | Valiant's class question is a founding problem of algebraic complexity. |
| [TCS-6888 · Superpolynomial arithmetic formula lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6888) | Keep | Unrestricted arithmetic formula lower bounds are a principal algebraic lower-bound frontier. |
| [TCS-6611 · Permanent versus determinant](https://vaclavrozhon.github.io/atlas/index.html#TCS-6611) | Keep | Projection of the permanent to the determinant is a central concrete problem with its own geometric programme. |
| [TCS-6612 · VP versus VBP over the complex numbers](https://vaclavrozhon.github.io/atlas/index.html#TCS-6612) | Keep | The power of algebraic branching programs relative to full circuits is a fundamental model comparison. |
| [TCS-6613 · Polynomial-size arithmetic formulas for the determinant](https://vaclavrozhon.github.io/atlas/index.html#TCS-6613) | Keep | The determinant is the canonical test of whether formulas can match algebraic branching programs. |
| [TCS-6666 · Shub–Smale τ-conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6666) | Keep | The tau conjecture ties arithmetic circuits to the possible number of integer roots. |
| [TCS-6895 · Explicit three-dimensional tensors of superlinear rank](https://vaclavrozhon.github.io/atlas/index.html#TCS-6895) | Keep | Explicit tensor-rank lower bounds would cross a central barrier for bilinear computation. |
| [TCS-7262 · Strassen’s asymptotic rank conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7262) | Keep | Asymptotic tensor rank is a general law conjectured for bilinear computations, with consequences for matrix multiplication. |
| [TCS-7321 · Pℝ versus NPℝ](https://vaclavrozhon.github.io/atlas/index.html#TCS-7321) | Keep | Real P versus NP is the foundational complexity question of exact computation over the reals. |
| [TCS-6890 · Superpolynomial noncommutative circuit lower bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-6890) | Keep | Noncommutative circuits are an important unrestricted lower-bound frontier beyond formulas. |

### Lattices and computational number theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6551 · Unleveled fully homomorphic encryption from LWE alone](https://vaclavrozhon.github.io/atlas/index.html#TCS-6551) | Keep | Removing the bootstrapping assumption for arbitrary-depth FHE is a central lattice-cryptography goal. |
| [TCS-6571 · Hilbert’s tenth problem over the rationals](https://vaclavrozhon.github.io/atlas/index.html#TCS-6571) | Keep | Hilbert's tenth problem over the rationals is a classical undecidability frontier. |
| [TCS-6617 · Integer factorization in randomized polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6617) | Keep | Classical polynomial-time factoring is a foundational inverse problem in arithmetic. |
| [TCS-6618 · Prime-field discrete logarithms in randomized polynomial time](https://vaclavrozhon.github.io/atlas/index.html#TCS-6618) | Keep | Discrete logarithms in prime fields have a long algorithmic history and clear cryptographic significance. |
| [TCS-6667 · Polynomial-time, polynomial-factor approximation of Euclidean SVP](https://vaclavrozhon.github.io/atlas/index.html#TCS-6667) | Keep | Worst-case polynomial-factor approximation of SVP is fundamental to lattice algorithms and hardness. |
| [TCS-6620 · Vinogradov’s least quadratic nonresidue conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6620) | Keep | Vinogradov's least nonresidue conjecture connects analytic number theory and effective arithmetic. |
| [TCS-7169 · Exact Euclidean SVP in BQP](https://vaclavrozhon.github.io/atlas/index.html#TCS-7169) | Keep | Exact quantum SVP is a natural test of quantum algorithms on worst-case lattice problems. |
| [TCS-7265 · Deterministic polynomial-time construction of a prime of a given bit length](https://vaclavrozhon.github.io/atlas/index.html#TCS-7265) | Keep | Deterministic prime generation is a classic explicit construction problem. |
| [TCS-0651 · Deterministic NP-hardness reductions for Euclidean SVP](https://vaclavrozhon.github.io/atlas/index.html#TCS-0651) | Keep | Deterministic hardness of Euclidean SVP is the subject of a long reductions literature. |
| [TCS-6619 · Exact Euclidean SVP in single-exponential time and polynomial space](https://vaclavrozhon.github.io/atlas/index.html#TCS-6619) | Keep | Time and space for exact SVP pose a recognised tradeoff between enumeration and sieving. |

### Coding and information theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-7454 · Efficient split-state non-malleable codes approaching capacity](https://vaclavrozhon.github.io/atlas/index.html#TCS-7454) | Keep | The capacity of split-state nonmalleable codes is a natural target with independent rate improvements. |
| [TCS-1010 · Optimal asymptotic binary rate–distance tradeoff](https://vaclavrozhon.github.io/atlas/index.html#TCS-1010) | Keep | The binary rate-distance function is a fundamental limit of coding theory. |
| [TCS-6665 · Capacity of the general broadcast channel](https://vaclavrozhon.github.io/atlas/index.html#TCS-6665) | Keep | The general broadcast channel is a defining longstanding network capacity problem. |
| [TCS-6584 · Li–Li conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6584) | Keep | The Li–Li conjecture connects network coding to multicommodity routing. |
| [TCS-7210 · Capacity of the general two-user interference channel](https://vaclavrozhon.github.io/atlas/index.html#TCS-7210) | Keep | The two-user interference channel is one of the fundamental models of network information theory. |
| [TCS-7267 · Binary codes beyond the Gilbert–Varshamov bound](https://vaclavrozhon.github.io/atlas/index.html#TCS-7267) | Keep | Beating Gilbert–Varshamov over the binary alphabet is a classical existence problem. |
| [TCS-1020 · Polynomial-length constant-query locally decodable codes](https://vaclavrozhon.github.io/atlas/index.html#TCS-1020) | Keep | Constant-query local decoding with polynomial length is central to locally decodable codes. |
| [TCS-7215 · Computability of graph Shannon capacity](https://vaclavrozhon.github.io/atlas/index.html#TCS-7215) | Keep | The computability of Shannon capacity asks whether the classic zero-error invariant can be effectively approximated. |
| [TCS-4524 · Positive-rate binary codes against adversarial deletions](https://vaclavrozhon.github.io/atlas/index.html#TCS-4524) | Keep | Positive-rate binary deletion codes address the extremal tolerance of a canonical synchronisation channel. |
| [TCS-4968 · Do nonlinear binary codes have a strictly better asymptotic rate?](https://vaclavrozhon.github.io/atlas/index.html#TCS-4968) | Keep | Whether nonlinear binary codes asymptotically improve on linear ones is a basic structural coding question. |

### Property testing and distribution learning

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6630 · Effective classification of polynomially testable hereditary graph properties](https://vaclavrozhon.github.io/atlas/index.html#TCS-6630) | Keep | Recognising hereditary properties with efficient testers is a broad graph-testing classification. |
| [TCS-1033 · Polynomial testability versus distance estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-1033) | Keep | Testing versus distance estimation asks a general question about the information available from queries. |
| [TCS-1029 · Sharp graph-removal bounds for fixed patterns](https://vaclavrozhon.github.io/atlas/index.html#TCS-1029) | Keep | Removal bounds for fixed patterns are central both to extremal graph theory and to testing. |
| [TCS-0848 · Polynomial-query submodularity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-0848) | Keep | Testing a submodular function is a recognised query problem for a class fundamental to optimisation. |
| [TCS-4376 · Planar graphs from local neighborhoods](https://vaclavrozhon.github.io/atlas/index.html#TCS-4376) | Keep | Local-to-global reconstruction for planar graphs has implications across sublinear graph algorithms. |
| [TCS-7384 · Polynomial-query adaptive tolerant monotonicity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-7384) | Keep | Tolerant monotonicity testing is a well-studied general benchmark for robustness in property testing. |
| [TCS-7385 · Efficient black-box testing of high-dimensional convexity](https://vaclavrozhon.github.io/atlas/index.html#TCS-7385) | Keep | High-dimensional convexity is a basic geometric property with independent query lower-bound work. |
| [TCS-7396 · Linear-query lower bound for sparse binary matrix rank estimation](https://vaclavrozhon.github.io/atlas/index.html#TCS-7396) | Discuss | The sparse-matrix rank problem has a precise 2014 workshop formulation. Global rank from local queries is attractive, but I would like another direct historical reference before prioritising the specific linear lower bound. [Bertinoro 2014, Problem 68](https://sublinear.info/index.php?title=Open_Problems%3A68) |
| [TCS-0672 · Efficient characterization of instance-optimal identity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-0672) | Keep | Instance-optimal identity testing goes back to Valiant and Valiant, and the explicit evaluator addresses the remaining characterisation problem. |
| [TCS-3906 · Linear-in-state-count symmetric Markov-chain identity testing](https://vaclavrozhon.github.io/atlas/index.html#TCS-3906) | Keep | Testing a chain from a single trajectory has direct follow-up work under several access and symmetry assumptions. |

### Constraint satisfaction

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-6635 · Finite-domain promise CSP dichotomy](https://vaclavrozhon.github.io/atlas/index.html#TCS-6635) | Keep | A dichotomy for promise CSPs would classify an entire established domain of approximation and algebra. |
| [TCS-6637 · Constant-colour polynomial-time colouring of 3-colourable graphs](https://vaclavrozhon.github.io/atlas/index.html#TCS-6637) | Keep | Colouring a 3-colourable graph with finitely many colours is a classical promise problem. |
| [TCS-6636 · Bodirsky–Pinsker conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-6636) | Keep | The Bodirsky–Pinsker conjecture is a principal organising conjecture for infinite-domain CSPs. |
| [TCS-6675 · Search-to-decision equivalence for finite promise CSPs](https://vaclavrozhon.github.io/atlas/index.html#TCS-6675) | Keep | Promise search versus decision is a general consequence relevant across the whole finite-template theory. |
| [TCS-1807 · Dichotomy for finite-domain restricted CSPs](https://vaclavrozhon.github.io/atlas/index.html#TCS-1807) | Discuss | A universal dichotomy would be valuable, but the exact 2025 restricted-CSP framework with completion-based hardness is young beside the finite and promise CSP classifications. [Guzmán-Pro and Martin, ICALP 2025](https://doi.org/10.4230/LIPIcs.ICALP.2025.158) |
| [TCS-6748 · Boolean decision-Holant dichotomy](https://vaclavrozhon.github.io/atlas/index.html#TCS-6748) | Keep | Boolean decision Holant is an established dichotomy frontier under the degree-two incidence restriction. |
| [TCS-7116 · Universal representation of NP by ω-categorical CSPs](https://vaclavrozhon.github.io/atlas/index.html#TCS-7116) | Keep | Universality of omega-categorical CSPs would describe the reach of a major algebraic framework across NP. |
| [TCS-1555 · VCSP tractability over the countable random graph](https://vaclavrozhon.github.io/atlas/index.html#TCS-1555) | Reserve | The authors already proposed this symmetry class as the next test after temporal valued CSPs in their 2024 preprint. Their 2025 paper makes explicit how it would verify one instance of a broader classification conjecture. [2024 preprint, §6](https://arxiv.org/html/2409.07285v1) [MFCS 2025, Question 44](https://doi.org/10.4230/LIPIcs.MFCS.2025.24) |
| [TCS-0441 · Characterizing CSP languages with linear non-redundancy](https://vaclavrozhon.github.io/atlas/index.html#TCS-0441) | Keep | Linear constraint redundancy has attracted workshop discussion and progress on a general classification. |
| [TCS-3678 · Polynomial-time tractability testing for core crisp CSP languages](https://vaclavrozhon.github.io/atlas/index.html#TCS-3678) | Keep | Recognising CSP tractability from a template is the natural algorithmic metaproblem for the finite-domain dichotomy. |

### Database theory

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-0492 · Conjunctive-query containment under bag semantics](https://vaclavrozhon.github.io/atlas/index.html#TCS-0492) | Keep | Bag containment is a long-standing practical and theoretical boundary in query optimisation. |
| [TCS-6645 · Constant-delay conjunctive-query classification](https://vaclavrozhon.github.io/atlas/index.html#TCS-6645) | Keep | A constant-delay classification would organise a central part of answer enumeration for database queries. |
| [TCS-7512 · Dichotomy for consistent query answering under primary keys](https://vaclavrozhon.github.io/atlas/index.html#TCS-7512) | Keep | Consistent answers under primary keys have a long-standing dichotomy programme driven by data repair. |
| [TCS-7513 · Dichotomy for deletion resilience of relational queries](https://vaclavrozhon.github.io/atlas/index.html#TCS-7513) | Keep | Deletion resilience is a broad classification problem in query causality and database updates. |
| [TCS-6680 · Decidability of conjunctive-query entailment in SROIQ](https://vaclavrozhon.github.io/atlas/index.html#TCS-6680) | Keep | Conjunctive-query entailment for an expressive standard description logic is a longstanding decidability boundary. |
| [TCS-0488 · Computability of entropic query-size bounds](https://vaclavrozhon.github.io/atlas/index.html#TCS-0488) | Keep | Entropic query-size bounds link effective estimation in databases to information inequalities. |
| [TCS-0494 · BDD/FC conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-0494) | Keep | Bounded derivation depth versus finite controllability is a recognised named conjecture for existential rules. |
| [TCS-0482 · Linear-round convergence over stable semirings](https://vaclavrozhon.github.io/atlas/index.html#TCS-0482) | Discuss | The linear convergence bound for recursive evaluation over stable semirings has reached a specialist seminar. Its history concerns a recent sharpened rate in one evaluation model. [Dagstuhl 25081, §4.2](https://doi.org/10.4230/DagRep.15.2.89) [Polynomial convergence, 2023 preprint](https://arxiv.org/abs/2312.14063) |
| [TCS-0505 · Uniform reliability of homomorphism-closed queries](https://vaclavrozhon.github.io/atlas/index.html#TCS-0505) | Keep | Uniform reliability generalises an established family of probability-evaluation dichotomies. |
| [TCS-6380 · Fractional-edge-cover load for general-message parallel joins](https://vaclavrozhon.github.io/atlas/index.html#TCS-6380) | Keep | The fractional-edge-cover target extends a broad line of upper and lower bounds for parallel joins. |

### Miscellaneous

| Public card | Recommendation | Reason |
| --- | --- | --- |
| [TCS-7290 · Sunflower conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7290) | Keep | The sunflower conjecture has a long combinatorial history and independent applications across TCS. |
| [TCS-7177 · 1/3–2/3 conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7177) | Keep | The one-third–two-thirds conjecture connects extremal partial orders to sorting with partial information. |
| [TCS-7534 · Exponential growth base of the diagonal Ramsey numbers](https://vaclavrozhon.github.io/atlas/index.html#TCS-7534) | Keep | The exponential base of diagonal Ramsey growth is a central longstanding quantitative Ramsey question. |
| [TCS-7514 · Frankl's union-closed sets conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7514) | Keep | Frankl's union-closed sets conjecture is an elementary extremal problem with broad and continuing attention. |
| [TCS-7515 · Hadamard matrices of every order divisible by four](https://vaclavrozhon.github.io/atlas/index.html#TCS-7515) | Keep | The Hadamard conjecture is a classic existence problem for designs and codes. |
| [TCS-7520 · Rota's basis conjecture for matroids](https://vaclavrozhon.github.io/atlas/index.html#TCS-7520) | Keep | Rota's basis conjecture is central to exchange structure in matroids. |
| [TCS-7516 · Asymptotic exponent of the largest cap set](https://vaclavrozhon.github.io/atlas/index.html#TCS-7516) | Keep | The exponential rate for cap sets remains an independently studied target of the polynomial method. |
| [TCS-7521 · Feige's small-deviation conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7521) | Keep | Feige's small-deviation conjecture has concrete algorithmic motivations and sustained probabilistic work. |
| [TCS-7518 · Nivat's conjecture on rectangular pattern complexity](https://vaclavrozhon.github.io/atlas/index.html#TCS-7518) | Keep | Nivat's conjecture is a classic multidimensional counterpart of the complexity-periodicity theorem for words. |
| [TCS-7517 · Lonely runner conjecture](https://vaclavrozhon.github.io/atlas/index.html#TCS-7517) | Keep | Lonely Runner has a long independent literature spanning number theory, geometry and graph colouring. |
