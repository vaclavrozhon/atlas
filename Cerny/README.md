# Černý conjecture

Every synchronizing complete deterministic automaton on $n$ states has a reset word of length at most $(n-1)^2$. A reset word sends every starting state to a single common state. The conjecture is open. [TCS500 card TCS-6558](https://vaclavrozhon.github.io/atlas/index.html#TCS-6558)

[Statement.lean](Statement.lean) defines the proposition `TCS500.Cerny.Statement`. A positive solution proves this proposition. A negative solution proves its negation, for example by exhibiting a synchronizing automaton and ruling out every word up to the bound.

## How the statement matches the card

The definition quantifies over every positive state count `n`, every positive alphabet size `k`, and every total transition function `Fin n → Fin k → Fin n`. Numbering the states and letters preserves word lengths and transitions. A left fold reads the letters in input order. The starting state ranges over all states, and the common final state may depend on the word. Synchronization is the hypothesis that some reset word exists. The conclusion bounds the number of letters.

Google DeepMind's Formal Conjectures already contains a Lean statement and reset-word predicates built on Mathlib's `DFA.evalFrom`. This pilot uses the same state-by-state test for a reset word. The upstream conjecture allows arbitrary alphabet types. TCS500 specifies finite nonempty alphabets, so the card explicitly quantifies their size. The extra start and acceptance fields in Mathlib's DFA play no role in synchronization. This module needs only Lean core and can be checked independently of upstream's open theorem. [Formal Conjectures statement](https://github.com/google-deepmind/formal-conjectures/blob/d8d031d4998c78575159ccab9a7a9e95ce043883/FormalConjectures/Wikipedia/CernyConjecture.lean) · [Synchronization predicates](https://github.com/google-deepmind/formal-conjectures/blob/d8d031d4998c78575159ccab9a7a9e95ce043883/FormalConjecturesForMathlib/Computability/DFA.lean) · [Mathlib DFA](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Computability/DFA.html)

## Checked examples

[Examples.lean](Examples.lean) proves that the empty word attains the zero bound for every one-state automaton. For a three-state automaton whose first letter cycles the states and whose second sends state 2 to 0, it proves that `[1, 0, 0, 1]` resets the automaton. Exhausting the words of lengths zero through three proves that all shorter words fail. The bound $(3-1)^2=4$ is attained on this example.

To check both modules with Lean on your path, run these commands from the directory that contains `Cerny/`.

```sh
builddir=$(mktemp -d)
mkdir "$builddir/Cerny"
lean -o "$builddir/Cerny/Statement.olean" Cerny/Statement.lean
LEAN_PATH="$builddir" lean -o "$builddir/Cerny/Examples.olean" Cerny/Examples.lean
```

## Prove2Me hosting

[Hosting/problem.json](Hosting/problem.json) contains one proposed open problem in Prove2Me's submission format, pinned to Lean 4.33.1 and Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. It imports the published module `Definitions.Def_SyncPrefix_Huffman_Automata`, whose name is confirmed by an import in the mission's complexity definitions. The proposed theorem uses the generic synchronization predicates for every finite nonempty alphabet. [Published automaton definitions](https://prove2.me/theorems/eb0e642b-e332-462b-b5e3-06d5cf5bba6f) · [Downstream import](https://prove2.me/theorems/b8f31150-6008-4a23-a1fb-a59efbcfa3c3) · [Submission format](https://github.com/prove2me/prove2me_workspace/blob/main/references/contribute.md)

The imported `run` uses `word.foldl step start`, so the leftmost letter acts first and every next letter acts on the resulting state. Its `IsSyncWord` fixes one target before quantifying over all starting states. Its `IsSynchronizing` asks for at least one such word. With these definitions unfolded, the proposed theorem has the same type as `TCS500.Cerny.Statement`. The platform can try to prove it or disprove it.

On December 6, 2026, the full hosting check compiled the public JSON theorem with Lean 4.33.1 and the original Formalpedia module, including its complete `import Mathlib` dependency tree. Its `Iff.rfl` proof identifies the hosted statement with `TCS500.Cerny.Statement`. Lean reported `propext` for this equivalence. The open-problem template produced the expected `sorry` warning. Prove2Me server acceptance remains unverified. [Verified public payload](https://raw.githubusercontent.com/vaclavrozhon/atlas/e6b2b6c1eb77bfab563682ea27a2546dff8e2945/Cerny/Hosting/problem.json) · [Check script](Hosting/check.py)

To replay the full Černý and EFX checks, start in the directory containing both pilots. A fresh Mathlib checkout selects the hosting toolchain through its own `lean-toolchain` file.

```sh
atlas_repo="$PWD"
hosting_dir=$(mktemp -d)
git clone --filter=blob:none https://github.com/leanprover-community/mathlib4.git "$hosting_dir/mathlib"
cd "$hosting_dir/mathlib"
git checkout --detach 0df444a360eaa60ab8c11dca51a86af692955474
lake exe cache get Mathlib
lake env python3 "$atlas_repo/Cerny/Hosting/check.py" --full
lake env python3 "$atlas_repo/EFX/check.py" --full
```

The package includes the unchanged [Formalpedia module](Hosting/PublishedAutomata.lean) by @mikedeng1 and its [license](Hosting/LICENSE). The offline check verifies the SHA-256 digest before reading the definitions. [Pinned Formalpedia export](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Definitions/hex_eb/hex_0e/Def_SyncPrefix_Huffman_Automata.lean)
