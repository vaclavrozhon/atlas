# TCS500 solution review, December 8, 2026

The review found no additional public solution to a selected problem. Of the 500 cards, 99 have a likely public solution and 36 of those have a documented Lean proof. The search covered new arXiv and Hexagon records since the December 5 review, new and revised Palomar entries, and the Atlas issue tracker.

## Skolem problem (TCS-5773)

On December 7, Levent Alpöge announced joint work with an unnamed collaborator, assisted by Claude. Their released Lean statement asserts that one algorithm decides whether an integer linear recurrence ever reaches zero, with the order supplied as part of the input. Its coefficient list runs in the opposite direction to the one on the card. Reversing that list and retaining the initial values maps every valid instance into their formulation. The public file ends with `theorem statement : Statement := sorry`, a placeholder for the proof. We found no public proof to enter on the timeline as of December 8. [Announcement](https://x.com/__alpoge__/status/2130080183470411888) · [Public archive containing SkolemProblem.lean](https://alpo.ge/statements_only.tar.gz)

## Progress on three selected problems

| Card | Result and scope |
| --- | --- |
| TCS-0771, exact planar treewidth | Tom C. van der Zanden gives an exact algorithm running in 2^{O(√n log log n)} time on planar graphs. The card asks for polynomial time. [December 7 preprint](https://hexagonmath.org/2612.00702v1) |
| TCS-7112, hypergraph transversal enumeration | Khaled Elbassioni, Rishikesh Gajjala and Saurabh Ray improve the deterministic time bound for monotone duality testing and give a conditional lower bound under Weak ETH. The card asks whether an algorithm can enumerate all minimal transversals in time polynomial in the combined input and output length. [December 7 preprint](https://arxiv.org/abs/2612.11633v1) |
| TCS-7520, Rota’s basis conjecture | Eren Ercan obtains the required rearrangement for vector bases in prime dimension p over fields of characteristic p. The card includes every finite matroid and every rank. [December 7 preprint](https://arxiv.org/abs/2612.11136v1) |
