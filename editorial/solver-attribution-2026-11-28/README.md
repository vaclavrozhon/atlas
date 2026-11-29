# AI lab and researcher first solutions by TCS500 area

On November 28, 2026, researchers led all five first public solutions recorded in Learning theory and Cryptography and differential privacy. AI labs led 49 of 91 first solutions in the other 33 areas. Per 100 benchmark problems, researcher-led solutions were about as frequent in the two groups (10.0 versus 9.3). Lab-led first solutions accounted for 0.0 versus 10.9 per 100. [Frozen benchmark snapshot](https://raw.githubusercontent.com/vaclavrozhon/atlas/78a7a3f4325d76d3512c115addd05a4eba788763/catalog.json)

| Areas | Cards | First public solutions | Lab-led | Researcher-led | Lab share of solutions |
| --- | ---: | ---: | ---: | ---: | ---: |
| Learning theory | 25 | 4 (16.0%) | 0 | 4 | 0/4 |
| Cryptography and differential privacy | 25 | 1 (4.0%) | 0 | 1 | 0/1 |
| Both areas | 50 | 5 (10.0%) | 0 | 5 | 0/5 (0.0%) |
| Other 33 areas | 450 | 91 (20.2%) | 49 | 42 | 49/91 (53.8%) |
| Other eight areas with 25 cards each | 200 | 39 (19.5%) | 17 | 22 | 17/39 (43.6%) |
| All areas | 500 | 96 (19.2%) | 49 | 47 | 49/96 (51.0%) |

The unit is a selected problem with its first known public solution above the benchmark’s 90% confidence threshold. Attribution follows who directed the work. Researchers can use AI extensively, including at an industrial research institution. All four uncertain cards are outside the two named areas. They enter the denominator for the overall solution rate and have no solver attribution. The analysis uses observed dates, with no forecast adjustments.

## How unusual is the difference?

- **Counting problems.** Under the null that lab and researcher labels are exchangeable among the 96 solved cards, the chance that five particular cards all have researcher-led solutions is `C(47,5) / C(96,5) = 0.0251`. This is the one-sided Fisher exact test specified by the direction of the question. A separate one-sided Fisher test for fewer public solutions overall gives `p = 0.0537` for 5/50 versus 91/450.
- **Counting cited works.** The two Littlestone-dimension cards share one paper. Outside the two areas, several papers settle multiple problems. Collapsing repeated works gives 0 lab-led out of 4 works here, against 35 out of 77 elsewhere (45.5%). The one-sided Fisher result is `p = 0.0981`. Each arXiv or Hexagon identifier counts once. Files in one OpenAI preprint folder count as one work. Other sources use the linked document. No work occurs on both sides in this snapshot.
- **Comparing whole areas.** Three of the ten 25-card areas have public solutions and zero lab firsts. The third is Distributed, parallel and sublinear algorithms (0 of 4). Of the 45 possible pairs of equally large areas, three have zero lab firsts (6.7%). This comparison keeps the within-area clustering intact. Across all 35 areas, ten have at least one public solution and zero lab firsts, and three have no recorded solution.
- **Interpreting the result.** The data support lower *observed public representation* of AI labs in these two areas. TCS500 observes neither private discoveries nor the set of problems each lab attempted. Differences in research priorities, problem difficulty, public reporting and how closely a result matches a card can all produce this pattern. Releases also cluster in time. The card-level test treats more observations as independent than the publication- and area-level comparisons warrant.

Google’s Cogentic team provides an example of the distinction between progress and a full solution. It publicly proved near-quadratic sample compression for general VC classes. TCS-6541 asks for linear size, so this substantial lab result contributes zero solved cards in the table. The only full solution in the combined cryptography and privacy category concerns secret sharing. Its explicitly differential-privacy card, TCS-7236 on privately releasing all marginals, is assessed as likely open. [Cogentic result and disclosure](https://arxiv.org/html/2611.25011v1) · [Sample compression card](https://vaclavrozhon.github.io/atlas/index.html#TCS-6541) · [Private marginals card](https://vaclavrozhon.github.io/atlas/index.html#TCS-7236)

## The four works behind the five cards

| Area | Card or cards | First public date in TCS500 | Research lead and source |
| --- | --- | --- | --- |
| Learning | TCS-6577, bandit convex optimization | 2026-07-21 | [Nived Rajaraman](https://arxiv.org/html/2607.18652v1) |
| Cryptography | TCS-0465, perfect secret sharing | 2026-08-16 | [Oded Nir](https://eccc.weizmann.ac.il/report/2026/146/) |
| Learning | TCS-0664, statistical-query learning | 2026-09-17 | [Shyamal Patel](https://arxiv.org/abs/2609.19780) |
| Learning | TCS-2336 and TCS-5031, multiclass online regret and Littlestone dimension | 2026-10-23 | [Sajad Ashkezari and Shai Ben-David](https://arxiv.org/html/2610.32339v1) |

## The 35 research areas

![Share of problems with a first public solution, split by who led the work, for all 35 TCS500 areas](by-area.png)

| Area | Cards | Solved (% of cards) | Lab | Researcher | Lab share of solves | Uncertain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Computational complexity | 25 | 3 (12.0%) | 1 | 2 | 33.3% | 0 |
| Algorithms | 25 | 4 (16.0%) | 2 | 2 | 50.0% | 0 |
| Automata and formal languages | 25 | 4 (16.0%) | 1 | 3 | 25.0% | 0 |
| Logic, verification and automated reasoning | 25 | 6 (24.0%) | 4 | 2 | 66.7% | 1 |
| Distributed, parallel and sublinear algorithms | 25 | 4 (16.0%) | 0 | 4 | 0.0% | 0 |
| Optimization and numerical computation | 25 | 6 (24.0%) | 2 | 4 | 33.3% | 0 |
| Geometry, topology and metric spaces | 25 | 5 (20.0%) | 3 | 2 | 60.0% | 1 |
| Learning theory | 25 | 4 (16.0%) | 0 | 4 | 0.0% | 0 |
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

“Lab share of solves” is undefined for an area with zero public solutions. To repeat the counts and exact tests against the frozen edition, run `python3 analysis.py` from this directory. It can also read a local copy of the release catalogue. To regenerate the figure with Matplotlib installed, add `--plot by-area.png`. [Analysis code](analysis.py)
