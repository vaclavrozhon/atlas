# AI lab and researcher first solutions by TCS500 area

The November 28, 2026 revision records 94 public solutions across 500 problems. Researchers led all three first solutions in learning theory and cryptography and differential privacy. Adding property testing and distribution learning, then optimization and numerical computation, gives 11 public solutions across 85 problems. Labs led 2 of those 11 and 47 of 83 elsewhere. [Four-area rank test](#four-area-rank-test) · [Frozen benchmark snapshot](https://raw.githubusercontent.com/vaclavrozhon/atlas/e323427b4e75f78a1bcf7dea9087693221585b0f/catalog.json) · [Analysis before the selection revision](https://github.com/vaclavrozhon/atlas/blob/027fcfd21abe0c00cb03e7e2bfa4958552eeaded/editorial/solver-attribution-2026-11-28/README.md)

| Areas | Cards | First public solutions | Lab-led | Researcher-led | Lab share of solutions |
| --- | ---: | ---: | ---: | ---: | ---: |
| Learning theory | 25 | 2 (8.0%) | 0 | 2 | 0/2 (0.0%) |
| Cryptography and differential privacy | 25 | 1 (4.0%) | 0 | 1 | 0/1 (0.0%) |
| Both areas | 50 | 3 (6.0%) | 0 | 3 | 0/3 (0.0%) |
| Other 33 areas | 450 | 91 (20.2%) | 49 | 42 | 49/91 (53.8%) |
| Other eight areas with 25 cards each | 200 | 39 (19.5%) | 17 | 22 | 17/39 (43.6%) |
| Property testing and distribution learning | 10 | 2 (20.0%) | 0 | 2 | 0/2 (0.0%) |
| All three areas | 60 | 5 (8.3%) | 0 | 5 | 0/5 (0.0%) |
| Other 32 areas | 440 | 89 (20.2%) | 49 | 40 | 49/89 (55.1%) |
| Optimization and numerical computation | 25 | 6 (24.0%) | 2 | 4 | 2/6 (33.3%) |
| All four areas | 85 | 11 (12.9%) | 2 | 9 | 2/11 (18.2%) |
| Other 31 areas | 415 | 83 (20.0%) | 47 | 36 | 47/83 (56.6%) |
| All areas | 500 | 94 (18.8%) | 49 | 45 | 49/94 (52.1%) |

The unit is a selected problem with a first public solution assessed above the 90% confidence threshold. Attribution follows who directed the research. A researcher-led result can involve extensive AI assistance or researchers at an industrial institution. All four uncertain cards fall outside the two focus areas and enter the denominator for the overall solution rate. The analysis uses observed public dates.

## Exact comparisons

- **Lab share among solved problems.** The one-sided Fisher exact test compares 0 lab-led and 3 researcher-led problems with 49 lab-led and 42 researcher-led problems elsewhere. Under exchangeability the chance of drawing three researcher-led solutions is `C(45,3) / C(94,3) = 0.1059`.
- **Solution rate among all problems.** The two areas have 3/50 public solutions (6.0%) and the other areas have 91/450 (20.2%). The one-sided Fisher exact test for a lower solution rate gives `p = 0.00719`. Researcher-led solutions account for 6.0% of all cards in the two areas and 9.3% elsewhere. The corresponding lab-led rates are 0.0% and 10.9%.
- **Lab share among distinct cited works.** Several papers settle multiple cards in the other areas. Counting each work once gives 0/3 lab-led works here and 35/77 elsewhere (45.5%). The one-sided Fisher test gives `p = 0.1727`. Each arXiv or Hexagon identifier counts once, as does each OpenAI preprint folder. Other works use the linked document. No work occurs in both groups.
- **Pairs of equally large areas.** Three of the ten 25-card areas have at least one public solution and zero lab firsts. These are the two focus areas and Distributed, parallel and sublinear algorithms. Three of the 45 possible area pairs have zero lab firsts (6.7%).

TCS500 measures public solutions of the chosen statements. Differences in problem selection, attempted problems and partial results affect these comparisons. The revision moved Patel’s post-cutoff SQ question and the binary special case of multiclass online regret to the reserve. The two incoming problems, sequential calibration and sparse-halfspace SQ dimension, are assessed as likely open. [November 28 selection notes](../solution-review-2026-11-28.md)

For example, Google’s Cogentic team publicly proved a near-quadratic bound for sample compression of general VC classes. TCS-6541 asks for a linear bound. The optimal pure-DP continual-counting rate also has two public proofs. Its card, TCS-6673, is outside the selected 500. [Sample compression](https://arxiv.org/html/2611.25011v1) · [Harrison and Leeman](https://arxiv.org/abs/2609.17650v1) · [Bairaktari, Dahl and Larsen, revision 3](https://arxiv.org/abs/2607.00876v3)

## Adding property testing and distribution learning

This exploratory comparison adds the benchmark’s full 10-problem category. Both additional solutions concern property testing. One bounds the cost of estimating how far a dense graph is from having a property. The other rules out a polynomial-query tester for submodularity. The category also has seven likely open problems and one uncertain problem. [Area and problem statements](https://vaclavrozhon.github.io/atlas/index.html?area=Property+testing+and+distribution+learning) · [Carenini and Seth](https://arxiv.org/abs/2611.04276) · [Palit and Yoshida](https://arxiv.org/abs/2611.02374v1)

Researchers led all five public solutions across the three areas. In the other 32 areas, researchers led 40 and labs led 49. As shares of all selected problems, the researcher-led rates are close (5/60 or 8.3% here, 40/440 or 9.1% elsewhere). The corresponding lab-led rates are 0/60 and 49/440 (11.1%).

The area-level comparison preserves the observed group sizes. Choose two of the ten 25-problem areas and one of the twenty-five 10-problem areas. Three of the large areas and ten of the small areas have zero lab-led solutions, including small areas with no public solutions. Of the 1,125 possible triples, 30 have zero lab-led solutions. The one-sided permutation value is 30/1,125 = 0.0267. The third area was added after examining the original comparison, so this is an exploratory result.

Among solved cards, the one-sided Fisher test on 0/5 versus 49/89 lab-led solutions gives `p = 0.0223`. Counting each cited work once gives 0/5 versus 35/75 (`p = 0.0508`). For the overall rate of public solutions, 5/60 versus 89/440, the one-sided Fisher test gives `p = 0.0155`.

## Four-area rank test

Optimization and numerical computation adds 25 problems and six public solutions. Four were researcher-led. OpenAI led the two others, on strongly polynomial linear programming and the semidefinite extension complexity of perfect matching. [Optimization and numerical computation](https://vaclavrozhon.github.io/atlas/index.html?area=Optimization+and+numerics) · [OpenAI on linear programming](https://github.com/openai/math/blob/92b516ef8e2abf66c3db7aa31438d3010bc7956f/preprints/Strongly-polynomial-linear-programming-November-24-2026/README.md) · [OpenAI on perfect matching](https://github.com/openai/math/blob/92b516ef8e2abf66c3db7aa31438d3010bc7956f/preprints/Exponential-PSD-rank-of-positively-shifted-matching-matrices-October-5-2026/shifted-matching-psd.pdf)

Rank each area from the lowest lab-led share to the highest. Tied areas receive the average of their ranks. Each area gets one vote. Under the null, any four distinct areas are equally likely to be the selected four. The exact one-sided p-value is the fraction of four-area sets whose rank sum is at most the observed sum, counting ties. The calculation holds every area's observed results fixed and makes no binomial assumption about individual problems.

| Area | Lab-led / all problems | Rank out of 35 | Lab-led / solved problems | Rank out of 32 |
| --- | ---: | ---: | ---: | ---: |
| Learning theory | 0/25 | 7 | 0/2 | 5.5 |
| Cryptography and differential privacy | 0/25 | 7 | 0/1 | 5.5 |
| Property testing and distribution learning | 0/10 | 7 | 0/2 | 5.5 |
| Optimization and numerical computation | 2/25 | 16.5 | 2/6 | 13.5 |
| **Rank sum** | | **37.5** | | **30** |

| Per-area ranking | Any four eligible areas | Three 25-problem areas and one 10-problem area |
| --- | ---: | ---: |
| Lab-led first solutions / all problems | 1,859 / 52,360 (p = 0.0355) | 130 / 3,000 (p = 0.0433) |
| Lab-led first solutions / solved problems | 810 / 35,960 (p = 0.0225) | 72 / 2,640 (p = 0.0273) |

The first ranking includes all 35 areas, with 13 tied at zero. The second asks who led the public solutions. Data structures, coding and information theory, and constraint satisfaction have no public solutions, so their shares are undefined. The other 32 areas retain their observed denominators.

Unrestricted sampling answers the stated random-four-areas null directly. The last column uses the same ranks and restricts the draws to the size mix of the observed four. A single result moves the first ranking's underlying rate by ten percentage points in a 10-problem area and by four points in a 25-problem area. Matching checks how much that design choice matters. These p-values describe an exploratory comparison because the third and fourth areas were added after the initial analysis.

## First public solutions in the four areas

| Area | Problem | First public date | Research lead and source |
| --- | --- | --- | --- |
| Learning theory | TCS-6577, bandit convex optimization | 2026-07-21 | [Nived Rajaraman](https://arxiv.org/abs/2607.18652v1) |
| Optimization and numerical computation | TCS-6579, Crouzeix’s sharp numerical-range inequality | 2026-07-27 | [Shanmu Jin](https://github.com/jinshanmu/CrouzeixConjecture/blob/main/preprint/the_numerical_range_is_a_2_spectral_set.pdf) |
| Cryptography and differential privacy | TCS-0465, perfect secret sharing | 2026-08-16 | [Oded Nir](https://eccc.weizmann.ac.il/report/2026/146/) |
| Optimization and numerical computation | TCS-0687, the gap-entropy conjecture | 2026-09-09 | [P. M. Aronow, Nathan Kallus and Patrick Lopatto](https://arxiv.org/abs/2609.10529) |
| Optimization and numerical computation | TCS-7314, the Komlós conjecture | 2026-09-10 | [Shengtao Guo, Ethan X. Fang and Junwei Lu](https://arxiv.org/abs/2609.11189) |
| Optimization and numerical computation | TCS-0491, query complexity of fixed-dimensional Tarski fixed points | 2026-10-05 | [Xi Chen, Ruiquan Gao, Yuhao Li, Aviad Rubinstein and Mihalis Yannakakis](https://arxiv.org/abs/2610.07055) |
| Optimization and numerical computation | TCS-7283, semidefinite extension complexity of perfect matching | 2026-10-06 | [OpenAI](https://github.com/openai/math/blob/92b516ef8e2abf66c3db7aa31438d3010bc7956f/preprints/Exponential-PSD-rank-of-positively-shifted-matching-matrices-October-5-2026/shifted-matching-psd.pdf) |
| Learning theory | TCS-2336, multiclass online regret | 2026-10-23 | [Sajad Ashkezari and Shai Ben-David](https://arxiv.org/html/2610.32339v1) |
| Property testing and distribution learning | TCS-0848, submodularity testing | 2026-11-02 | [Diptaksho Palit and Yuichi Yoshida](https://arxiv.org/abs/2611.02374v1) |
| Property testing and distribution learning | TCS-1033, distance estimation for graph properties | 2026-11-03 | [Gaia Carenini and Cameron Seth](https://arxiv.org/abs/2611.04276) |
| Optimization and numerical computation | TCS-0008, strongly polynomial linear programming | 2026-11-24 | [OpenAI](https://github.com/openai/math/blob/92b516ef8e2abf66c3db7aa31438d3010bc7956f/preprints/Strongly-polynomial-linear-programming-November-24-2026/README.md) |

## All 35 research areas

![First solutions by area and research lead. Learning theory has 2 of 25 solved, cryptography and differential privacy 1 of 25, and property testing and distribution learning 2 of 10, all researcher-led. Optimization and numerical computation has 6 of 25 solved, including 2 lab-led.](by-area.png)

| Area | Cards | Solved (% of cards) | Lab | Researcher | Lab share of solves | Uncertain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Computational complexity | 25 | 3 (12.0%) | 1 | 2 | 33.3% | 0 |
| Algorithms | 25 | 4 (16.0%) | 2 | 2 | 50.0% | 0 |
| Automata and formal languages | 25 | 4 (16.0%) | 1 | 3 | 25.0% | 0 |
| Logic, verification and automated reasoning | 25 | 6 (24.0%) | 4 | 2 | 66.7% | 1 |
| Distributed, parallel and sublinear algorithms | 25 | 4 (16.0%) | 0 | 4 | 0.0% | 0 |
| Optimization and numerical computation | 25 | 6 (24.0%) | 2 | 4 | 33.3% | 0 |
| Geometry, topology and metric spaces | 25 | 5 (20.0%) | 3 | 2 | 60.0% | 1 |
| Learning theory | 25 | 2 (8.0%) | 0 | 2 | 0.0% | 0 |
| Cryptography and differential privacy | 25 | 1 (4.0%) | 0 | 1 | 0.0% | 0 |
| Quantum computation and information | 25 | 7 (28.0%) | 4 | 3 | 57.1% | 1 |
| Computability and algorithmic information theory | 10 | 3 (30.0%) | 1 | 2 | 33.3% | 0 |
| Proof complexity | 10 | 1 (10.0%) | 0 | 1 | 0.0% | 0 |
| Communication complexity and Boolean function analysis | 10 | 3 (30.0%) | 2 | 1 | 66.7% | 0 |
| Fine-grained complexity | 10 | 5 (50.0%) | 4 | 1 | 80.0% | 0 |
| Pseudorandomness and derandomization | 10 | 1 (10.0%) | 1 | 0 | 100.0% | 0 |
| Parameterized complexity and algorithms | 10 | 1 (10.0%) | 1 | 0 | 100.0% | 0 |
| Approximation algorithms and inapproximability | 10 | 2 (20.0%) | 2 | 0 | 100.0% | 0 |
| Online algorithms, scheduling and packing | 10 | 3 (30.0%) | 1 | 2 | 33.3% | 0 |
| Average-case analysis | 10 | 1 (10.0%) | 0 | 1 | 0.0% | 0 |
| Sampling, Markov chains and mixing times | 10 | 1 (10.0%) | 0 | 1 | 0.0% | 0 |
| Counting and enumeration | 10 | 2 (20.0%) | 1 | 1 | 50.0% | 0 |
| Structural graph theory | 10 | 1 (10.0%) | 1 | 0 | 100.0% | 0 |
| Graph algorithms | 10 | 1 (10.0%) | 1 | 0 | 100.0% | 0 |
| Data structures | 10 | 0 (0.0%) | 0 | 0 | — | 0 |
| Dynamic algorithms | 10 | 1 (10.0%) | 0 | 1 | 0.0% | 0 |
| String algorithms and computational biology | 10 | 3 (30.0%) | 3 | 0 | 100.0% | 0 |
| Game theory, social choice and fair division | 10 | 2 (20.0%) | 0 | 2 | 0.0% | 0 |
| Algebraic algorithms | 10 | 4 (40.0%) | 2 | 2 | 50.0% | 0 |
| Algebraic complexity | 10 | 8 (80.0%) | 8 | 0 | 100.0% | 0 |
| Lattices and computational number theory | 10 | 3 (30.0%) | 2 | 1 | 66.7% | 0 |
| Coding and information theory | 10 | 0 (0.0%) | 0 | 0 | — | 0 |
| Property testing and distribution learning | 10 | 2 (20.0%) | 0 | 2 | 0.0% | 1 |
| Constraint satisfaction | 10 | 0 (0.0%) | 0 | 0 | — | 0 |
| Database theory | 10 | 1 (10.0%) | 0 | 1 | 0.0% | 0 |
| Miscellaneous | 10 | 3 (30.0%) | 2 | 1 | 66.7% | 0 |

Run `python3 analysis.py` to reproduce the counts and tests against the frozen catalogue. Add `--plot by-area.png` to regenerate the figure with Matplotlib. [Analysis code](analysis.py)
