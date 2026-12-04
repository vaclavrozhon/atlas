# TCS-7314 · Komlós conjecture

**Yes, with $C=36$.** The local theorem `TCS500.Komlos.viaDahia` proves the benchmark's positive answer for every admissible real matrix. It uses Gabriel Dahia's formalization of the elementary proof by Sankeerth Rao Karingula and Shachar Lovett, already accepted on Prove2Me. [Benchmark card](https://vaclavrozhon.github.io/atlas/index.html#TCS-7314) · [Paper](https://arxiv.org/abs/2609.20979) · [Accepted proof](https://prove2.me/submissions/92f578cd-393a-4970-8acd-a02be60067dc)

## What the matrix statement says

[KomlosCard.lean](KomlosCard.lean) declares `TCS500.Komlos.P`. First choose one positive real constant $C$. For every pair of positive dimensions $m,n$, take any real $m\times n$ matrix $A$ whose columns each satisfy $\sum_i A_{ij}^2\le 1$. There must be one vector $x$ with every coordinate equal to $1$ or $-1$ such that every row satisfies $|\sum_j A_{ij}x_j|\le C$. Bounding each row is equivalent to the benchmark's bound on their maximum because $m>0$. The same choice of $x$ serves all rows. The claim concerns existence and places no computational restrictions on $A$ or $x$. [Pinned benchmark data](https://github.com/vaclavrozhon/atlas/blob/8e150bfe9627a1ecbc85ea437ff92637881c4360/selected-green.json)

## Reuse from Prove2Me

The published card `Komlos.komlos_conjecture` is marked **Proved**. Its definition `KomlosBound K` quantifies over a family of Euclidean vectors indexed by columns. Coordinate $i$ of vector $j$ is the matrix entry $A_{ij}$. Its norm condition is the square root of the sum of squared column entries. Its sign vector is real-valued with the same two allowed values. Its bound $K$ is independent of the dimensions and its row inequality differs only in the order of real multiplication. [Platform theorem](https://prove2.me/theorems/22be6be2-94e7-47b4-86c2-d6c868541e6c) · [Platform definitions](https://prove2.me/theorems/34c71be8-f640-40f2-9d4d-a7bb329aa93f)

The platform also allows zero dimensions and states existence of a real $K$ without a separate positivity hypothesis. For the benchmark one restricts to positive dimensions and can take $C=\max(1,K)$. In the other direction, a zero row count gives a vacuous row condition, and a zero column count gives a signed sum of zero. The accepted platform proof already supplies the positive witness $36$.

[DahiaMatrixProof.lean](DahiaMatrixProof.lean) keeps the proof through `discrepancy_le_of_forall_sum_sq_le_one_fin`, the finite-matrix theorem used by the accepted proof. The final lines extract a single signing realizing the discrepancy bound, unfold its row interpretation and apply it directly to `P`. The original bundle targets Lean 4.33.1. The 4.30 port narrows the imports, spells the older Finsupp lemma `embDomain_notin_range` with its arguments, and supplies an explicit identity proof for a finite-set inclusion. The original copyright and license accompany the port. [Pinned accepted source](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Solutions/hex_22/hex_be/Sol_Komlos_komlos_conjecture.lean) · [Dahia's original project](https://github.com/gdahia/Komlos/tree/d802857449234318d557361b1dbb0a27e0258528) · [Upstream CI](https://github.com/gdahia/Komlos/actions/runs/35320354586/job/105521250415)

## Verification

On December 2, 2026 the package's `lake build` succeeded with Lean 4.30.0 and Mathlib commit `c5ea00351c28e24afc9f0f84379aa41082b1188f`. It compiled the matrix card and the complete proof. The dependency check fails on any axiom outside the three standard axioms. Lean’s standalone kernel replay of the compiled matrix proof also passed. The compiler printed

```text
'TCS500.Komlos.viaDahia' depends on axioms: [propext, Classical.choice, Quot.sound]
```

To reproduce from this directory, use the included toolchain pin and Lake manifest.

```sh
awk '/^import Mathlib[.]/ {print $2}' KomlosCard.lean DahiaMatrixProof.lean | sort -u | xargs lake exe cache get
lake build
lake env leanchecker -v DahiaMatrixProof
```

## The authors' stronger bound

The TCS500 solution assessment credits the paper by Shengtao Guo, Ethan X. Fang and Junwei Lu. Their Lean theorem `Komlos.komlos` supplies a strict bound of $3\sqrt{2\pi}$ and covers zero dimensions. The independently checked adapter `ofGuoFangLu` specializes to positive dimensions, reads $v_j(i)=A_{ij}$, commutes the scalar factors and weakens the strict inequality. [Authors' theorem at the pinned commit](https://github.com/junwei-lu/Komlos/blob/ec64f1bcda0661b55f864627ba7e4be0fb815ac0/Komlos/Main.lean#L60-L66) · [Paper](https://arxiv.org/abs/2609.11189)

[KomlosProof.lean](KomlosProof.lean) applies this adapter to the imported authors' theorem. [check-authors.sh](check-authors.sh) fetches their pinned project, builds the proof and compiles [KomlosAudit.lean](KomlosAudit.lean) against Lean 4.33.0 and Mathlib `db584cd6d46c92f209a44c0f1c829460d327499d`. The full build of this second proof remains unverified locally. The checked $C=36$ result above is independent of it.

```sh
./check-authors.sh
```
