# TCS-0557 · Truly subquadratic integer 3SUM

TCS500 asks whether one exponent saving works for every fixed polynomial input universe. Given three lists, the algorithm decides whether some entry from the first plus an entry from the second equals an entry from the third. A Las Vegas algorithm may draw random words, must always answer correctly when it stops, and must meet a worst-case expected-time bound. [TCS500 statement and machine conventions](https://vaclavrozhon.github.io/atlas/index.html#TCS-0557)

[Card.lean](Card.lean) gives the Lean proposition for the full benchmark question. [Pilot.lean](Pilot.lean) proves how an existing solver decides the three-list predicate on Big O Speedrun's machine. The outstanding proof connects that execution to the TCS500 machine, including its initialization and cost. [WidthBridge.lean](WidthBridge.lean) proves that the conversion needs only the known universe exponent, the three lists and the native word width. [Machine conventions](Machine.md)

## Proposed three-list wording

> Given three lists of at most $n$ signed integers of magnitude at most $n^B$, decide whether $a+b=c$ for one value from each prescribed list. For every fixed $B\ge1$, can a deterministic word algorithm do so in $O(n^{2-\varepsilon})$ total steps, for a single $\varepsilon>0$ independent of $B$? It may choose one fixed integer word-width multiplier $L_B$, so each word has $W=L_B\lceil(B+3)\log_2(n+1)\rceil$ bits. The algorithm may first stream the three raw arrays into the word RAM’s initially empty memory. Count the streaming operations, including all input reads and memory writes, and then every RAM instruction through its decision.

The answer is yes with $\varepsilon=1/1250$. The three-list predicate, repeated values, classification by the original size parameter and polynomial input universe agree with the catalog. Two model choices change. The algorithm chooses a fixed multiplier for the word width, and a streaming stage with its own input ports initializes the solver’s memory. The proof uses a deterministic program, which also meets a Las Vegas time guarantee on this composed machine. [Charged streaming theorem](ChargedStream.lean) · [Application of the authors’ proved solver](AdoptedProof.lean)

The stream stage begins with the lengths and the original integers, with a separate read cursor for each list and one write cursor into fresh RAM. It measures $W$ by doubling the word one until it wraps to zero. The finite program knows the constants $L_B$ and $B$ and performs ordinary unsigned division and a shift to recover the padding size $M$. Lean proves $n<M\le2n$ even if every list is empty. Each list element is read, tagged using word multiplication and addition, and written once. The stage also writes every padding word and backpatches the length header in cell zero from the final cursor. Untouched addresses are zero.

For $m$ total entries, the charged instruction count is $9m+5M+4W+30$. This includes every scan test, cursor advance, counter update, the width loop and the stage handoff. Lean checks that the emitted words agree with the upstream input, the header and addresses are representable, the program halts with the three-list verdict, and the sum of both stage costs is $O(n^{1.9992})$. The constants can depend on $B$. The declaration `ChargedStream.ofPublished` proves the transfer and `Adopted.chargedThreeListSolution` supplies the published theorem. Compiling both stages to the single exact-width machine in the current catalog remains a separate formalization task.

## Exact one-list wording for Prove2Me

> Given an array of $N$ signed integers, decide whether three pairwise distinct positions hold values whose sum is zero as an equality of integers. Is there a constant $0<\varepsilon<1$ such that, for every fixed integer $\kappa\ge0$, a finite deterministic word-RAM program decides this in $O(N^{2-\varepsilon})$ instructions on all arrays with entries of absolute value at most $N^\kappa$? For each $\kappa$, the program and constants may be chosen once. The same program must work at every width $W\ge b(\lfloor\log_2 N\rfloor+1)$ for a fixed $b$. The initial memory holds $N$ followed by the array. Addition, subtraction, multiplication, indirect memory access, branching and halting use the instruction semantics pinned below. Every executed instruction counts.

The published witness gives $\varepsilon=1/1250$ and running time $O(N^{1.9992})$. Its input is the ordinary one-list array, so any sorting or preprocessing the algorithm performs is included. The original TCS500 card instead starts with three lists, fixes the word width in advance and permits Las Vegas expected time. This proposal keeps the question about a uniform polynomial saving for polynomial-universe integer 3SUM. The published theorem includes $N=0,1,2$ and the program rejects on those lengths. [Original card](https://vaclavrozhon.github.io/atlas/index.html#TCS-0557) · [Published one-list theorem](https://prove2.me/theorems/07f62b7b-6f72-4cec-a1fd-eed6348830bf)

[Adopted.lean](Adopted.lean) defines the proposed question and proves that the published bound witnesses it. Its `published_type` theorem checks by definitional equality that the expected certificate has exactly the authors' statement. [AdoptedProof.lean](AdoptedProof.lean) imports the authors’ actual proof and supplies it to these lemmas. `TCS500.ThreeSum.Adopted.solution` is the unconditional proof of the proposed question. `encodedThreeListSolution` is the separately named corollary about three lists already supplied in the padded, tagged representation; its time bound starts with that array in memory.

**Verification.** Prove2Me records Kunal Marwaha’s submission of the exact 1.9992 theorem as accepted. Big O Speedrun independently rebuilt the authors’ proof and reports acceptance by Comparator, the Lean kernel and nanoda. Its logs cover the exact theorem and source revision used in `AdoptedProof.lean`. The local source check matched the downloaded log hash, the accepted solution hash and the frozen statement bytes. The local kernel checks cover `Adopted.lean`, `ChargedStream.lean` and the original pilot modules. The full dependency build for `AdoptedProof.lean` has not been repeated locally. [Accepted submission](https://prove2.me/submissions/25f6d0e8-f754-4566-953f-4f42d2881dc9) · [Archived accepted source](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Solutions/hex_07/hex_f6/Sol_TrulySubquadratic3SUM_threeSum.lean) · [Independent verification receipt](https://bigospeedrun.com/receipts/anthropic-comparator-receipt)

## Three-list reduction

Big O Speedrun uses Anthropic's one-list formulation. Its theorem at exponent 1.9992 has an existing proof and a Prove2Me entry in Lean 4.33.1 under the declaration `TrulySubquadratic3SUM.threeSum`. Its preamble imports `Definitions.Def_TrulySubcubicAPSP_SourceSpecification`. The theorem type is `EndStatement.ThreeSum.SolvedInTime 1.9992`. [Prove2Me theorem](https://prove2.me/theorems/07f62b7b-6f72-4cec-a1fd-eed6348830bf) · [Big O Speedrun 3SUM](https://bigospeedrun.com/3sum) · [Upstream proof declaration](https://github.com/anthropics/formal-math/blob/e1a4e6508154ea59f030480661590a9fe3018011/3sum-apsp/ThreeSumApsp/Statements/EndStatement.lean#L42-L45)

The following declarations are in `TCS500.ThreeSum`.

| Theorem | What Lean checks |
| --- | --- |
| `encode_correct` | Tag the three lists using $8a+1$, $8b+2$ and $-8c-3$. Three distinct positions of the concatenation sum to zero exactly when the original instance has $a+b=c$. Reduction modulo eight forces one term of each kind, including when the lists contain repeated values. |
| `padded_correct` | Multiply the tagged entries by four and append $n$ copies of one. A triple using padding has nonzero residue modulo four. This preserves the answer, including for empty lists. |
| `padded_length`, `padded_magnitude` | The padded size $N$ satisfies $n\le N\le4n$. For $n\ge2$ and original magnitudes at most $n^B$, the new magnitudes are at most $N^{B+6}$. Padding also covers instances whose three lists are much shorter than $n$. |
| `run_upstream` | Given a proof of the upstream solver theorem for exponent $r$, there is one deterministic upstream program and one time bound per $B$. On the padded input it halts with the correct three-list verdict. Its running time satisfies the upstream integer-power formulation of $O(n^r)$ in the original size parameter. |
| `wide_enough` | If a native word has $w$ bits and $n<2^w$, a virtual word made of $3b+1$ native words meets the solver's threshold $b(\lfloor\log_2N\rfloor+1)$. The number of words depends only on the upstream constant $b$. |

The TCS500 input gives the three list lengths. Its upper bound $n$ may be larger than every list. The bridge computes the padding size solely from $B$ and the native width $w$ as $M=2^{\lfloor(w-1)/(B+3)\rfloor+1}$. Lean proves that $M$ is the smallest power of two strictly above $n$, so $n<M\le 2n$ and $M$ fits in one native word. The theorem `RAM.run_from_native_width` uses this $M$ to instantiate the upstream solver. It gives the correct three-list verdict at the same exponent in $n$, choosing virtual words of exactly $3b+1$ native words.

## Remaining machine proof

The upstream execution in `run_upstream` starts with all converted data in memory. TCS500 starts with the three input lists and their lengths. A complete transfer must determine the width in counted instructions, construct the padded array in counted instructions on the specified native machine, simulate arithmetic and indirect addressing on virtual words, and bound the total native cost. The compiler also has to map the upstream program's fixed integer addresses and signed indirect addresses into TCS500's finite word-addressed memory.

The width lemma supplies a constant number of limbs for each virtual word. A possible representation for sparse virtual memory is a binary trie indexed by the bits of a virtual address. A proof would have to bound the occupied native cells, charge every lookup and allocation, and show that any logarithmic slowdown still leaves one positive exponent saving independent of $B$. A deterministic implementation then gives a Las Vegas witness by ignoring the random instruction. These facts about the native implementation are open obligations in this pilot.

## Source and verification

[EndStatement.lean](EndStatement.lean) is an exact copy of Anthropic's source at commit `e1a4e6508154ea59f030480661590a9fe3018011`. Its SHA-256 digest is `4291e3f05781cea42f9d672ff73ceac1f6d1a0c3021038e94372fa8f7e1ad987`. It contains the machine and problem definitions. The published solver proof lives in Anthropic's larger formalization. `run_upstream` takes that theorem as an explicit parameter. [Pinned upstream source](https://github.com/anthropics/formal-math/blob/e1a4e6508154ea59f030480661590a9fe3018011/3sum-apsp/EndStatement.lean) · [Apache license](LICENSE-Anthropic) · [Upstream notice](NOTICE-Anthropic)

To check the input reduction locally with Lean in this directory, run

```sh
builddir=$(mktemp -d)
lean -o "$builddir/EndStatement.olean" EndStatement.lean
LEAN_PATH="$builddir" lean -o "$builddir/Pilot.olean" Pilot.lean
LEAN_PATH="$builddir" lean -o "$builddir/Card.olean" Card.lean
LEAN_PATH="$builddir" lean -o "$builddir/WidthBridge.olean" WidthBridge.lean
```

The four original modules above compile with Lean 4.33.1 (the published theorem’s version) and 4.30.0. They use Lean's standard library. The axiom report for `RAM.run_from_native_width` lists `propext`, `Classical.choice` and `Quot.sound`.

To check the adopted questions locally, add these commands to the sequence above.

```sh
LEAN_PATH="$builddir" lean -o "$builddir/Adopted.olean" Adopted.lean
LEAN_PATH="$builddir" lean -o "$builddir/ChargedStream.olean" ChargedStream.lean
```

[check-proof-sources.py](check-proof-sources.py) verifies the two public proof records using Python’s standard library. To rebuild the complete unconditional proofs, use a checkout of the authors’ pinned revision and run the supplied helper. It builds the proof module, compiles the adapters, and audits the axioms of the published bound, the one-list solution, and both three-list corollaries.

```sh
git clone https://github.com/anthropics/formal-math.git
git -C formal-math checkout --detach e1a4e6508154ea59f030480661590a9fe3018011
./check-upstream.sh formal-math
```
