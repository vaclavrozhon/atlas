# Reading the TCS500 3SUM target

For some fixed positive exponent saving, each fixed integer universe exponent $B\ge1$ admits one finite program. On every permitted triple of lists, every verdict it returns must correctly decide whether $a+b=c$ over the integers. The program terminates almost surely. The expected number of instructions, for each input, is $O(n^{2-\varepsilon})$. The program and time constant may depend on $B$. The exponent saving is shared by every $B$. [TCS-0557](https://vaclavrozhon.github.io/atlas/index.html#TCS-0557) · [Lean statement](Card.lean)

## Input and instruction choices

- Words have exactly `width n B` bits. For $n\ge2$, one plus the floor of the binary logarithm of $(n+1)^{B+3}-1$ gives the specified ceiling.
- Three header words give the list lengths. The signed input words follow consecutively, represented in two's complement. All other memory cells and registers start at zero. The program receives its inputs and lengths. The parameter $n$ appears in the word width and in the external cost bound. A repeated value in different lists is a valid witness. The three lists may even be empty.
- Addresses are words. The finite code names its registers and instruction labels. Arithmetic wraps to word width. The instruction set uses unsigned comparison, quotient and remainder. Signed variants can be implemented by checking the sign bit and operating on magnitudes. We chose zero for division and remainder by zero, as the card permits. A shift of at least the word width returns zero.
- Reading, writing, each arithmetic or control operation, each draw of a fresh word and halting cost one step. An invalid program counter loops forever. Input construction here specifies the initial memory image. Any preprocessing performed by the candidate algorithm consumes instructions.

## How the bound is encoded

`cappedMean P t s` is the exact rational expectation of `min(runtime, t)`. A draw averages over all $2^w$ continuations with equal weight. Uniform boundedness of the capped means is equivalent to a finite expected runtime by monotone convergence. In particular an infinite run of positive probability would give unbounded capped means. `correctThrough` independently quantifies all finite branches, so every halting answer has to be correct. A bound on all caps at each size covers small inputs as well.

The Lean target asks for one integer $d\ge2$, with the saving $1/d$. For any saving $0<\varepsilon<1$, one may choose $d$ large enough that $1/d\le\varepsilon$. In the other direction take $\varepsilon=1/d$. The integer-power bound $T(n)^d\le K n^{2d-1}$ expresses the resulting big-O estimate without rounded floating-point exponents. An integer envelope can be chosen by rounding up the worst expected cost at each size. There are finitely many valid inputs at a fixed $n,B$. These equivalences explain the encoding in ordinary mathematics. [Lean statement](Card.lean)

## Tests and transfer

At width one, a test program takes three instructions on the zero branch and four on the one branch. The kernel checks its mean of $7/2$ and correctness on both branches. A looping program accumulates exactly $t$ capped steps for every horizon $t$. Other checks cover signed input, modular overflow and wide shifts. [Checks](MachineChecks.lean)

The input reduction and its time bound on the upstream machine are separate theorems. To turn them into a proof of this card still requires a native program for constructing the encoded input and simulating the wider machine, together with a bound on native time and storage. [Reduction and remaining obligations](README.md)
