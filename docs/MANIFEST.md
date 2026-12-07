# TCS500 benchmark manifest

The TCS500 benchmark tracks AI research on significant open problems in theoretical
computer science. Scientific importance and a clear mathematical target guide
selection.

The 20 November 2026 edition has **500 green problems** across 35 categories.
Each of the ten large categories contributes 25 problems and each of the
twenty-five small categories contributes 10. Yellow cards form the reserve.
Green, yellow and red record selection independently of votes and scientific
status. Manual edits may change the counts after the dated release.

The edition includes nested selections of 200, 100 and 50 green cards distributed
across categories. Historical ranking exports remain available. The timeline for the selected 500 starts
on January 1, 2023. A question documented as open at that date remains eligible
after a later solution. Some questions reached their current formulation during
the tracking period. Their records can document a later date of openness.
Each documented solution in the green set has a public date, attribution and source. The
broader catalogue-wide audit is a separate task.
[Edition, reserve and evidence](../editorial/final-500-2026-11-20/README.md)

Cards have exactly two editorial activity states: **active** and **inactive**.
Active cards live in `data/cards/`. Inactive cards retain their complete content
in `data/archive/cards/`, with stable IDs and reasons in `data/archive/index.json`.
Deactivation moves a card into the archive; it does not erase it.

All routine improvement, source checking, formulation review, ranking, selection,
validation and publication work targets **active cards only**. Inactive cards
are treated as absent from the working catalogue: do not spend time reviewing,
repairing, updating or importing them. The archive is excluded from the reader,
exports and benchmark quotas. Consult or reactivate an archived card only when
the user explicitly asks; preserve its identity and record the new decision.
Activity is separate from the card's scientific status or evidence level.
This decision of **13 September 2026** supersedes the earlier policy of deleting
card contents and retaining only IDs and reasons.

We allow questions asking for **a number, a function or a curve**, as well as
yes/no questions. For example, “determine the matrix multiplication exponent
ω” is a valid target; it need not be restricted to “is ω = 2?”.

Accepted benchmark answers must be proved in **Lean**. By default, for numerical
targets, **including integers**, the required absolute accuracy is
**0.01 (exactly 1/100)**. Explicitly approved exact targets use their card's
answer criterion instead.
For a function or curve, including an integer-valued function, that bound must
hold at every point of the card's stated domain, in its stated units. The answer
may be a real approximation or a certified interval; it need not be an integer,
a decimal expansion or a simple exact expression for the target. Numerical
evidence alone is insufficient. Exact answers also qualify, and asymptotic bounds
use the precision specified by the card.

Numerical growth and complexity exponents use absolute accuracy **0.01** by default.
The November 28 review selected the exact polynomial growth exponent of ordinary
sequential calibration error for TCS-7319.
For example, the user selected the polynomial growth exponent for TCS-0154
on 5 November 2026. Define the exponent as an infimum of admissible polynomial
upper bounds when a growth limit is not established. The accuracy applies to
the exponent, without requiring matching logarithmic factors or a leading
constant. This does not turn a numerical approximation into a resolution of
a stronger exact conjecture.

For **BB(6)**, the accepted answer is an explicit six-state machine, a proof that
it halts, and a proof that no halting machine in the same class runs longer.
Its runtime specifies BB(6) exactly. A simple closed form or decimal expansion
of that runtime is not required.

The numerical tolerance defines benchmark acceptance. It does not turn an
approximation into a proof of an associated exact conjecture. Definitions,
models and quantifiers remain precise even when the accepted answer has a
numerical tolerance. We do not require a closed form or a predetermined syntax
for a number or curve.

The detailed editorial, source and repository requirements are in
[RULES.md](RULES.md). This manifest records the user's decisions of
12–13 September 2026 and the numerical-exponent clarification of 5 November 2026;
it does not claim that the catalogue is already formalized.
