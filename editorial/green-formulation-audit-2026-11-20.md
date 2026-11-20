# Green problem statements, 20 November 2026

**517 of 517 green problems reviewed across 35 categories. After the edits below, every card has a determinate mathematical target and answer criterion in its stated model.** This is an editorial assessment. Whether anyone has already proved the relevant theorem is recorded in the separate [solution review](green-solution-review-2026-11-20.md).

For each card the review considered the formal question together with its definitions and the proof or output that would settle it. The checks included the domain, quantifier order, encodings and size parameters where time depends on them, randomness and guarantees, degenerate inputs, and the two sides of claimed bounds. Where a named problem has several versions, the local definitions determine which one the Atlas asks about. The selection is the human green snapshot dated 20 November, including category moves.

| Review outcome | Cards |
| --- | ---: |
| Clear as written | 441 |
| Wording or answer format clarified | 41 |
| Glossary links edited | 31 |
| Shared wording clarified | 4 |
| **Total** | **517** |

Each card is counted once. A card with a local wording change appears in that row even if its glossary links also changed.

For a characterization or a numerical curve, the Atlas permits more than one form of answer. Reviewers still judge whether a submitted expression determines the quantity independently of its defining optimization or limit. The numerical domain, approximation tolerance and proof obligations are specified in advance. [Benchmark rules](../docs/RULES.md)

## Decisions that affect answers

- **A single algorithm across accuracies.** The random-order matching card used to start with “for each accuracy, does there exist an algorithm?” Its own model required a single program. The statement now takes the accuracy as a rational input to one program. One computable coefficient controls space as accuracy changes, and the logarithmic exponent is absolute. [Streaming matching](../data/cards/TCS-7400.json)
- **Zero episodes.** When the policy class contains one policy, returning it requires zero training episodes. The model’s requested multiplicative estimate is for $N+1$, so the formal question and the proof criterion now use that quantity throughout. [Proper agnostic online RL](../data/cards/TCS-7447.json)
- **Worst-case upper and lower bounds.** For Best Fit, one difficult list can support a lower bound only as part of a family with unbounded optimum. An upper bound covers every sufficiently large optimum. The criteria for deterministic online bin packing and the prophet-secretary problem now also spell out which inputs and policies each side must cover. [Best Fit](../data/cards/TCS-7381.json) · [Online bin packing](../data/cards/TCS-7473.json) · [Prophet-secretary constant](../data/cards/TCS-7479.json)
- **One answer over the entire parameter domain.** Four exponent questions now require one described approximating function with pointwise error at most $1/100$. A pair of certified bounding functions also works if its width is at most $1/50$ everywhere. Input domains and any fixed-parameter asymptotic constants are stated on the cards. All 26 numerical-value and function cards now link to the certificate convention. [Spanners](../data/cards/TCS-6785.json) · [Weak nets](../data/cards/TCS-6526.json) · [Klee’s measure](../data/cards/TCS-7184.json) · [Number on forehead](../data/cards/TCS-6710.json)
- **Perfect correctness of verifiable random functions.** On the editor’s instruction to select a reasonable definition, the card adopts the original perfect-provability requirement. Every honest key pair must verify the honest evaluation for every input and every proof that the honest prover can generate. The earlier wording permitted a negligible failure probability without locating the input quantifier. Perfect uniqueness still ranges over every public key, including malformed ones. [VRF card](../data/cards/TCS-7455.json) · [Dodis and Yampolskiy, §2.1, Definition 1](https://cs.nyu.edu/~dodis/ps/short-vrf.pdf)
- **Unit-time word operations.** Four cards used the phrase “word arithmetic” without a complete instruction list. They now explicitly select the Atlas’s finite integer-word instruction set, including modular multiplication and unsigned quotient and remainder. This editorial choice follows the existing linear-time minimum-spanning-tree model. Each card supplies its own word width and randomness rules. The dynamic string card also specifies how preprocessing receives both initial strings. [Minimum spanning tree](../data/cards/TCS-6536.json) · [Spanning-tree sampling](../data/cards/TCS-7404.json) · [Parallel flow](../data/cards/TCS-4763.json) · [Dynamic edit distance](../data/cards/TCS-7387.json) · [Dynamic planarity](../data/cards/TCS-7495.json)
- **Conditional obstructions.** The revised criteria identify which hypotheses a proof can use. For example, a complexity assumption used to exclude a truthful auction must itself be proved to settle the card. The homomorphic-encryption card expressly asks about an implication whose premise is the specified LWE assumption. [Truthful auctions](../data/cards/TCS-7507.json) · [Connectivity augmentation](../data/cards/TCS-7075.json) · [Homomorphic encryption](../data/cards/TCS-6551.json)
- **Two independent decisions.** Three cards require two truth values and accept mixed outcomes. The reader and exports identify the components. Martin’s conjecture has a different acceptance rule because its card explicitly asks about a conjunction. [Büchi and coBüchi automata](../data/cards/TCS-5863.json) · [Concurrent Kleene algebra](../data/cards/TCS-6359.json) · [Learning halfspace intersections](../data/cards/TCS-5088.json) · [Martin’s conjecture](../data/cards/TCS-6646.json)
- **Encoded SAT instances.** The ETH and SETH convention gives a polynomial-time rejection rule for malformed strings. Valid formulas have their own displayed time bound, with an exponential factor in distinct variables and a polynomial factor in all encoded bits. The paths in disjoint routing and letter predicates in tree logic now use ordinary variable notation, distinct from the complexity class P. Glossary links were also checked where the mathematical function $\exp$ had been mistaken for the complexity class EXP. [ETH](../data/cards/TCS-6593.json) · [SETH](../data/cards/TCS-6595.json) · [Shared definitions](../data/definitions.json)

## Per-card results

The card ID opens its full canonical wording, local model, proof criterion and references. Each heading gives the effective editorial category. The last column records changes and selected edge cases checked on individual cards.

### Computational complexity (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0001](../data/cards/TCS-0001.json) | P versus NP | Clear as written | The SAT characterization counts all input bits and asks for one polynomial-time machine. |
| [TCS-0015](../data/cards/TCS-0015.json) | Superlinear Boolean circuit lower bounds | Clear as written | Exceeding every fixed linear bound at arbitrarily large lengths is the displayed lower bound. |
| [TCS-0004](../data/cards/TCS-0004.json) | L versus NL | Clear as written |  |
| [TCS-4786](../data/cards/TCS-4786.json) | Minimum Circuit Size Problem | Clear as written | Formula leaf size and circuit gate count have distinct definitions. |
| [TCS-6530](../data/cards/TCS-6530.json) | P versus PSPACE | Clear as written |  |
| [TCS-0021](../data/cards/TCS-0021.json) | NP versus P/poly | Clear as written | The family of circuits may vary by input length. The circuit-size bound is polynomial for the language. |
| [TCS-6532](../data/cards/TCS-6532.json) | Strictness of the polynomial hierarchy | Clear as written |  |
| [TCS-7524](../data/cards/TCS-7524.json) | NEXP versus coNEXP | Clear as written |  |
| [TCS-0020](../data/cards/TCS-0020.json) | Polynomial-size circuits for EXP | Clear as written |  |
| [TCS-6531](../data/cards/TCS-6531.json) | L versus P | Clear as written |  |
| [TCS-6535](../data/cards/TCS-6535.json) | Nonuniform $\mathrm{TC}^{0}$ versus $\mathrm{NC}^{1}$ | Clear as written | The threshold-gate basis is specified locally. |
| [TCS-7161](../data/cards/TCS-7161.json) | NEXP versus nonuniform $\mathrm{TC}^{0}$ | Clear as written |  |
| [TCS-0016](../data/cards/TCS-0016.json) | Exponential circuit lower bounds for 3-SAT | Clear as written |  |
| [TCS-0017](../data/cards/TCS-0017.json) | KRW formula-size conjecture with constant loss | Clear as written |  |
| [TCS-1056](../data/cards/TCS-1056.json) | Majority outside constant-depth modular circuits | Clear as written |  |
| [TCS-6534](../data/cards/TCS-6534.json) | Berman–Hartmanis conjecture | Clear as written |  |
| [TCS-6977](../data/cards/TCS-6977.json) | Ruling out quasilinear-time SAT without a space restriction | Clear as written |  |
| [TCS-7158](../data/cards/TCS-7158.json) | PH versus PSPACE | Clear as written |  |
| [TCS-7532](../data/cards/TCS-7532.json) | Containment of PPAD in PLS | Clear as written |  |
| [TCS-0018](../data/cards/TCS-0018.json) | P versus NP intersect coNP | Clear as written |  |
| [TCS-4988](../data/cards/TCS-4988.json) | Existence of TFNP-complete problems | Clear as written |  |
| [TCS-6533](../data/cards/TCS-6533.json) | NL versus UL | Clear as written |  |
| [TCS-0019](../data/cards/TCS-0019.json) | Polynomial formulas versus linear circuits | Clear as written |  |
| [TCS-6006](../data/cards/TCS-6006.json) | Is ARRIVAL solvable in polynomial time? | Clear as written |  |
| [TCS-7243](../data/cards/TCS-7243.json) | Linear-size circuits for stable ternary compaction | Clear as written |  |

### Algorithms (21)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6537](../data/cards/TCS-6537.json) | Expected linear-time integer sorting for every word length | Clear as written |  |
| [TCS-0388](../data/cards/TCS-0388.json) | Sorting $X + Y$ | Clear as written |  |
| [TCS-7380](../data/cards/TCS-7380.json) | Size-bounded approximate multicommodity-flow sparsifiers | Clear as written |  |
| [TCS-0946](../data/cards/TCS-0946.json) | Hypergraph cut sparsifiers with $O(n/\varepsilon ^{2})$ hyperedges | Clear as written |  |
| [TCS-7350](../data/cards/TCS-7350.json) | Near-linear output-sensitive Subset Sum | Clear as written |  |
| [TCS-6510](../data/cards/TCS-6510.json) | Truly subcubic APSP | Clear as written |  |
| [TCS-7233](../data/cards/TCS-7233.json) | Breaking the $2^{n}$ barrier for weighted TSP | Clear as written |  |
| [TCS-6662](../data/cards/TCS-6662.json) | Optimal deterministic restricted-isometry matrices | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-4790](../data/cards/TCS-4790.json) | Subset Sum below the meet-in-the-middle exponent | Clear as written |  |
| [TCS-5705](../data/cards/TCS-5705.json) | Small Implicit Graph Conjecture | Clear as written |  |
| [TCS-6783](../data/cards/TCS-6783.json) | Four-additive spanners with four-thirds-power size | Clear as written |  |
| [TCS-6785](../data/cards/TCS-6785.json) | Additive-error exponent of linear-size spanners | Wording or answer format clarified | One approximation function covers every real edge-budget coefficient at least one. |
| [TCS-1012](../data/cards/TCS-1012.json) | Explicit binary codes with efficient list decoding up to capacity | Clear as written |  |
| [TCS-7358](../data/cards/TCS-7358.json) | Optimal polynomial-time approximation ratio for Steiner Tree | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-0809](../data/cards/TCS-0809.json) | Strongly polynomial planar minimum-cost flow | Clear as written |  |
| [TCS-7075](../data/cards/TCS-7075.json) | Complexity of general vertex-connectivity augmentation | Wording or answer format clarified | NP-hardness would give an implication. An unconditional impossibility also requires establishing its premise. |
| [TCS-7351](../data/cards/TCS-7351.json) | Linear-time exact inversion counting | Clear as written |  |
| [TCS-1141](../data/cards/TCS-1141.json) | Near-linear-time approximation of reachability diameter | Clear as written | Distances contributing to the reachability diameter must be finite. |
| [TCS-1338](../data/cards/TCS-1338.json) | Set-system sparsifiers of size proportional to chain length | Clear as written |  |
| [TCS-3263](../data/cards/TCS-3263.json) | Polynomial-time minimum-total-length disjoint paths for fixed k | Wording or answer format clarified | A negative answer must exclude bounded-error algorithms for some fixed number of terminal pairs. The paths use ordinary variable notation. |
| [TCS-7061](../data/cards/TCS-7061.json) | A dichotomy for edge deletion with finitely many forbidden induced subgraphs | Clear as written |  |

### Automata and formal languages (24)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6558](../data/cards/TCS-6558.json) | Černý conjecture | Clear as written |  |
| [TCS-6560](../data/cards/TCS-6560.json) | Sakoda–Sipser problem | Clear as written |  |
| [TCS-6559](../data/cards/TCS-6559.json) | Generalized star-height problem | Clear as written |  |
| [TCS-0164](../data/cards/TCS-0164.json) | Decidability of equivalence for unambiguous context-free grammars | Clear as written |  |
| [TCS-6564](../data/cards/TCS-6564.json) | First-order definability of regular tree languages | Wording or answer format clarified | Letter predicates use variable notation throughout. The example now displays the complete scope of the descendant quantifier. |
| [TCS-6561](../data/cards/TCS-6561.json) | Decidability of every level of the dot-depth hierarchy | Clear as written |  |
| [TCS-6563](../data/cards/TCS-6563.json) | Equivalence of deterministic macro tree transducers | Clear as written |  |
| [TCS-6582](../data/cards/TCS-6582.json) | Equivalence of deterministic higher-order recursion schemes | Clear as written |  |
| [TCS-7261](../data/cards/TCS-7261.json) | Linear-time minimization of deterministic finite automata | Clear as written |  |
| [TCS-7431](../data/cards/TCS-7431.json) | Decidability of the nondeterministic tree-automaton index problem | Clear as written |  |
| [TCS-0154](../data/cards/TCS-0154.json) | Separating words problem | Clear as written |  |
| [TCS-0167](../data/cards/TCS-0167.json) | Primitive words and context-freeness | Clear as written |  |
| [TCS-7406](../data/cards/TCS-7406.json) | Complement closure of conjunctive languages | Clear as written |  |
| [TCS-7409](../data/cards/TCS-7409.json) | Dense periodic behavior in surjective one-dimensional cellular automata | Clear as written |  |
| [TCS-0128](../data/cards/TCS-0128.json) | Exponential complementation lower bounds for unambiguous automata | Clear as written |  |
| [TCS-2243](../data/cards/TCS-2243.json) | A $\mathrm{TC}^{0}/\mathrm{NC}^{1}$ dichotomy for visibly pushdown languages | Clear as written |  |
| [TCS-5904](../data/cards/TCS-5904.json) | Equivalence of discounted-sum automata | Clear as written |  |
| [TCS-7408](../data/cards/TCS-7408.json) | Deciding pattern avoidance over a prescribed alphabet | Clear as written |  |
| [TCS-7410](../data/cards/TCS-7410.json) | Nondeterminism versus determinism with two two-way heads | Clear as written |  |
| [TCS-5651](../data/cards/TCS-5651.json) | Recognizing good-for-games and good-for-MDP automata | Clear as written | Each of the two recognition languages needs matching upper and hardness bounds for its class. |
| [TCS-7412](../data/cards/TCS-7412.json) | Isomorphism of tree-automatic ordinals without addition | Clear as written |  |
| [TCS-0138](../data/cards/TCS-0138.json) | Deterministic separability of nondeterministic timed languages | Clear as written |  |
| [TCS-5863](../data/cards/TCS-5863.json) | Decidability of stochastic resolvability for $\omega$-automata | Wording or answer format clarified | Büchi and coBüchi receive two separately proved decidability verdicts. |
| [TCS-0136](../data/cards/TCS-0136.json) | Universality of unambiguous register automata over ordered integers | Clear as written |  |

### Logic, verification and automated reasoning (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-5773](../data/cards/TCS-5773.json) | Skolem problem | Clear as written |  |
| [TCS-4245](../data/cards/TCS-4245.json) | Parity games in polynomial time | Clear as written |  |
| [TCS-6562](../data/cards/TCS-6562.json) | Word equations with linear length constraints | Clear as written |  |
| [TCS-7195](../data/cards/TCS-7195.json) | A logic capturing polynomial time | Clear as written |  |
| [TCS-6569](../data/cards/TCS-6569.json) | Internal semisimplicial types in ordinary HoTT | Clear as written | The model specifies the higher-dimensional boundary data used in the type-theoretic question. |
| [TCS-7230](../data/cards/TCS-7230.json) | Tarski’s exponential function problem | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-6565](../data/cards/TCS-6565.json) | Positivity problem for linear recurrences | Clear as written |  |
| [TCS-6567](../data/cards/TCS-6567.json) | Simple stochastic games in polynomial time | Clear as written |  |
| [TCS-6568](../data/cards/TCS-6568.json) | Mean-payoff games in polynomial time | Clear as written |  |
| [TCS-6678](../data/cards/TCS-6678.json) | FO model checking on hereditary monadically dependent graph classes | Clear as written |  |
| [TCS-7232](../data/cards/TCS-7232.json) | Asser’s problem | Clear as written |  |
| [TCS-0163](../data/cards/TCS-0163.json) | NP membership of word-equation satisfiability | Clear as written |  |
| [TCS-7192](../data/cards/TCS-7192.json) | Decidability of multiplicative-exponential linear logic | Clear as written |  |
| [TCS-1992](../data/cards/TCS-1992.json) | Decidability of Presburger arithmetic with primes | Clear as written |  |
| [TCS-6570](../data/cards/TCS-6570.json) | Scott-continuous lambda models with theory $\lambda \beta$ | Wording or answer format clarified | Both composition identities use the same symbol for the continuous map appearing in the formal question. |
| [TCS-6583](../data/cards/TCS-6583.json) | Barendregt–Geuvers–Klop conjecture | Clear as written |  |
| [TCS-6643](../data/cards/TCS-6643.json) | Decidability of unification in the basic modal logic K | Clear as written |  |
| [TCS-6644](../data/cards/TCS-6644.json) | Decidability of termination for one-rule string rewriting | Clear as written |  |
| [TCS-7428](../data/cards/TCS-7428.json) | Commutativity of the full probabilistic powerdomain monad | Clear as written |  |
| [TCS-1649](../data/cards/TCS-1649.json) | Decidability of branching-VASS reachability | Clear as written |  |
| [TCS-6112](../data/cards/TCS-6112.json) | Univalence, impredicativity and propositional resizing | Clear as written |  |
| [TCS-6359](../data/cards/TCS-6359.json) | Decidability and completeness of concurrent Kleene algebra with parallel iteration | Wording or answer format clarified | Decidability of refinement and completeness of the axioms each require a verdict. |
| [TCS-7239](../data/cards/TCS-7239.json) | Greedy CDCL without restarts versus resolution | Clear as written |  |
| [TCS-7418](../data/cards/TCS-7418.json) | Deciding MSO-definable choice on the infinite binary tree | Clear as written |  |
| [TCS-7432](../data/cards/TCS-7432.json) | Satisfiability with two variables and one transitive relation | Clear as written |  |

### Distributed, parallel and sublinear algorithms (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6504](../data/cards/TCS-6504.json) | Perfect matching in NC | Clear as written |  |
| [TCS-6554](../data/cards/TCS-6554.json) | Distributed Lovász Local Lemma in $O(\log  \log  n)$ rounds | Clear as written |  |
| [TCS-6505](../data/cards/TCS-6505.json) | One-cycle versus two-cycles conjecture | Clear as written |  |
| [TCS-6557](../data/cards/TCS-6557.json) | Explicit superconstant lower bounds in the congested clique | Wording or answer format clarified | The polynomial-time graph predicate uses the same variable in the question and at the output node. |
| [TCS-6499](../data/cards/TCS-6499.json) | Sublogarithmic distributed MIS | Clear as written |  |
| [TCS-6506](../data/cards/TCS-6506.json) | Logarithmic-round deterministic maximal independent set | Clear as written |  |
| [TCS-7349](../data/cards/TCS-7349.json) | Almost-linear-work parallel exact maximum flow | Clear as written |  |
| [TCS-6555](../data/cards/TCS-6555.json) | Optimal exact single-source shortest paths in CONGEST | Clear as written |  |
| [TCS-6556](../data/cards/TCS-6556.json) | Directed reachability with nearly linear memory and polylogarithmic passes | Clear as written |  |
| [TCS-7172](../data/cards/TCS-7172.json) | Depth-first search in NC | Clear as written |  |
| [TCS-7259](../data/cards/TCS-7259.json) | Two-dimensional sandpile prediction in NC | Clear as written |  |
| [TCS-5127](../data/cards/TCS-5127.json) | Wait-free solvability of graph approximate agreement | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-0940](../data/cards/TCS-0940.json) | Lifting CSP sketching resistance to sublinear streaming resistance | Clear as written | Refuting the implication needs one predicate family satisfying the premise and violating the conclusion. |
| [TCS-0984](../data/cards/TCS-0984.json) | Optimal measurements and near-linear decoding for universal ℓ₂/ℓ₁ sparse recovery | Clear as written |  |
| [TCS-0998](../data/cards/TCS-0998.json) | Fast merging of summaries for symmetric streaming computations | Clear as written |  |
| [TCS-3416](../data/cards/TCS-3416.json) | Wait-free exact FIFO queues in Common$_{2}$ | Clear as written |  |
| [TCS-7400](../data/cards/TCS-7400.json) | One-pass approximation scheme for random-order streaming matching | Wording or answer format clarified | The same streaming program takes every rational accuracy as input. Its space coefficient has one computable majorant. |
| [TCS-0524](../data/cards/TCS-0524.json) | LOCAL coloring below square-root degree dependence | Clear as written |  |
| [TCS-0980](../data/cards/TCS-0980.json) | Full random walks with near-linear streaming space | Clear as written |  |
| [TCS-2753](../data/cards/TCS-2753.json) | Fault-adaptive Byzantine agreement at optimal resilience | Clear as written |  |
| [TCS-6080](../data/cards/TCS-6080.json) | Linear-round weighted APSP in CONGEST | Clear as written |  |
| [TCS-0954](../data/cards/TCS-0954.json) | Subquadratic metric TSP cost estimation below factor two | Clear as written |  |
| [TCS-4763](../data/cards/TCS-4763.json) | Work-efficient parallel approximate flow | Wording or answer format clarified | The PRAM selects the shared integer instructions. Priority concurrent writes and one random bit per step remain local. |
| [TCS-7337](../data/cards/TCS-7337.json) | Sharp register lower bound for obstruction-free set agreement | Clear as written |  |
| [TCS-7376](../data/cards/TCS-7376.json) | Polylogarithmic-space streaming Euclidean MST estimation | Clear as written |  |

### Optimization and numerical computation (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0008](../data/cards/TCS-0008.json) | Strongly polynomial linear programming | Clear as written |  |
| [TCS-7314](../data/cards/TCS-7314.json) | Komlós conjecture | Clear as written |  |
| [TCS-6585](../data/cards/TCS-6585.json) | Nearly linear-time solution of general sparse linear systems | Clear as written |  |
| [TCS-6574](../data/cards/TCS-6574.json) | Exact semidefinite feasibility in polynomial time | Clear as written |  |
| [TCS-7264](../data/cards/TCS-7264.json) | Single-exponential dependence on dimension for integer programming | Clear as written |  |
| [TCS-6579](../data/cards/TCS-6579.json) | Crouzeix’s sharp numerical-range inequality | Clear as written | The scalar-polynomial inequality quantifies over every finite complex square matrix and uses the operator norm. |
| [TCS-6572](../data/cards/TCS-6572.json) | Polynomial-time simplex pivot rule | Clear as written |  |
| [TCS-7227](../data/cards/TCS-7227.json) | Conforti–Cornuéjols conjecture | Clear as written |  |
| [TCS-7231](../data/cards/TCS-7231.json) | P-matrix linear complementarity in polynomial time | Clear as written |  |
| [TCS-7438](../data/cards/TCS-7438.json) | Polynomial-time integer programming with bounded subdeterminants | Wording or answer format clarified | A negative answer must establish any extra hypothesis used to rule out a polynomial-time algorithm for a fixed determinant bound. |
| [TCS-7439](../data/cards/TCS-7439.json) | Linear bound in the flatness theorem | Clear as written |  |
| [TCS-0724](../data/cards/TCS-0724.json) | Limited-memory convex optimization | Clear as written | A characterization must identify exactly which memory and accuracy parameters give infinite complexity. |
| [TCS-6578](../data/cards/TCS-6578.json) | Smale’s seventh problem | Clear as written |  |
| [TCS-7283](../data/cards/TCS-7283.json) | Superpolynomial semidefinite extension complexity of perfect matching | Clear as written |  |
| [TCS-7389](../data/cards/TCS-7389.json) | Nearly quadratic oracle complexity for convex-body volume | Clear as written |  |
| [TCS-7286](../data/cards/TCS-7286.json) | CLS versus FP | Wording or answer format clarified | The End-of-Line predecessor circuit is a function on bit strings and has the same variable notation as the successor circuit. |
| [TCS-0722](../data/cards/TCS-0722.json) | Polynomial-time linear convergence for geodesically convex optimization | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-5330](../data/cards/TCS-5330.json) | Deterministic near-linear-query approximation schemes for matroid intersection | Clear as written |  |
| [TCS-5407](../data/cards/TCS-5407.json) | Optimal approximation for nonmonotone submodular maximization over a matroid | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-6483](../data/cards/TCS-6483.json) | Superlinear randomized query lower bounds for submodular minimization | Clear as written |  |
| [TCS-7007](../data/cards/TCS-7007.json) | Input-sparsity relative spectral low-rank approximation | Clear as written |  |
| [TCS-0687](../data/cards/TCS-0687.json) | Gap-entropy conjecture | Clear as written |  |
| [TCS-7298](../data/cards/TCS-7298.json) | Constant-factor entrywise $\ell_1$ rank-$k$ approximation with variable $k$ | Clear as written |  |
| [TCS-0491](../data/cards/TCS-0491.json) | Log-squared query complexity of fixed-dimensional Tarski fixed points | Clear as written |  |
| [TCS-0673](../data/cards/TCS-0673.json) | First-order convergence to local minimax optima | Clear as written |  |

### Geometry, topology and metric spaces (27)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6523](../data/cards/TCS-6523.json) | Kannan–Lovász–Simonovits conjecture | Glossary links edited | Removed a computational-complexity reference from the analytic Poincaré inequality. |
| [TCS-6525](../data/cards/TCS-6525.json) | Gupta–Newman–Rabinovich–Sinclair conjecture | Clear as written |  |
| [TCS-6528](../data/cards/TCS-6528.json) | Unknot recognition in polynomial time | Clear as written |  |
| [TCS-0318](../data/cards/TCS-0318.json) | Planar k-set growth exponent | Wording or answer format clarified | For each feasible exponent one coefficient covers every legal pair of parameters. Exclusion defeats every candidate coefficient. |
| [TCS-6573](../data/cards/TCS-6573.json) | Polynomial Hirsch conjecture | Clear as written |  |
| [TCS-6529](../data/cards/TCS-6529.json) | Logarithmic $\ell_1$ distortion lower bound for planar Earth Mover Distance | Clear as written |  |
| [TCS-6524](../data/cards/TCS-6524.json) | Lang–Plaut problem | Clear as written |  |
| [TCS-6526](../data/cards/TCS-6526.json) | Weak $\varepsilon$-net size exponent | Wording or answer format clarified | One approximating function covers all integer dimensions at least two. Each growth limit keeps dimension fixed. |
| [TCS-7242](../data/cards/TCS-7242.json) | Decidability of PL four-sphere recognition | Clear as written |  |
| [TCS-7297](../data/cards/TCS-7297.json) | $2^{\Omega(\sqrt{\log n})}$ lower bound for binary edit distance in $\ell_1$ | Clear as written |  |
| [TCS-0403](../data/cards/TCS-0403.json) | Near-linear-time exact Euclidean minimum spanning trees | Clear as written |  |
| [TCS-0406](../data/cards/TCS-0406.json) | Dürer’s conjecture | Clear as written |  |
| [TCS-0408](../data/cards/TCS-0408.json) | Near-linear-time exact planar Euclidean matching | Clear as written |  |
| [TCS-6199](../data/cards/TCS-6199.json) | Decidability of contractibility for finite two-dimensional complexes | Clear as written |  |
| [TCS-6527](../data/cards/TCS-6527.json) | Constant-distortion Steiner point removal | Clear as written |  |
| [TCS-7292](../data/cards/TCS-7292.json) | Polynomial-time recognition of the 3-sphere | Clear as written |  |
| [TCS-0377](../data/cards/TCS-0377.json) | Linear-size universal point sets for planar graphs | Clear as written |  |
| [TCS-0381](../data/cards/TCS-0381.json) | Flip graph connectivity in three dimensions | Clear as written |  |
| [TCS-7006](../data/cards/TCS-7006.json) | Optimal input-sparsity subspace embeddings | Clear as written |  |
| [TCS-7184](../data/cards/TCS-7184.json) | Klee’s measure running-time exponent | Wording or answer format clarified | One function covers all dimensions at least three. Lower bounds at a dimension cover all legal algorithms for it. |
| [TCS-7182](../data/cards/TCS-7182.json) | Simultaneous embedding with fixed edges for two graphs | Clear as written |  |
| [TCS-7377](../data/cards/TCS-7377.json) | Truly subquadratic exact Euclidean bipartite matching | Clear as written |  |
| [TCS-0416](../data/cards/TCS-0416.json) | Polygon visibility graph recognition | Clear as written |  |
| [TCS-0417](../data/cards/TCS-0417.json) | Near-quadratic Voronoi complexity of lines in three dimensions | Clear as written |  |
| [TCS-0970](../data/cards/TCS-0970.json) | Fast Johnson–Lindenstrauss transforms for sparse vectors | Clear as written |  |
| [TCS-7402](../data/cards/TCS-7402.json) | Instance-optimal outer approximation of convex polytopes | Wording or answer format clarified | A conditional obstruction needs a proof of its additional premise to establish impossibility in this polytope model. |
| [TCS-0398](../data/cards/TCS-0398.json) | Exact planar Euclidean maximum TSP | Clear as written |  |

### Learning theory (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6541](../data/cards/TCS-6541.json) | Linear-size sample compression | Clear as written |  |
| [TCS-6542](../data/cards/TCS-6542.json) | Learning parity with noise in polynomial time | Clear as written |  |
| [TCS-5358](../data/cards/TCS-5358.json) | Polynomial-time distribution-free PAC learning of DNF | Clear as written |  |
| [TCS-3391](../data/cards/TCS-3391.json) | Efficient learning of well-separated Gaussian mixtures | Clear as written |  |
| [TCS-5090](../data/cards/TCS-5090.json) | One-way functions from hardness of learning P/poly | Clear as written |  |
| [TCS-6543](../data/cards/TCS-6543.json) | Learning Boolean juntas from uniform random examples | Clear as written |  |
| [TCS-7294](../data/cards/TCS-7294.json) | Learning decision trees from uniform random examples in polynomial time | Clear as written |  |
| [TCS-5443](../data/cards/TCS-5443.json) | Polynomial-time density learning of Gaussian mixtures | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-1573](../data/cards/TCS-1573.json) | NP-hardness of improper learning of $\mathrm{P}/\mathrm{poly}$ | Clear as written |  |
| [TCS-4592](../data/cards/TCS-4592.json) | Quasipolynomial accuracy exponent for Gaussian agnostic halfspace learning | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-5088](../data/cards/TCS-5088.json) | Fully polynomial learning of halfspace intersections under Gaussian and uniform inputs | Wording or answer format clarified | Gaussian inputs and uniform Boolean inputs each require their own verdict and computation model. |
| [TCS-7293](../data/cards/TCS-7293.json) | Distribution-free improper learning of two unrestricted halfspaces | Clear as written |  |
| [TCS-2336](../data/cards/TCS-2336.json) | Square-root multiclass regret from Littlestone dimension | Wording or answer format clarified | The local dimension and the bounds in the discussion use the same Littlestone dimension notation. |
| [TCS-5011](../data/cards/TCS-5011.json) | Algorithmic threshold for the symmetric binary perceptron | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-5031](../data/cards/TCS-5031.json) | Littlestone-dimension regret bounds for unrestricted classes | Clear as written |  |
| [TCS-5119](../data/cards/TCS-5119.json) | Sample-optimal Gaussian graphical model learning in polynomial time | Clear as written |  |
| [TCS-5434](../data/cards/TCS-5434.json) | Nontrivial agnostic membership-query learning of $\mathrm{ACC}^{0}$ | Clear as written |  |
| [TCS-5847](../data/cards/TCS-5847.json) | Linear conditional-information bounds for VC learning | Clear as written |  |
| [TCS-5902](../data/cards/TCS-5902.json) | PAC learning of finite automata under the uniform distribution | Clear as written |  |
| [TCS-7447](../data/cards/TCS-7447.json) | Minimax sample complexity of proper agnostic online reinforcement learning | Wording or answer format clarified | The formula, criterion and zero-sample case now agree on a constant-factor characterization of one plus the minimax episode count. |
| [TCS-0664](../data/cards/TCS-0664.json) | Dimension complexity of distribution-independent SQ learning | Clear as written |  |
| [TCS-2339](../data/cards/TCS-2339.json) | Recursive teaching dimension conjecture | Clear as written |  |
| [TCS-4792](../data/cards/TCS-4792.json) | Multiclass sample compression from binary compression | Clear as written |  |
| [TCS-5087](../data/cards/TCS-5087.json) | Polynomial-time robust spectral estimation | Clear as written | The polynomial-time claim uses the declared exact-real model at each fixed norm parameter. |
| [TCS-3691](../data/cards/TCS-3691.json) | Uniform convergence under Dobrushin dependence | Clear as written |  |

### Cryptography and differential privacy (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0022](../data/cards/TCS-0022.json) | One-way functions from $\mathrm{P} \ne  \mathrm{NP}$ | Clear as written |  |
| [TCS-6545](../data/cards/TCS-6545.json) | Public-key encryption from one-way functions | Clear as written |  |
| [TCS-6550](../data/cards/TCS-6550.json) | Circuit obfuscation from polynomial-hard LWE | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-0465](../data/cards/TCS-0465.json) | Sub-square-root share-size exponents in perfect secret sharing | Clear as written |  |
| [TCS-7167](../data/cards/TCS-7167.json) | Existence of one-way functions | Clear as written |  |
| [TCS-7526](../data/cards/TCS-7526.json) | Exponential share-size lower bounds for perfect secret sharing | Clear as written |  |
| [TCS-7527](../data/cards/TCS-7527.json) | Polylogarithmic communication for two-server private information retrieval | Clear as written |  |
| [TCS-7528](../data/cards/TCS-7528.json) | Sub-two-thirds exponent for random-function inversion | Clear as written |  |
| [TCS-6549](../data/cards/TCS-6549.json) | Oblivious transfer from public-key encryption | Clear as written |  |
| [TCS-7229](../data/cards/TCS-7229.json) | Key agreement from one-way functions | Clear as written |  |
| [TCS-6547](../data/cards/TCS-6547.json) | Collision-resistant hashing from one-way functions | Clear as written |  |
| [TCS-7277](../data/cards/TCS-7277.json) | Fully homomorphic encryption from public-key encryption | Clear as written |  |
| [TCS-7236](../data/cards/TCS-7236.json) | Polynomial-time private release of all marginals | Clear as written |  |
| [TCS-6548](../data/cards/TCS-6548.json) | Chosen-ciphertext security from ordinary public-key encryption | Clear as written |  |
| [TCS-5793](../data/cards/TCS-5793.json) | Pseudorandom functions from worst-case hardness of learning | Clear as written |  |
| [TCS-6454](../data/cards/TCS-6454.json) | Low-noise LPN hardness from Nearest Codeword hardness | Clear as written |  |
| [TCS-7272](../data/cards/TCS-7272.json) | Noninteractive SZK versus SZK | Clear as written |  |
| [TCS-7274](../data/cards/TCS-7274.json) | One-way functions in $\mathrm{NC}^{0}$ from one-way functions | Clear as written |  |
| [TCS-7455](../data/cards/TCS-7455.json) | Verifiable random functions from one-way functions alone | Wording or answer format clarified | Chose perfect provability for every honest key, input and proof. The security requirement is adaptive and the uniqueness quantifier includes malformed keys. |
| [TCS-7460](../data/cards/TCS-7460.json) | Blind signatures from one-way functions alone | Clear as written |  |
| [TCS-7225](../data/cards/TCS-7225.json) | PZK versus SZK | Clear as written |  |
| [TCS-7456](../data/cards/TCS-7456.json) | Compact general-circuit homomorphic secret sharing from DDH | Wording or answer format clarified | The two DDH distributions now display their exponents and the lower bound on the group order as complete formulas. |
| [TCS-1138](../data/cards/TCS-1138.json) | Polynomial-time computationally sound verification of $\#\mathrm{SAT}$ | Clear as written |  |
| [TCS-4754](../data/cards/TCS-4754.json) | Unconditional zero knowledge for gap circuit complexity | Clear as written |  |
| [TCS-5013](../data/cards/TCS-5013.json) | Sublinear communication for perfectly secure two-party computation | Clear as written |  |

### Quantum computation and information (25)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6446](../data/cards/TCS-6446.json) | Quantum PCP conjecture with classical reductions | Clear as written |  |
| [TCS-0036](../data/cards/TCS-0036.json) | BPP versus BQP | Clear as written |  |
| [TCS-6516](../data/cards/TCS-6516.json) | Area law for gapped two-dimensional Hamiltonians | Clear as written |  |
| [TCS-6580](../data/cards/TCS-6580.json) | Information-theoretic classical verification of quantum computation | Clear as written |  |
| [TCS-6518](../data/cards/TCS-6518.json) | NPT bound entanglement | Clear as written |  |
| [TCS-6515](../data/cards/TCS-6515.json) | Asymptotically good quantum locally testable stabilizer codes | Clear as written |  |
| [TCS-6517](../data/cards/TCS-6517.json) | Passive quantum memory in three dimensions | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-0037](../data/cards/TCS-0037.json) | NP outside BQP | Clear as written |  |
| [TCS-6448](../data/cards/TCS-6448.json) | QMA versus QCMA | Clear as written |  |
| [TCS-6519](../data/cards/TCS-6519.json) | Quantum capacity of the qubit depolarizing channel | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-6520](../data/cards/TCS-6520.json) | Computability of quantum channel capacity | Clear as written |  |
| [TCS-2229](../data/cards/TCS-2229.json) | QMA versus $\mathrm{QMA}(2)$ | Clear as written |  |
| [TCS-4615](../data/cards/TCS-4615.json) | Quantum entropy inequalities beyond strong subadditivity | Clear as written |  |
| [TCS-5077](../data/cards/TCS-5077.json) | Exponential repetition of two-player entangled games | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-6521](../data/cards/TCS-6521.json) | Dihedral hidden subgroup problem in BQP | Clear as written |  |
| [TCS-6522](../data/cards/TCS-6522.json) | Graph isomorphism in BQP | Clear as written |  |
| [TCS-7308](../data/cards/TCS-7308.json) | Bell nonlocality from finitely many copies of every entangled state | Clear as written |  |
| [TCS-0029](../data/cards/TCS-0029.json) | Maximum randomized-versus-quantum gap for total functions | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-3709](../data/cards/TCS-3709.json) | Quantum query-to-communication lifting | Clear as written |  |
| [TCS-6449](../data/cards/TCS-6449.json) | Quantum versus classical nonuniform advice | Clear as written |  |
| [TCS-6933](../data/cards/TCS-6933.json) | Classical hardness of approximate Boson Sampling | Clear as written |  |
| [TCS-0027](../data/cards/TCS-0027.json) | Black-box unitary synthesis | Clear as written |  |
| [TCS-4811](../data/cards/TCS-4811.json) | Efficient approximation of the optimal dihedral measurement | Clear as written |  |
| [TCS-4927](../data/cards/TCS-4927.json) | A finite quantum gate set with decision power strictly between P and BQP | Clear as written |  |
| [TCS-4894](../data/cards/TCS-4894.json) | Parity versus $\mathrm{AC}^{0}$ with shallow quantum preprocessing | Clear as written |  |

### Computability and algorithmic information theory (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6646](../data/cards/TCS-6646.json) | Martin’s conjecture | Clear as written | The card asks for one conjunction under its stated set-theoretic axioms. Refuting either part suffices. |
| [TCS-6685](../data/cards/TCS-6685.json) | Busy Beaver $\mathrm{BB}(6)$ | Clear as written |  |
| [TCS-6647](../data/cards/TCS-6647.json) | Rigidity of the Turing degrees | Clear as written |  |
| [TCS-6648](../data/cards/TCS-6648.json) | Kolmogorov–Loveland randomness versus Martin-Löf randomness | Clear as written |  |
| [TCS-6105](../data/cards/TCS-6105.json) | Computability of the Mandelbrot set | Clear as written |  |
| [TCS-6649](../data/cards/TCS-6649.json) | Reversal of Hindman’s theorem to the $\omega$-jump | Clear as written |  |
| [TCS-5010](../data/cards/TCS-5010.json) | Unconditional coding theorem for randomized Kolmogorov complexity | Clear as written |  |
| [TCS-7193](../data/cards/TCS-7193.json) | Mortality of $2\times 2$ integer matrix semigroups | Wording or answer format clarified | The product has positive integer length, including a product of one matrix. |
| [TCS-7159](../data/cards/TCS-7159.json) | Hartmanis–Stearns conjecture | Clear as written |  |
| [TCS-7256](../data/cards/TCS-7256.json) | Reversible simulation in polynomial time and linear space | Clear as written |  |

### Proof complexity (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6601](../data/cards/TCS-6601.json) | Superpolynomial Extended Frege lower bounds | Clear as written |  |
| [TCS-7162](../data/cards/TCS-7162.json) | Existence of p-optimal proof systems | Clear as written |  |
| [TCS-6663](../data/cards/TCS-6663.json) | Frege versus Extended Frege | Clear as written |  |
| [TCS-5332](../data/cards/TCS-5332.json) | Weak automatability of Resolution | Wording or answer format clarified | The negative answer must exclude a separator on the stated promise domain. Any hardness hypothesis used in that exclusion must also be proved. |
| [TCS-6602](../data/cards/TCS-6602.json) | Superpolynomial $\mathrm{AC}^{0}[p]$-Frege lower bounds | Clear as written |  |
| [TCS-1099](../data/cards/TCS-1099.json) | Separating levels of bounded arithmetic | Clear as written | The finite BASIC axioms and the induction scheme fix the two levels being compared. |
| [TCS-1253](../data/cards/TCS-1253.json) | Superpolynomial $\mathrm{Res}(\oplus)$ lower bounds | Clear as written |  |
| [TCS-1098](../data/cards/TCS-1098.json) | $PV_1$ nonprovability of polynomial-time SAT solvers | Clear as written | The arithmetic presentation specifies which functions and proofs the assertion ranges over. |
| [TCS-5114](../data/cards/TCS-5114.json) | Lovász–Schrijver simulation of Cutting Planes | Clear as written |  |
| [TCS-6766](../data/cards/TCS-6766.json) | Polynomial resolution length from logarithmic clause space | Clear as written |  |

### Communication complexity and Boolean function analysis (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6603](../data/cards/TCS-6603.json) | Log-rank conjecture | Clear as written |  |
| [TCS-6604](../data/cards/TCS-6604.json) | Fourier Entropy–Influence conjecture | Clear as written |  |
| [TCS-6581](../data/cards/TCS-6581.json) | Mansour’s conjecture | Clear as written |  |
| [TCS-6605](../data/cards/TCS-6605.json) | Aaronson–Ambainis conjecture | Clear as written |  |
| [TCS-5326](../data/cards/TCS-5326.json) | Interactive compression with logarithmic input-length overhead | Clear as written |  |
| [TCS-6450](../data/cards/TCS-6450.json) | Polynomial relation between classical and quantum communication | Clear as written |  |
| [TCS-6664](../data/cards/TCS-6664.json) | Asymptotic Gotsman–Linial conjecture | Clear as written |  |
| [TCS-7219](../data/cards/TCS-7219.json) | Aanderaa–Karp–Rosenberg conjecture | Clear as written |  |
| [TCS-5892](../data/cards/TCS-5892.json) | Constant-factor randomized direct sums for total Boolean functions | Clear as written |  |
| [TCS-6710](../data/cards/TCS-6710.json) | Fixed-player number-on-forehead disjointness exponent | Wording or answer format clarified | One approximating function covers all integer player counts at least two. Each communication exponent fixes its player count. |

### Fine-grained complexity (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6595](../data/cards/TCS-6595.json) | Strong Exponential Time Hypothesis | Shared wording clarified | The same bounded-width SAT encoding specifies malformed-input rejection. The width can depend on the desired exponential saving. |
| [TCS-0557](../data/cards/TCS-0557.json) | Truly subquadratic algorithms for 3SUM | Clear as written |  |
| [TCS-7523](../data/cards/TCS-7523.json) | Subexponential-time Circuit-SAT | Clear as written | Length of the encoded Circuit-SAT instance and gate count occur in different parts of the bound. |
| [TCS-6503](../data/cards/TCS-6503.json) | Online matrix–vector multiplication conjecture | Clear as written |  |
| [TCS-7179](../data/cards/TCS-7179.json) | Truly subquadratic exact edit distance | Wording or answer format clarified | The exponent saving ranges over the full interval from zero (excluded) to one (included), and the formula-length variable uses ordinary notation. |
| [TCS-6596](../data/cards/TCS-6596.json) | Orthogonal Vectors Hypothesis | Clear as written | The refutation needs one exponent saving valid across all fixed dimension coefficients. |
| [TCS-6597](../data/cards/TCS-6597.json) | Algebraic k-Clique Hypothesis | Clear as written |  |
| [TCS-6598](../data/cards/TCS-6598.json) | Min-Plus Convolution Hypothesis | Clear as written |  |
| [TCS-6937](../data/cards/TCS-6937.json) | Randomized APSP hypothesis for polynomial integer weights | Clear as written |  |
| [TCS-6946](../data/cards/TCS-6946.json) | A fine-grained reduction from integer APSP to 3SUM | Clear as written |  |

### Pseudorandomness and derandomization (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0003](../data/cards/TCS-0003.json) | P versus BPP | Clear as written | The comparison is of uniform decision classes with the stated bounded-error convention. |
| [TCS-0026](../data/cards/TCS-0026.json) | L versus BPL | Clear as written |  |
| [TCS-6600](../data/cards/TCS-6600.json) | Optimal explicit pseudorandom generators for read-once branching programs | Clear as written |  |
| [TCS-6699](../data/cards/TCS-6699.json) | AM versus NP | Clear as written |  |
| [TCS-1005](../data/cards/TCS-1005.json) | Unconditional subexponential simulation of BPP | Clear as written |  |
| [TCS-5341](../data/cards/TCS-5341.json) | Pseudorandom generators from hitting-set generators | Clear as written |  |
| [TCS-6879](../data/cards/TCS-6879.json) | Explicit near-optimal vertex expanders | Clear as written |  |
| [TCS-7271](../data/cards/TCS-7271.json) | Two-source extraction at log n plus constant entropy | Clear as written |  |
| [TCS-1015](../data/cards/TCS-1015.json) | Seeded extraction with constant total entropy loss | Clear as written |  |
| [TCS-6693](../data/cards/TCS-6693.json) | Subpolynomial-seed pseudorandom generators for $\mathrm{AC}^{0}[2]$ | Clear as written |  |

### Parameterized complexity and algorithms (12)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6592](../data/cards/TCS-6592.json) | FPT versus $\mathrm{W}[1]$ | Clear as written | One computable parameter factor is allowed. The degree of the polynomial in input size is independent of the parameter. |
| [TCS-6593](../data/cards/TCS-6593.json) | Exponential Time Hypothesis | Shared wording clarified | Polynomial-time rejection applies to malformed strings. The valid-input bound uses the distinct variable count and total encoded length. |
| [TCS-6594](../data/cards/TCS-6594.json) | Set Cover conjecture | Clear as written |  |
| [TCS-6731](../data/cards/TCS-6731.json) | Strictness of the W-hierarchy | Clear as written |  |
| [TCS-6660](../data/cards/TCS-6660.json) | Polynomial kernel for Edge Multiway Cut | Clear as written |  |
| [TCS-6734](../data/cards/TCS-6734.json) | Polynomial compression versus polynomial kernelization | Clear as written |  |
| [TCS-6974](../data/cards/TCS-6974.json) | General Formula-SAT with a fixed exponential saving | Clear as written |  |
| [TCS-7035](../data/cards/TCS-7035.json) | Single-exponential Directed Feedback Vertex Set | Clear as written |  |
| [TCS-7181](../data/cards/TCS-7181.json) | Exact recognition of bounded clique-width | Clear as written |  |
| [TCS-7241](../data/cards/TCS-7241.json) | FPT approximation of twin-width | Clear as written |  |
| [TCS-6728](../data/cards/TCS-6728.json) | Chromatic number in $2^{n}$ time and polynomial space | Clear as written |  |
| [TCS-0734](../data/cards/TCS-0734.json) | Near-logarithmic FPT inapproximability of Set Cover under Gap-ETH | Clear as written |  |

### Approximation algorithms and inapproximability (12)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-7268](../data/cards/TCS-7268.json) | Sliding-scale PCP conjecture | Clear as written |  |
| [TCS-0006](../data/cards/TCS-0006.json) | Unique Games Conjecture | Clear as written | The label alphabet size can depend on the two gap parameters. |
| [TCS-6587](../data/cards/TCS-6587.json) | Constant-factor approximation for Densest k-Subgraph | Clear as written |  |
| [TCS-7160](../data/cards/TCS-7160.json) | Small-Set Expansion Hypothesis | Clear as written |  |
| [TCS-6588](../data/cards/TCS-6588.json) | Polylogarithmic approximation for Directed Steiner Tree | Clear as written |  |
| [TCS-7266](../data/cards/TCS-7266.json) | Constant-factor approximation for uniform Sparsest Cut | Clear as written |  |
| [TCS-7282](../data/cards/TCS-7282.json) | Vertex Cover approximation below factor two | Clear as written |  |
| [TCS-6591](../data/cards/TCS-6591.json) | Constant-factor approximation for Directed Feedback Vertex Set | Clear as written |  |
| [TCS-6659](../data/cards/TCS-6659.json) | Metric k-Median at the coverage-hardness threshold | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-7281](../data/cards/TCS-7281.json) | Unconditional NP-hardness at the Goemans–Williamson Max-Cut threshold | Clear as written |  |
| [TCS-7356](../data/cards/TCS-7356.json) | Four-thirds approximation for metric TSP | Clear as written |  |
| [TCS-6590](../data/cards/TCS-6590.json) | Factor-two subtour-LP gap for asymmetric TSP | Clear as written |  |

### Online algorithms, scheduling and packing (12)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6575](../data/cards/TCS-6575.json) | Deterministic k-server conjecture | Clear as written |  |
| [TCS-7316](../data/cards/TCS-7316.json) | Matroid secretary conjecture | Clear as written |  |
| [TCS-6576](../data/cards/TCS-6576.json) | Square-root-dimensional Euclidean convex body chasing | Clear as written |  |
| [TCS-6638](../data/cards/TCS-6638.json) | Breaking factor two for unrelated-machine makespan | Clear as written |  |
| [TCS-7317](../data/cards/TCS-7317.json) | Squared-logarithmic randomized k-server competitiveness | Clear as written |  |
| [TCS-6577](../data/cards/TCS-6577.json) | Near-optimal dimension dependence in bandit convex optimization | Clear as written |  |
| [TCS-6640](../data/cards/TCS-6640.json) | Constant additive error for one-dimensional bin packing | Clear as written |  |
| [TCS-6676](../data/cards/TCS-6676.json) | Breaking factor two for precedence-constrained makespan | Clear as written |  |
| [TCS-6721](../data/cards/TCS-6721.json) | Additive-one approximation for bin packing | Wording or answer format clarified | A negative answer must also exclude the bounded-error algorithms admitted on the card. |
| [TCS-7473](../data/cards/TCS-7473.json) | Optimal competitive ratio of online bin packing | Wording or answer format clarified | Each ratio above the upper endpoint permits one policy and additive constant for every sequence. Below the lower endpoint, every proposed policy and constant must fail somewhere. |
| [TCS-7478](../data/cards/TCS-7478.json) | Polynomial-time constant approximation for the General Scheduling Problem | Wording or answer format clarified | An impossibility proof must rule out polynomial bit complexity under the stated scheduling assumptions. |
| [TCS-7479](../data/cards/TCS-7479.json) | Optimal prophet-secretary constant | Wording or answer format clarified | Lower bounds give an approaching reward for every instance. Upper bounds can use difficult instances and must cover every policy for them. |

### Average-case analysis (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0012](../data/cards/TCS-0012.json) | Average-case NP hardness from $\mathrm{P} \ne  \mathrm{NP}$ | Clear as written |  |
| [TCS-6656](../data/cards/TCS-6656.json) | Planted clique conjecture | Clear as written |  |
| [TCS-6657](../data/cards/TCS-6657.json) | Computational threshold for tensor PCA | Clear as written |  |
| [TCS-6684](../data/cards/TCS-6684.json) | Computational Kesten–Stigum threshold | Clear as written |  |
| [TCS-7238](../data/cards/TCS-7238.json) | Polynomial-time refutation of random 3-SAT at constant density | Clear as written |  |
| [TCS-6658](../data/cards/TCS-6658.json) | Polynomial smoothed complexity of FLIP for Max-Cut | Clear as written |  |
| [TCS-7378](../data/cards/TCS-7378.json) | Asymptotically optimal algorithms for random three-dimensional assignment | Clear as written |  |
| [TCS-7379](../data/cards/TCS-7379.json) | Polynomial-time exact optimization of random asymmetric TSP | Clear as written |  |
| [TCS-7388](../data/cards/TCS-7388.json) | Average-case optimality of standard Shellsort | Clear as written |  |
| [TCS-7381](../data/cards/TCS-7381.json) | Asymptotic random-order ratio of Best Fit bin packing | Wording or answer format clarified | For Best Fit, lower bounds can use lists with arbitrarily large optimum. Upper bounds cover all sufficiently large optima. The title now names the asymptotic ratio. |

### Sampling, Markov chains and mixing times (11)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6621](../data/cards/TCS-6621.json) | Rapid mixing of Glauber dynamics with $\Delta +2$ colours | Clear as written |  |
| [TCS-6668](../data/cards/TCS-6668.json) | Polynomial mixing of critical three-dimensional Ising dynamics | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-6622](../data/cards/TCS-6622.json) | Kannan–Tetali–Vempala conjecture | Clear as written |  |
| [TCS-6843](../data/cards/TCS-6843.json) | Cutoff for bounded-degree transitive expanders | Clear as written |  |
| [TCS-7480](../data/cards/TCS-7480.json) | Stationary-start cover-time lower bound | Clear as written |  |
| [TCS-7485](../data/cards/TCS-7485.json) | A single hard-core uniqueness threshold on the square lattice | Clear as written |  |
| [TCS-6857](../data/cards/TCS-6857.json) | Polynomial mixing of the self-avoiding-walk pivot chain | Clear as written |  |
| [TCS-7481](../data/cards/TCS-7481.json) | Polynomial mixing at the four-state Potts critical point | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-2861](../data/cards/TCS-2861.json) | Weakly negatively regressive sampling of matroid bases | Clear as written |  |
| [TCS-7404](../data/cards/TCS-7404.json) | Exact uniform spanning-tree sampling in linear time | Wording or answer format clarified | The sampler selects explicit integer-word instructions, pays for each random word and must output the exact distribution. |
| [TCS-6851](../data/cards/TCS-6851.json) | Deterministic approximation scheme for graph cover times | Clear as written |  |

### Counting and enumeration (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6628](../data/cards/TCS-6628.json) | FPRAS for counting perfect matchings | Clear as written |  |
| [TCS-6820](../data/cards/TCS-6820.json) | FP versus #P | Clear as written |  |
| [TCS-6629](../data/cards/TCS-6629.json) | Deterministic FPTAS for the nonnegative permanent | Clear as written |  |
| [TCS-6821](../data/cards/TCS-6821.json) | FP = #P from $\mathrm{P} = \mathrm{NP}$ | Clear as written |  |
| [TCS-1004](../data/cards/TCS-1004.json) | Deterministic relative counting for DNF | Clear as written |  |
| [TCS-7112](../data/cards/TCS-7112.json) | Output-polynomial hypergraph transversal enumeration | Clear as written |  |
| [TCS-7240](../data/cards/TCS-7240.json) | Output-polynomial vertex enumeration | Clear as written |  |
| [TCS-7086](../data/cards/TCS-7086.json) | Incremental polynomial-time binary-matroid circuit enumeration | Clear as written |  |
| [TCS-7488](../data/cards/TCS-7488.json) | Edge-exchange Gray codes for directed spanning trees | Clear as written | The listing ranges over spanning out-arborescences rooted at the specified vertex. |
| [TCS-0805](../data/cards/TCS-0805.json) | Exact counting of linear extensions below base two | Clear as written |  |

### Structural graph theory (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6651](../data/cards/TCS-6651.json) | Hadwiger’s conjecture | Clear as written |  |
| [TCS-6652](../data/cards/TCS-6652.json) | Erdős–Hajnal conjecture | Clear as written |  |
| [TCS-7248](../data/cards/TCS-7248.json) | Tutte’s 5-flow conjecture | Clear as written |  |
| [TCS-2783](../data/cards/TCS-2783.json) | Erdős girth conjecture | Wording or answer format clarified | The definition ties the minimum cycle length of three directly to its length variable. |
| [TCS-6653](../data/cards/TCS-6653.json) | Gyárfás–Sumner conjecture | Clear as written |  |
| [TCS-7216](../data/cards/TCS-7216.json) | Vertex reconstruction conjecture | Clear as written |  |
| [TCS-7218](../data/cards/TCS-7218.json) | List edge-coloring conjecture | Clear as written |  |
| [TCS-7251](../data/cards/TCS-7251.json) | Caccetta–Häggkvist conjecture | Clear as written |  |
| [TCS-6683](../data/cards/TCS-6683.json) | Excluded-grid treewidth exponent | Shared wording clarified | The numerical certificate applies to the infimum exponent in grid side length, including an unattained infimum. |
| [TCS-7289](../data/cards/TCS-7289.json) | Lovász conjecture | Clear as written |  |

### Graph algorithms (14)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6817](../data/cards/TCS-6817.json) | Directed reachability in polynomial time and polylogarithmic space | Clear as written |  |
| [TCS-5969](../data/cards/TCS-5969.json) | Complexity of planar 3-edge-colorability | Clear as written |  |
| [TCS-0519](../data/cards/TCS-0519.json) | Bipartite maximal matching with polynomial-in-degree volume | Clear as written |  |
| [TCS-7222](../data/cards/TCS-7222.json) | Graph isomorphism in polynomial time | Clear as written |  |
| [TCS-6536](../data/cards/TCS-6536.json) | Deterministic linear-time minimum spanning tree | Clear as written | Graph weights support comparisons and the word model handles addresses and indices. The deterministic worst-case target charges both. |
| [TCS-6538](../data/cards/TCS-6538.json) | Almost-linear-time exact maximum matching in general graphs | Clear as written |  |
| [TCS-7525](../data/cards/TCS-7525.json) | Near-linear-time short cycle decomposition | Clear as written |  |
| [TCS-6511](../data/cards/TCS-6511.json) | Deterministic Exact Matching | Clear as written |  |
| [TCS-7228](../data/cards/TCS-7228.json) | Exact directed maximum flow in $O((m+n) \operatorname{polylog} n)$ time | Clear as written |  |
| [TCS-6539](../data/cards/TCS-6539.json) | Almost-linear triangle detection | Clear as written |  |
| [TCS-7341](../data/cards/TCS-7341.json) | Strongly polynomial near-linear negative-weight shortest paths | Clear as written |  |
| [TCS-7263](../data/cards/TCS-7263.json) | Linear-time directed shortest paths with nonnegative real weights | Clear as written |  |
| [TCS-7343](../data/cards/TCS-7343.json) | Deterministic almost-linear vertex connectivity | Clear as written |  |
| [TCS-7348](../data/cards/TCS-7348.json) | Single-exponential exact cut mimicking networks | Clear as written |  |

### Data structures (11)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6498](../data/cards/TCS-6498.json) | Dynamic optimality conjecture | Clear as written | The comparison uses the same initial tree and allows the stated additive term in the optimal cost. |
| [TCS-6540](../data/cards/TCS-6540.json) | Superlogarithmic static cell-probe lower bounds | Clear as written |  |
| [TCS-6586](../data/cards/TCS-6586.json) | Deterministic linear-time static dictionaries | Clear as written |  |
| [TCS-7398](../data/cards/TCS-7398.json) | Polynomial lower bounds for adaptive dynamic data structures | Clear as written |  |
| [TCS-0949](../data/cards/TCS-0949.json) | Superlinear cell-probe lower bounds for succinct Boolean matrix-vector products | Clear as written |  |
| [TCS-7334](../data/cards/TCS-7334.json) | Strong SetDisjointness conjecture | Clear as written |  |
| [TCS-0300](../data/cards/TCS-0300.json) | Logarithmic randomized online labeling | Clear as written |  |
| [TCS-6508](../data/cards/TCS-6508.json) | Deque conjecture | Clear as written |  |
| [TCS-7328](../data/cards/TCS-7328.json) | Log-log amortized decrease-key in standard pairing heaps | Clear as written |  |
| [TCS-7329](../data/cards/TCS-7329.json) | Logarithmic fully retroactive priority queues | Clear as written |  |
| [TCS-7497](../data/cards/TCS-7497.json) | Sorting-bound external-memory breadth-first search | Wording or answer format clarified | A negative I/O bound must be proved for the external-memory task under the hypotheses in the question. |

### Dynamic algorithms (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6625](../data/cards/TCS-6625.json) | Deterministic fully dynamic connectivity with polylogarithmic worst-case updates | Clear as written |  |
| [TCS-6627](../data/cards/TCS-6627.json) | Fully dynamic near-optimal matching with polylogarithmic updates | Clear as written |  |
| [TCS-0478](../data/cards/TCS-0478.json) | Dynamic APSP with edge-linear updates | Clear as written |  |
| [TCS-6626](../data/cards/TCS-6626.json) | Polylogarithmic worst-case updates for exact dynamic minimum spanning forests | Clear as written |  |
| [TCS-6670](../data/cards/TCS-6670.json) | Polylogarithmic maintenance of the exact global minimum cut | Clear as written |  |
| [TCS-7339](../data/cards/TCS-7339.json) | Near-linear incremental topological ordering | Clear as written |  |
| [TCS-7437](../data/cards/TCS-7437.json) | Polynomial-time query outside DynFO | Clear as written |  |
| [TCS-7495](../data/cards/TCS-7495.json) | Worst-case polylogarithmic fully dynamic planarity testing | Wording or answer format clarified | The initial graph is empty, the word instructions are explicit, and the lower-bound criterion covers the stipulated worst-case update model. |
| [TCS-7387](../data/cards/TCS-7387.json) | Fast constant-factor fully dynamic edit distance | Wording or answer format clarified | The two initial strings, charged word instructions and random-word access are explicit. Any extra premise of a negative answer must be established. |
| [TCS-7326](../data/cards/TCS-7326.json) | Worst-case logarithmic dynamic planar convex hulls | Clear as written |  |

### String algorithms and computational biology (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6623](../data/cards/TCS-6623.json) | Polynomial-sample worst-case trace reconstruction | Clear as written |  |
| [TCS-6624](../data/cards/TCS-6624.json) | Constant-factor edit-distance approximation in $O(n\operatorname{polylog} n)$ time | Clear as written |  |
| [TCS-6513](../data/cards/TCS-6513.json) | Constant-factor approximation of the smallest grammar | Clear as written |  |
| [TCS-7235](../data/cards/TCS-7235.json) | Almost-linear-time $(1+\varepsilon)$-approximation of edit distance | Clear as written |  |
| [TCS-6669](../data/cards/TCS-6669.json) | Breaking two for sum-of-pairs multiple sequence alignment | Clear as written |  |
| [TCS-7220](../data/cards/TCS-7220.json) | Truly subquadratic $(1+\varepsilon)$-approximation of edit distance | Clear as written |  |
| [TCS-7322](../data/cards/TCS-7322.json) | Factor-two approximation for shortest common superstring | Clear as written |  |
| [TCS-7367](../data/cards/TCS-7367.json) | Text-to-pattern Hamming distances below the square-root barrier | Clear as written | The machine must always return correct Hamming distances. Its running time is measured as specified for a Las Vegas algorithm. |
| [TCS-7374](../data/cards/TCS-7374.json) | Almost-quadratic unweighted tree edit distance | Wording or answer format clarified | An assumption-based lower bound has a proof obligation for the additional assumption in the unweighted static problem. |
| [TCS-7375](../data/cards/TCS-7375.json) | Fully functional suffix trees in BWT-run-linear total space | Clear as written |  |

### Game theory, social choice and fair division (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0011](../data/cards/TCS-0011.json) | Existence of complete EFX allocations for additive valuations | Clear as written |  |
| [TCS-6632](../data/cards/TCS-6632.json) | Constant-factor universally truthful auctions for submodular bidders | Clear as written |  |
| [TCS-6674](../data/cards/TCS-6674.json) | Constant-factor truthful-in-expectation scheduling | Clear as written |  |
| [TCS-7507](../data/cards/TCS-7507.json) | Constant-factor truthful subadditive combinatorial auctions | Wording or answer format clarified | A lower bound conditional on a complexity hypothesis resolves the unconditional auction question only with a proof of the hypothesis. |
| [TCS-7510](../data/cards/TCS-7510.json) | Black-box conversion to dominant-strategy truthfulness without expected-welfare loss | Clear as written |  |
| [TCS-0056](../data/cards/TCS-0056.json) | Universal maximin-share approximation for additive goods | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-6633](../data/cards/TCS-6633.json) | Polynomial query complexity of exact envy-free cake cutting | Clear as written |  |
| [TCS-7508](../data/cards/TCS-7508.json) | Constant price of stability for undirected network design | Clear as written |  |
| [TCS-0571](../data/cards/TCS-0571.json) | Pure positional Nash equilibria in reachability games | Clear as written |  |
| [TCS-6634](../data/cards/TCS-6634.json) | Randomized metric distortion in social choice | Shared wording clarified | The numerical rule applies to the optimal distortion, and the local social-cost inequality also covers optimum zero. |

### Algebraic algorithms (12)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-7363](../data/cards/TCS-7363.json) | $\exists\mathbb{R}$ versus $\mathrm{NP}$ | Clear as written |  |
| [TCS-0007](../data/cards/TCS-0007.json) | Matrix multiplication exponent two | Clear as written |  |
| [TCS-7174](../data/cards/TCS-7174.json) | Logarithmic exponent of integer multiplication | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-7113](../data/cards/TCS-7113.json) | Derandomizing polynomial identity testing | Clear as written |  |
| [TCS-6614](../data/cards/TCS-6614.json) | Deterministic polynomial-time factorization over finite fields | Clear as written |  |
| [TCS-6641](../data/cards/TCS-6641.json) | Word problem for one-relation monoids | Clear as written |  |
| [TCS-0055](../data/cards/TCS-0055.json) | Sum-of-square-roots problem | Clear as written |  |
| [TCS-6615](../data/cards/TCS-6615.json) | Polynomial-time finite-group isomorphism in the Cayley-table model | Clear as written |  |
| [TCS-7223](../data/cards/TCS-7223.json) | Linear-size circuits for integer multiplication | Clear as written |  |
| [TCS-4949](../data/cards/TCS-4949.json) | Tensor decomposition at Kruskal’s uniqueness threshold | Clear as written |  |
| [TCS-0047](../data/cards/TCS-0047.json) | Exact Kronecker-polytope membership in polynomial time | Clear as written |  |
| [TCS-7224](../data/cards/TCS-7224.json) | Polynomial-time computation of addition-chain length | Wording or answer format clarified | An assumption used in a negative answer for one target integer must be established for the card’s deterministic bit-time question. |

### Algebraic complexity (12)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0005](../data/cards/TCS-0005.json) | VP versus VNP | Clear as written |  |
| [TCS-6888](../data/cards/TCS-6888.json) | Superpolynomial arithmetic formula lower bounds | Clear as written |  |
| [TCS-6611](../data/cards/TCS-6611.json) | Permanent versus determinant | Clear as written |  |
| [TCS-6612](../data/cards/TCS-6612.json) | VP versus VBP over the complex numbers | Clear as written | The algebraic computation model and underlying field are fixed for the family comparison. |
| [TCS-6613](../data/cards/TCS-6613.json) | Polynomial-size arithmetic formulas for the determinant | Clear as written |  |
| [TCS-6666](../data/cards/TCS-6666.json) | Shub–Smale $\tau$-conjecture | Clear as written |  |
| [TCS-6895](../data/cards/TCS-6895.json) | Explicit three-dimensional tensors of superlinear rank | Clear as written |  |
| [TCS-7262](../data/cards/TCS-7262.json) | Strassen’s asymptotic rank conjecture | Clear as written |  |
| [TCS-7321](../data/cards/TCS-7321.json) | $\mathrm{P}_{\mathbb R}$ versus $\mathrm{NP}_{\mathbb R}$ | Clear as written |  |
| [TCS-1058](../data/cards/TCS-1058.json) | Explicit rigidity at rank n over log log n | Clear as written |  |
| [TCS-6890](../data/cards/TCS-6890.json) | Superpolynomial noncommutative circuit lower bounds | Clear as written |  |
| [TCS-1101](../data/cards/TCS-1101.json) | VP factor closure in positive characteristic | Clear as written |  |

### Lattices and computational number theory (11)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6551](../data/cards/TCS-6551.json) | Unleveled fully homomorphic encryption from LWE alone | Wording or answer format clarified | LWE is the premise of the implication being asked about. A further assumption used in a refutation incurs its own proof obligation. |
| [TCS-6571](../data/cards/TCS-6571.json) | Hilbert’s tenth problem over the rationals | Clear as written |  |
| [TCS-6617](../data/cards/TCS-6617.json) | Integer factorization in randomized polynomial time | Clear as written |  |
| [TCS-6618](../data/cards/TCS-6618.json) | Prime-field discrete logarithms in randomized polynomial time | Clear as written |  |
| [TCS-6667](../data/cards/TCS-6667.json) | Polynomial-time, polynomial-factor approximation of Euclidean SVP | Clear as written |  |
| [TCS-6620](../data/cards/TCS-6620.json) | Vinogradov’s least quadratic nonresidue conjecture | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-7169](../data/cards/TCS-7169.json) | Exact Euclidean SVP in BQP | Clear as written |  |
| [TCS-7265](../data/cards/TCS-7265.json) | Deterministic polynomial-time construction of a prime of a given bit length | Clear as written |  |
| [TCS-0651](../data/cards/TCS-0651.json) | Deterministic NP-hardness reductions for Euclidean SVP | Clear as written |  |
| [TCS-6619](../data/cards/TCS-6619.json) | Exact Euclidean SVP in single-exponential time and polynomial space | Clear as written |  |
| [TCS-6864](../data/cards/TCS-6864.json) | Classical ideal-SVP hardness of ring-LWE in power-of-two cyclotomic rings | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |

### Coding and information theory (14)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-7454](../data/cards/TCS-7454.json) | Efficient split-state non-malleable codes approaching capacity | Wording or answer format clarified | Each encoder output is a pair of shares. For each pair of tampering functions the same simulator distribution must work for every message. |
| [TCS-1010](../data/cards/TCS-1010.json) | Optimal asymptotic binary rate–distance tradeoff | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-6606](../data/cards/TCS-6606.json) | Capacity of the two-user Gaussian interference channel | Glossary links edited | Replaced the reference to exponential-time complexity classes with the numerical-answer convention. |
| [TCS-6665](../data/cards/TCS-6665.json) | Capacity of the general broadcast channel | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-6584](../data/cards/TCS-6584.json) | Li–Li conjecture | Clear as written |  |
| [TCS-7210](../data/cards/TCS-7210.json) | Capacity of the general two-user interference channel | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-7267](../data/cards/TCS-7267.json) | Binary codes beyond the Gilbert–Varshamov bound | Clear as written |  |
| [TCS-1020](../data/cards/TCS-1020.json) | Polynomial-length constant-query locally decodable codes | Clear as written |  |
| [TCS-6608](../data/cards/TCS-6608.json) | Decidability of unconditional entropy inequalities | Clear as written |  |
| [TCS-7215](../data/cards/TCS-7215.json) | Computability of graph Shannon capacity | Clear as written |  |
| [TCS-0013](../data/cards/TCS-0013.json) | Efficient explicit constant-rate tree codes | Clear as written |  |
| [TCS-4524](../data/cards/TCS-4524.json) | Positive-rate binary codes against adversarial deletions | Glossary links edited | Linked the shared numerical-answer rule for this constant. |
| [TCS-4968](../data/cards/TCS-4968.json) | Do nonlinear binary codes have a strictly better asymptotic rate? | Clear as written |  |
| [TCS-7214](../data/cards/TCS-7214.json) | Rate–distortion tradeoff for distributed lossy source coding | Glossary links edited | Linked the shared numerical-answer rule for this function. |

### Property testing and distribution learning (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6630](../data/cards/TCS-6630.json) | Effective classification of polynomially testable hereditary graph properties | Clear as written |  |
| [TCS-1033](../data/cards/TCS-1033.json) | Polynomial testability versus distance estimation | Clear as written |  |
| [TCS-1029](../data/cards/TCS-1029.json) | Sharp graph-removal bounds for fixed patterns | Clear as written |  |
| [TCS-0848](../data/cards/TCS-0848.json) | Polynomial-query submodularity testing | Clear as written |  |
| [TCS-4376](../data/cards/TCS-4376.json) | Planar graphs from local neighborhoods | Clear as written |  |
| [TCS-7384](../data/cards/TCS-7384.json) | Polynomial-query adaptive tolerant monotonicity testing | Clear as written |  |
| [TCS-7385](../data/cards/TCS-7385.json) | Efficient black-box testing of high-dimensional convexity | Glossary links edited | Removed the reference to exponential-time complexity classes from a use of the exponential function or an exponential quantity. |
| [TCS-7396](../data/cards/TCS-7396.json) | Linear-query lower bound for sparse binary matrix rank estimation | Clear as written |  |
| [TCS-0672](../data/cards/TCS-0672.json) | Efficient characterization of instance-optimal identity testing | Clear as written |  |
| [TCS-3906](../data/cards/TCS-3906.json) | Linear-in-state-count symmetric Markov-chain identity testing | Clear as written |  |

### Constraint satisfaction (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-6635](../data/cards/TCS-6635.json) | Finite-domain promise CSP dichotomy | Clear as written |  |
| [TCS-6637](../data/cards/TCS-6637.json) | Constant-colour polynomial-time colouring of 3-colourable graphs | Clear as written |  |
| [TCS-6636](../data/cards/TCS-6636.json) | Bodirsky–Pinsker conjecture | Clear as written |  |
| [TCS-6675](../data/cards/TCS-6675.json) | Search-to-decision equivalence for finite promise CSPs | Clear as written |  |
| [TCS-1807](../data/cards/TCS-1807.json) | Dichotomy for finite-domain restricted CSPs | Clear as written |  |
| [TCS-6748](../data/cards/TCS-6748.json) | Boolean decision-Holant dichotomy | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-7116](../data/cards/TCS-7116.json) | Universal representation of NP by $\omega$-categorical CSPs | Clear as written |  |
| [TCS-1555](../data/cards/TCS-1555.json) | VCSP tractability over the countable random graph | Clear as written |  |
| [TCS-0441](../data/cards/TCS-0441.json) | Characterizing CSP languages with linear non-redundancy | Glossary links edited | Linked the shared numerical-answer rule for this function. |
| [TCS-3678](../data/cards/TCS-3678.json) | Polynomial-time tractability testing for core crisp CSP languages | Clear as written |  |

### Database theory (10)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-0492](../data/cards/TCS-0492.json) | Conjunctive-query containment under bag semantics | Clear as written |  |
| [TCS-6645](../data/cards/TCS-6645.json) | Constant-delay conjunctive-query classification | Clear as written | The input models for classifying a query and enumerating its results have separate resource requirements. |
| [TCS-7512](../data/cards/TCS-7512.json) | Dichotomy for consistent query answering under primary keys | Clear as written | The allowed primary keys and class of queries determine the domain of the dichotomy. |
| [TCS-7513](../data/cards/TCS-7513.json) | Dichotomy for deletion resilience of relational queries | Clear as written | The dichotomy ranges over every fixed union of conjunctive queries. A conditional lower bound alone does not refute it. |
| [TCS-6680](../data/cards/TCS-6680.json) | Decidability of conjunctive-query entailment in SROIQ | Clear as written | Both finite and infinite models count. Query atoms may use non-simple roles. |
| [TCS-0488](../data/cards/TCS-0488.json) | Computability of entropic query-size bounds | Clear as written |  |
| [TCS-0494](../data/cards/TCS-0494.json) | BDD/FC conjecture | Clear as written |  |
| [TCS-0482](../data/cards/TCS-0482.json) | Linear-round convergence over stable semirings | Clear as written |  |
| [TCS-0505](../data/cards/TCS-0505.json) | Uniform reliability of homomorphism-closed queries | Clear as written |  |
| [TCS-6380](../data/cards/TCS-6380.json) | Fractional-edge-cover load for general-message parallel joins | Clear as written | The load and number of communication rounds are measured in the specified general-message parallel model. |

### Miscellaneous (9)

| Card | Problem | Review outcome | Finding |
| --- | --- | --- | --- |
| [TCS-7290](../data/cards/TCS-7290.json) | Sunflower conjecture | Clear as written |  |
| [TCS-7177](../data/cards/TCS-7177.json) | $1/3$–$2/3$ conjecture | Clear as written |  |
| [TCS-7514](../data/cards/TCS-7514.json) | Frankl's union-closed sets conjecture | Clear as written |  |
| [TCS-7515](../data/cards/TCS-7515.json) | Hadamard matrices of every order divisible by four | Clear as written |  |
| [TCS-7520](../data/cards/TCS-7520.json) | Rota's basis conjecture for matroids | Clear as written |  |
| [TCS-7516](../data/cards/TCS-7516.json) | Asymptotic exponent of the largest cap set | Wording or answer format clarified | Both endpoints of a midpoint certificate can be rational, as required by the rational answer format. |
| [TCS-7521](../data/cards/TCS-7521.json) | Feige's small-deviation conjecture | Clear as written |  |
| [TCS-7518](../data/cards/TCS-7518.json) | Nivat's conjecture on rectangular pattern complexity | Clear as written | A period is a nonzero lattice translation of the entire configuration. |
| [TCS-7517](../data/cards/TCS-7517.json) | Lonely runner conjecture | Clear as written | The normalized speeds and the distance to the nearest integer are specified for every runner. |
