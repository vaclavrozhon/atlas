# Complete EFX allocations · TCS-0011

For any number of agents $n≥4$, any number of indivisible goods $m≥0$, and any table of nonnegative real item values, can all the goods be allocated so that the following holds? Choose two agents $i,j$ and a good in $j$'s bundle that $i$ values positively. Removing that good must leave a bundle that $i$ values at most as much as their own. A single allocation must satisfy this condition for every such choice. The general existence question is open. [TCS500 card](https://vaclavrozhon.github.io/atlas/index.html#TCS-0011) · [Survey, Definition 5 and Open Problem 2](https://arxiv.org/abs/2202.07551)

## Model and reusable definitions

[Card.lean](Card.lean) imports Prove2Me's published `ParetoEFX296.Approx` definitions of complete allocations, bundles and additive real utility. An allocation assigns each good exactly one owner. This permits empty bundles and covers every good, including those nobody values. The same agent $i$ evaluates the removed good, their own bundle, and the remainder of $j$'s bundle. The bound holds over arbitrary nonnegative real values. The target asks for existence and puts no computational bound on finding an allocation. [Prove2Me definitions](https://prove2.me/theorems/c89f23e2-671a-4fa9-8a02-0e678194e3d8)

[Checks.lean](Checks.lean) contains three proved results.

- The platform's `IsAlphaEFX` with factor 1 implies the card's fairness condition. It tests every good for pairs of distinct agents. For self-comparison, removing one nonnegative item cannot increase the bundle's value.
- Whenever $m≤n$, giving each good to a different agent meets the card's condition for every valuation table. Removing a good from its owner's singleton bundle leaves zero value. This proof includes $m=0$.
- Four agents value two goods at one and zero respectively. Giving both goods to agent 0 meets positive-good EFX. For another agent, removing only the zero-valued good leaves value one against their own empty bundle. Lean checked both statements for this particular allocation.

A published special case covers four agents with at most nine goods using the all-goods convention. A separate result for general inputs guarantees a factor of approximately 0.647799. The target here asks for factor 1 for every permitted input. [Four agents, up to nine goods](https://arxiv.org/abs/2608.08590) · [Approximation theorem](https://arxiv.org/abs/2611.41829)

## Verify or host

On December 6, 2026, the exact public JSON target compiled with Lean 4.33.1 and Mathlib revision `0df444a360eaa60ab8c11dca51a86af692955474`. The check imported the complete published `Definitions.Def_ParetoEFX296_Approx_Setting` module with its original `import Mathlib`, proved that the hosted statement and `TCS500.EFX.Statement` agree by `Iff.rfl`, and checked all three auxiliary results. Only the open theorem template produced a `sorry` warning. Prove2Me server acceptance remains unverified. [Public payload](https://raw.githubusercontent.com/vaclavrozhon/atlas/e6b2b6c1eb77bfab563682ea27a2546dff8e2945/EFX/problem.json) · [Reproduce the full hosting checks](../Cerny/README.md#prove2me-hosting)

The [included upstream file](Upstream/Def_ParetoEFX296_Approx_Setting.lean) is a byte-for-byte copy of @mikedeng1’s Formalpedia export. Its source header and Apache 2.0 license are included. The check verifies its SHA-256 hash and runs offline after Mathlib is available. From the pilot root, use the shared Lean 4.30.0 Mathlib project. [Pinned export](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Definitions/hex_c8/hex_9f/Def_ParetoEFX296_Approx_Setting.lean) · [License](Upstream/LICENSE)
    
```sh
cd Komlos
lake exe cache get Mathlib.Data.Real.Basic Mathlib.Data.Fintype.Basic Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.BigOperators.Fin Mathlib.Tactic.NormNum
lake env python3 ../EFX/check.py
```
