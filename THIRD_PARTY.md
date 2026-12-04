# Third-party sources and licenses

The following licenses apply to the identified upstream files. The English benchmark cards and shared definitions come from Václav Rozhoň’s TCS500 atlas. Its edition is recorded in [cards.json](cards.json).

| Material included here | Upstream revision | License and notices |
|---|---|---|
| Černý and EFX definitions by @mikedeng1 | [Formalpedia](https://github.com/prove2me/formalpedia/tree/1c722fbb72f12f5c9755891f9b71eba9c2d52fff) | Apache 2.0 · [Černý](Cerny/Hosting/LICENSE) · [EFX](EFX/Upstream/LICENSE) |
| Frankl definitions and lemmas by Samuel Schlesinger | [Open Conjecture Formalizations](https://github.com/samuelschlesinger/open-conjecture-formalizations/tree/e280a898a462a73f740b6bf0b70050c944bc7ca1/combinatorics/frankl) | [MIT](FranklUnionClosed/LICENSE) |
| Frankl hosted definitions and theorem statement by @utkuokur | [Formalpedia](https://github.com/prove2me/formalpedia/tree/d0e720b4634815fa183de15c18b9c9e6a5849849) | [Apache 2.0](FranklUnionClosed/Frankl/HOSTED-LICENSE) |
| Distinct subset sums proof, including Formal Conjectures definitions | [Tom Adamczewski / Epoch AI release](https://github.com/tadamcz/erdos1/tree/4b1b079aca49e7fea8ff47cc5a4e95af8285b168) · [Epoch benchmark](https://github.com/epoch-research/LeanOpenProblems/tree/77882c437ca1dfefab3b27fa00f1d29788100311) | [Apache 2.0](DistinctSubsetSums/LICENSE) · [credits](DistinctSubsetSums/NOTICE) · [Epoch MIT license and third-party terms](DistinctSubsetSums/LICENSE-Epoch) |
| Hadwiger clique-minor definitions | [Édouard Bonnet’s archive](https://github.com/EdouardBonnet/hadwiger-counterexample/tree/7681499cc08e2ba78b6470d47d2983fdf3fbaed8) | [Apache 2.0](Hadwiger/Upstream/LICENSE) · [OpenAI attribution](Hadwiger/Upstream/NOTICE) |
| Komlós matrix proof by Gabriel Dahia | [Author’s source](https://github.com/gdahia/Komlos/tree/d802857449234318d557361b1dbb0a27e0258528) · [Formalpedia export](https://github.com/prove2me/formalpedia/blob/1c722fbb72f12f5c9755891f9b71eba9c2d52fff/envs/0df444a/Solutions/hex_22/hex_be/Sol_Komlos_komlos_conjecture.lean) | [Apache 2.0](Komlos/LICENSE) |
| ETH and SETH statements by Anthropic | [formal-math, eth](https://github.com/anthropics/formal-math/tree/16a5ce41304fcdaea4e0be7c132e1c361dc26da5/eth) | [Apache 2.0](SAT/Upstream/LICENSE) · [NOTICE](SAT/Upstream/NOTICE) |
| 3SUM machine and problem definitions by Anthropic | [formal-math, 3sum-apsp](https://github.com/anthropics/formal-math/tree/e1a4e6508154ea59f030480661590a9fe3018011/3sum-apsp) | [Apache 2.0](ThreeSum/LICENSE-Anthropic) · [NOTICE](ThreeSum/NOTICE-Anthropic) |
| Trace reconstruction definitions from OpenAI | [ComparatorChallenges](https://github.com/openai/math/blob/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/ComparatorChallenges/TraceReconstruction.lean) | [Apache 2.0](Atlas500/GroupD/LICENSE-OpenAI) |

The S-combinator replay fetches the MIT-licensed `sigilante/lean-ski` source at the release used by the preprint and extracts its license beside the proof in the temporary build directory. [Pinned upstream license](https://github.com/sigilante/lean-ski/blob/18018627681269b1a4f021bf6d39b64c403f98b2/LICENSE) · [Replay instructions](Starling/README.md)
