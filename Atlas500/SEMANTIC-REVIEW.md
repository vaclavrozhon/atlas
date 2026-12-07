# Review of the 500 Lean statements

The December 6 edition pairs each English problem with a named Lean declaration. We compared the inputs, quantifiers, hypotheses, conclusion and answer criterion of each card with the declaration and the definitions it uses. For algorithmic problems we also checked which inputs reach the machine, what resources are charged, and what must happen on unsuccessful or malformed inputs. The review is an editorial assessment assisted by language models. A Lean kernel check establishes that the declarations are well typed and that any accompanying proof proves its stated conclusion. Matching that conclusion to the intended mathematics is a separate judgment. [Side-by-side index](INDEX.md) · [Per-card review and source hashes](semantic-review.json) · [Verification record](../CHECKS.txt)

The review found agreement on 399 cards and records a specific qualification on 101. This edition adds one target and revises the statement or choice of primary target on 39 existing cards. Of the 500 targets, 466 are closed propositions and 34 take an explicit answer. These figures describe the statements. The benchmark tracks evidence for solutions separately.

## Using the statements as problems

- **Closed propositions.** Ask for a proof of the displayed proposition or its negation. For the Černý conjecture, the proposition ranges over every complete deterministic automaton with a finite nonempty alphabet. The one-state case permits a reset word of length zero. [Lean statement](../Cerny/Statement.lean)
- **Answers with specified values or witnesses.** The solver supplies a number, function, complexity class or concrete object before proving that it satisfies the card. For quantum channel capacity, substituting the definition of capacity for the proposed curve makes the error zero by reflexivity. It supplies no formula for the curve. Retain the independent-answer criterion when hosting such a card. [Capacity target](GroupB/Channels.lean) · [Goal shape for each ID](Hosting/import-plan.json)
- **Answers about several assertions or about a fixed theory.** Instantiate the indicated Boolean answers and prove the resulting proposition. For TCS-6646, a negative answer must establish the negative assertion throughout the models of the displayed theory. A counterexample in a single model only refutes universal validity of the positive assertion. [Determinacy target](GroupB/Determinacy.lean)

## Reading a verdict

**Aligned** means the comparison found the hypotheses and conclusion appropriate for the card. **Read qualification** marks a condition to take into account in judging a submission. Some are routine changes of representation. Others require a mathematical argument for transferring results. **Hold** is reserved for a known unresolved mismatch. A card's adjacent formalization note identifies its specific machine model or encoding, including choices shared with other cards.

Three qualifications matter particularly for reusing proofs.

| Card | What to check |
|---|---|
| TCS-7349 · Parallel exact maximum flow | Processor launch in the priority CRCW PRAM has an explicit work and depth charge. A transfer to a different launch convention still needs a simulation respecting both bounds. |
| TCS-6112 · Impredicative universe | The category-with-families formalization specifies the behavior of the maps for function extensionality and univalence. Identifying those maps with the canonical constructions from identity elimination needs a coherence argument. |
| TCS-0722 · Geodesically convex optimization | The input uses coordinate charts, metric coefficients and the geodesic and transport equations. The algorithm can access only the stated geometric operations. A proof using a different geometric oracle must justify the correspondence and the per-operation costs. |

For ETH and SETH, the primary declarations now encode the card's deterministic multitape machine, its treatment of repeated clauses, and polynomial rejection of malformed input. The published finite-stack proof is linked to its own formalization. The comparison identifies the remaining parser and runtime simulation needed for a formal transfer. [SAT comparison](../SAT/README.md)

## What changed during review

The per-card records have a `fix` field when this edition adds a target, changes its selection or repairs its semantics. For example, the one-pass random-walk sampler now has to start at the supplied vertex. For Las Vegas ATSP, zero error now applies to every terminating path, including exceptional random inputs. The two edit-distance approximation targets must print a signed integer even on runs that miss the approximation guarantee. For polynomial identity testing the polynomial-time decider must also reject invalid circuit descriptions. [Streaming targets](GroupA/Streams.lean) · [ATSP](GroupC/UnboundedReal.lean) · [Edit distance](GroupD/WordStrings.lean) · [Identity testing](GroupD/Circuits.lean)

TCS-0427 has a new target for polynomial certificates of homeomorphism on compact connected triangulated 3-manifolds, including ones with boundary. The promise concerns the spaces obtained by gluing faces. The verifier runs in polynomial time on every input string and must reject every witness for a nonhomeomorphic promised pair. The examples exercise invalid self-pairings, valid face maps and the quotient topology. [Target](GroupB/Homeomorphism.lean) · [Checked examples](GroupB/HomeomorphismChecks.lean)

To inspect a card, run `python3 Atlas500/index.py --card TCS-0427` at the repository root. Run `python3 Atlas500/index.py --check` to verify the correspondence to the reviewed snapshot. The check compares the named declaration, the English problem, its answer criterion and referenced glossary text. It also compares file hashes for the formalization sources and pinned dependencies named in the review. A host can continue using this edition by pinning its Git commit.
