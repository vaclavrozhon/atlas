# TCS500 solution review, December 8, 2026

Two further public proofs bring the total to **101 of 500 (20.2%)**, including **38 with a documented Lean proof**. The two results surfaced through a Zenodo report and a Prove2Me submission. The literature search also covered new arXiv and Hexagon records since December 5, new and revised Palomar entries, and the Atlas issue tracker.

## Newly documented solutions

**December 3 · TCS-6562 · Word equations with linear length constraints.** Qiaoshu Li gives a negative answer already for one equation over two letters. In the Lean theorem `fixed_equality_length_section`, the equation and length constraints can be fixed apart from the right-hand side of a single equality. Setting that integer to the input of a halting problem gives a valid instance of the card. A decider for all card inputs would decide that halting problem. The first two public Zenodo records contain the same formal proof ZIP. Li’s December 4 article gives a different mathematical reduction and specifies which steps of that route have been formalized. [December 3 paper and formal proofs](https://zenodo.org/records/24798098) · [First deposit](https://zenodo.org/records/24796525) · [December 4 article](https://zenodo.org/records/24817909)

We independently rebuilt the 19 Lean modules containing the December 3 undecidability theorem on Lean 4.35.0-rc4, using the pinned Mathlib revision with a narrower set of imports. The kernel check of the final theorem reported only propositional extensionality, classical choice and quotient soundness. We also rebuilt the 206 Coq sources and checked all six proof targets and their dependencies with Coq 8.18.0. The Coq kernel reported no axioms.

**December 8 · TCS-6508 · Deque conjecture.** The accepted Prove2Me proof applies to an arbitrary initial ordered tree and any legal sequence of insertions and deletions at either end. If the initial tree has n keys and the sequence has m operations and makes R rotations, the rotation bound is R = O(n + m). Deleting an extremum uses one search edge per rotation, so the card charges at most m + 2R in total. The final Lean declaration has the exact type `TCS500.Full.D.dequeConjecture`. Prove2Me recorded acceptance at 06:20 UTC on December 8. [Accepted proof](https://prove2.me/submissions/48d69528-43f9-4b2a-b6dd-e62883393a22) · [Public theorem](https://prove2.me/theorems/249953bd-0971-5fc8-a3be-0f60d648ac07)

## Skolem problem (TCS-5773)

On December 7, Levent Alpöge announced joint work with an unnamed collaborator, assisted by Claude. Their released Lean statement asserts that one algorithm decides whether an integer linear recurrence ever reaches zero, with the order supplied as part of the input. Its coefficient list runs in the opposite direction to the one on the card. Reversing that list and retaining the initial values maps every valid instance into their formulation. The public file ends with `theorem statement : Statement := sorry`, a placeholder for the proof. We found no public proof to enter on the timeline as of December 8. [Announcement](https://x.com/__alpoge__/status/2130080183470411888) · [Public archive containing SkolemProblem.lean](https://alpo.ge/statements_only.tar.gz)

## Progress on three selected problems

| Card | Result and scope |
| --- | --- |
| TCS-0771, exact planar treewidth | Tom C. van der Zanden gives an exact algorithm running in 2^{O(√n log log n)} time on planar graphs. The card asks for polynomial time. [December 7 preprint](https://hexagonmath.org/2612.00702v1) |
| TCS-7112, hypergraph transversal enumeration | Khaled Elbassioni, Rishikesh Gajjala and Saurabh Ray improve the deterministic time bound for monotone duality testing and give a conditional lower bound under Weak ETH. The card asks whether an algorithm can enumerate all minimal transversals in time polynomial in the combined input and output length. [December 7 preprint](https://arxiv.org/abs/2612.11633v1) |
| TCS-7520, Rota’s basis conjecture | Eren Ercan obtains the required rearrangement for vector bases in prime dimension p over fields of characteristic p. The card includes every finite matroid and every rank. [December 7 preprint](https://arxiv.org/abs/2612.11136v1) |
