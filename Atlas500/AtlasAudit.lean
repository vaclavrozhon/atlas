import GroupA.AffineReachability
import GroupA.Arithmetic
import GroupA.Automata
import GroupA.Byzantine
import GroupA.Circuits
import GroupA.Computation
import GroupA.Families
import GroupA.Finite
import GroupA.Graphs
import GroupA.ImpredicativeUniverse
import GroupA.Languages
import GroupA.Logic
import GroupA.MPC
import GroupA.MPCWords
import GroupA.Models
import GroupA.More
import GroupA.Network
import GroupA.Parallel
import GroupA.Pomsets
import GroupA.ProbAutomata
import GroupA.RAM
import GroupA.Resolution
import GroupA.Shared
import GroupA.Starling
import GroupA.Streams
import GroupA.Transducers
import GroupA.Trees
import GroupA.Uniform
import GroupB.Adaptive
import GroupB.ArithmeticCircuits
import GroupB.ArithmeticMachine
import GroupB.BBWitnessCheck
import GroupB.Channels
import GroupB.CircuitLearningExtra
import GroupB.Circuits
import GroupB.Combinatorics
import GroupB.Complexes
import GroupB.Computability
import GroupB.Continuous
import GroupB.Crypto
import GroupB.Determinacy
import GroupB.Episodes
import GroupB.ExtendedArithmetic
import GroupB.ExtendedBlind
import GroupB.ExtendedComplexity
import GroupB.ExtendedEmbedding
import GroupB.ExtendedInteractive
import GroupB.ExtendedStatistics
import GroupB.ExtendedZeroKnowledge
import GroupB.Gaussian
import GroupB.GaussianAdaptive
import GroupB.Geometry
import GroupB.Hamiltonians
import GroupB.Homeomorphism
import GroupB.HomeomorphismChecks
import GroupB.KnotDiagrams
import GroupB.Learning
import GroupB.MatroidOracle
import GroupB.Measurements
import GroupB.Memory
import GroupB.MemoryThreshold
import GroupB.MinimaxDynamics
import GroupB.Models
import GroupB.Numerical
import GroupB.Optimization
import GroupB.Oracles
import GroupB.Polyhedra
import GroupB.ProofSystems
import GroupB.ProtocolExtensions
import GroupB.Protocols
import GroupB.Quantum
import GroupB.Query
import GroupB.RealPrograms
import GroupB.RiemannianExtra
import GroupB.SpanningCapacity
import GroupB.Statistical
import GroupC.Algorithms
import GroupC.Average
import GroupC.BoundedArithmetic
import GroupC.Chains
import GroupC.Communication
import GroupC.Continuous
import GroupC.Cube
import GroupC.DensityCommunication
import GroupC.Derandomization
import GroupC.FirstOrderProof
import GroupC.Games
import GroupC.GeneratorMachine
import GroupC.Graphs
import GroupC.Hindman
import GroupC.Interactive
import GroupC.Lattice
import GroupC.Machines
import GroupC.ModFrege
import GroupC.MoreCircuits
import GroupC.Online
import GroupC.PV
import GroupC.ProofSystems
import GroupC.RealMachines
import GroupC.Reductions
import GroupC.Reversible
import GroupC.Streams
import GroupC.Structure
import GroupC.UnboundedReal
import GroupC.Word
import GroupC.WordGraphs
import GroupD.Algebra
import GroupD.Arithmetic
import GroupD.AuctionsExtra
import GroupD.BitMachine
import GroupD.Circuits
import GroupD.Codes
import GroupD.ContinuousTests
import GroupD.Databases
import GroupD.DescriptionLogic
import GroupD.Deviation
import GroupD.DynLogic
import GroupD.DynamicProbes
import GroupD.EntropyLogic
import GroupD.Extremal
import GroupD.FieldFactors
import GroupD.Games
import GroupD.GraphTargets
import GroupD.Information
import GroupD.Interactive
import GroupD.Labeling
import GroupD.Lattices
import GroupD.NetworkCode
import GroupD.Online
import GroupD.OrdersEdits
import GroupD.ParallelExtra
import GroupD.Probes
import GroupD.QueryComputation
import GroupD.RandomSAT
import GroupD.RandomUpdates
import GroupD.RealExtra
import GroupD.Relational
import GroupD.Splay
import GroupD.StaticData
import GroupD.Strings
import GroupD.StructuresExtra
import GroupD.TraceBridge
import GroupD.ValueTests
import GroupD.WordStrings
import Lean.Util.CollectAxioms
import Lean.Elab.Command

open Lean

set_option maxRecDepth 8192
set_option maxHeartbeats 0

/- The list is generated from the reviewed card IDs. -/
run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  let targets := #[
    ``AtlasA.TCS0001,
    ``AtlasA.TCS0015,
    ``AtlasA.TCS0004,
    ``AtlasA.TCS4786,
    ``AtlasA.TCS6530,
    ``AtlasA.TCS0002,
    ``AtlasA.TCS0021,
    ``AtlasA.TCS6532,
    ``AtlasA.TCS7524,
    ``AtlasA.TCS0020,
    ``AtlasA.TCS6531,
    ``AtlasA.TCS6535,
    ``AtlasA.TCS7161,
    ``AtlasA.TCS0016,
    ``AtlasA.TCS0017,
    ``AtlasA.TCS1056,
    ``AtlasA.TCS6534,
    ``AtlasA.TCS6817,
    ``AtlasA.RAM.TCS6977,
    ``AtlasA.TCS7158,
    ``AtlasA.TCS7532,
    ``AtlasA.TCS0018,
    ``AtlasA.TCS4988,
    ``AtlasA.TCS6533,
    ``AtlasA.TCS7268,
    ``AtlasA.TCS7363,
    ``AtlasA.TCS0019,
    ``AtlasA.TCS6006,
    ``AtlasA.TCS7243,
    ``AtlasA.RAM.TCS6537,
    ``AtlasA.Arith.TCS0388,
    ``AtlasA.TCS7380,
    ``AtlasA.TCS0946,
    ``AtlasA.RAM.TCS7350,
    ``AtlasA.Arith.TCS6510,
    ``AtlasA.RAM.TCS7233,
    ``AtlasA.TCS6662,
    ``AtlasA.RAM.TCS4790,
    ``AtlasA.TCS5705,
    ``AtlasA.TCS6783,
    ``AtlasA.TCS6785,
    ``AtlasA.TCS1012,
    ``AtlasA.TCS7358,
    ``AtlasA.Arith.TCS0809,
    ``AtlasA.TCS7075,
    ``AtlasA.RAM.TCS7351,
    ``AtlasA.TCS1338,
    ``AtlasA.TCS5969,
    ``AtlasA.TCS3263,
    ``AtlasA.TCS7061,
    ``AtlasA.TCS6560,
    ``AtlasA.TCS6559,
    ``AtlasA.TCS0164,
    ``AtlasA.TCS6564,
    ``AtlasA.TCS6561,
    ``AtlasA.TCS6563,
    ``AtlasA.TCS6582,
    ``AtlasA.RAM.TCS7261,
    ``AtlasA.TCS7431,
    ``AtlasA.TCS0154,
    ``AtlasA.TCS0167,
    ``AtlasA.TCS7406,
    ``AtlasA.TCS7409,
    ``AtlasA.TCS0128,
    ``AtlasA.TCS2243,
    ``AtlasA.TCS5904,
    ``AtlasA.TCS7408,
    ``AtlasA.TCS7410,
    ``AtlasA.goodForMDPInPSpace,
    ``AtlasA.TCS7412,
    ``AtlasA.TCS0138,
    ``AtlasA.TCS0136,
    ``AtlasA.TCS5773,
    ``AtlasA.TCS4245,
    ``AtlasA.TCS6562,
    ``AtlasA.TCS7195,
    ``AtlasA.TCS7230,
    ``AtlasA.TCS6565,
    ``AtlasA.TCS6567,
    ``AtlasA.TCS6568,
    ``AtlasA.TCS6678,
    ``AtlasA.TCS7232,
    ``AtlasA.TCS0163,
    ``AtlasA.TCS7192,
    ``AtlasA.TCS1992,
    ``AtlasA.TCS6570,
    ``AtlasA.TCS6583,
    ``AtlasA.TCS6643,
    ``AtlasA.TCS6644,
    ``AtlasA.TCS7428,
    ``AtlasA.Families.DataUniverse.TCS6112,
    ``AtlasA.CDCL.TCS7239,
    ``AtlasA.TCS7418,
    ``AtlasA.TCS7432,
    ``AtlasA.Starling.TCS0913,
    ``AtlasA.tcs5682,
    ``AtlasA.TCS6504,
    ``AtlasA.TCS6554,
    ``AtlasA.MPCWords.TCS6505,
    ``AtlasA.TCS6557,
    ``AtlasA.TCS6499,
    ``AtlasA.TCS6506,
    ``AtlasA.PRAM.TCS7349,
    ``AtlasA.TCS6555,
    ``AtlasA.Stream.TCS6556,
    ``AtlasA.TCS7172,
    ``AtlasA.TCS7259,
    ``AtlasA.Arith.TCS0984,
    ``AtlasA.Stream.TCS0998,
    ``AtlasA.Shared.TCS3416,
    ``AtlasA.Stream.TCS7400,
    ``AtlasA.TCS0524,
    ``AtlasA.Stream.polylogSpaceLIS,
    ``AtlasA.Stream.TCS0980,
    ``AtlasA.Byzantine.TCS2753,
    ``AtlasA.TCS6080,
    ``AtlasA.Arith.TCS0954,
    ``AtlasA.Shared.TCS7337,
    ``AtlasA.TCS0519,
    ``AtlasA.Stream.TCS7376,
    ``AtlasA.Arith.TCS0008,
    ``AtlasA.RAM.TCS6585,
    ``AtlasA.TCS6574,
    ``Atlas500.B.tcs7264,
    ``Atlas500.B.tcs6579,
    ``Atlas500.B.tcs6572,
    ``Atlas500.B.tcs7227,
    ``Atlas500.B.tcs7231,
    ``Atlas500.B.tcs7438,
    ``Atlas500.B.tcs7439,
    ``Atlas500.B.tcs0724SubquadraticQueries,
    ``Atlas500.B.tcs6578,
    ``Atlas500.B.tcs7226,
    ``Atlas500.B.tcs7283,
    ``Atlas500.B.tcs7389,
    ``Atlas500.B.tcs7286,
    ``TCS500.Full.B.Riemannian.tcs0722,
    ``Atlas500.B.MatroidOracle.approximation,
    ``Atlas500.B.tcs6483,
    ``Atlas500.B.Extended.spectralApproximation,
    ``Atlas500.B.tcs0687,
    ``Atlas500.B.tcs7298,
    ``Atlas500.B.tcs0491,
    ``Atlas500.B.MinimaxDynamics.selectsMinimax,
    ``Atlas500.B.tcs6523,
    ``Atlas500.B.tcs6525,
    ``Atlas500.B.KnotDiagrams.unknotInP,
    ``Atlas500.B.tcs0318,
    ``Atlas500.B.tcs6573,
    ``Atlas500.B.tcs6529,
    ``Atlas500.B.tcs6524,
    ``Atlas500.B.tcs6526,
    ``Atlas500.B.tcs7242,
    ``Atlas500.B.tcs7297,
    ``Atlas500.B.tcs0403,
    ``Atlas500.B.tcs0406,
    ``Atlas500.B.tcs0408,
    ``Atlas500.B.tcs6199,
    ``Atlas500.B.tcs7292,
    ``Atlas500.B.tcs0377,
    ``Atlas500.B.tcs0381,
    ``Atlas500.B.tcs0427,
    ``Atlas500.B.tcs7006,
    ``Atlas500.B.tcs7184,
    ``Atlas500.B.tcs7377,
    ``Atlas500.B.tcs0416,
    ``Atlas500.B.tcs0417,
    ``Atlas500.B.Extended.jlFull,
    ``Atlas500.B.tcs0398,
    ``Atlas500.B.tcs6541,
    ``Atlas500.B.tcs6542,
    ``Atlas500.B.tcs5358,
    ``Atlas500.B.tcs3391,
    ``Atlas500.B.tcs5090,
    ``Atlas500.B.tcs6543,
    ``Atlas500.B.tcs7294,
    ``Atlas500.B.tcs5443,
    ``Atlas500.B.tcs1573,
    ``Atlas500.B.tcs4592,
    ``Atlas500.B.tcs5088,
    ``Atlas500.B.tcs7293,
    ``Atlas500.B.tcs2336,
    ``Atlas500.B.tcs5011,
    ``Atlas500.B.Extended.optimalGaussianGraph,
    ``TCS500.Full.B.CircuitLearning.tcs5434,
    ``Atlas500.B.Extended.conditionalInformation,
    ``Atlas500.B.tcs5902,
    ``Atlas500.B.Extended.tcs7447PolynomialEpisodes,
    ``Atlas500.B.tcs2339,
    ``Atlas500.B.tcs4792,
    ``Atlas500.B.tcs0694,
    ``Atlas500.B.Extended.dobrushinGeneralization,
    ``Atlas500.B.tcs0022,
    ``Atlas500.B.tcs6545,
    ``Atlas500.B.Extended.lweObfuscation,
    ``Atlas500.B.tcs6551,
    ``Atlas500.B.tcs0465,
    ``Atlas500.B.tcs7167,
    ``Atlas500.B.tcs7526,
    ``Atlas500.B.tcs7527,
    ``Atlas500.B.tcs7528,
    ``Atlas500.B.tcs6549,
    ``Atlas500.B.tcs7229,
    ``Atlas500.B.tcs6546,
    ``Atlas500.B.tcs6547,
    ``Atlas500.B.tcs7277,
    ``Atlas500.B.tcs7236,
    ``Atlas500.B.ProtocolExtensions.tcs6548,
    ``TCS500.Full.B.CircuitLearning.tcs5793,
    ``Atlas500.B.tcs6454,
    ``Atlas500.B.tcs7272,
    ``Atlas500.B.tcs7274,
    ``Atlas500.B.ProtocolExtensions.tcs7455,
    ``Atlas500.B.Extended.blindSignatures,
    ``Atlas500.B.Extended.pzkSzk,
    ``Atlas500.B.tcs1138,
    ``Atlas500.B.tcs7454,
    ``Atlas500.B.Extended.zkGapMCSP,
    ``Atlas500.B.ProtocolExtensions.tcs5013,
    ``Atlas500.B.tcs6446,
    ``Atlas500.B.tcs0036,
    ``Atlas500.B.tcs6516,
    ``Atlas500.B.Extended.classicalQuantumVerification,
    ``Atlas500.B.tcs6518,
    ``Atlas500.B.tcs6515,
    ``Atlas500.B.tcs6517,
    ``Atlas500.B.tcs0037,
    ``Atlas500.B.tcs6448,
    ``Atlas500.B.tcs6519,
    ``Atlas500.B.tcs6520,
    ``Atlas500.B.tcs2229,
    ``Atlas500.B.tcs4615,
    ``Atlas500.B.tcs5077,
    ``Atlas500.B.tcs6521,
    ``Atlas500.B.tcs6522,
    ``Atlas500.B.tcs7308,
    ``Atlas500.B.tcs0029,
    ``Atlas500.B.Extended.lifting,
    ``Atlas500.B.tcs6449,
    ``Atlas500.B.tcs6933,
    ``Atlas500.B.tcs0027,
    ``Atlas500.B.tcs4811,
    ``Atlas500.B.tcs4927,
    ``Atlas500.B.tcs4894,
    ``Atlas500.B.Determinacy.martinsConjecture,
    ``Atlas500.B.tcs6685,
    ``Atlas500.B.tcs6647,
    ``Atlas500.B.tcs6648,
    ``Atlas500.GroupC.TCS6105,
    ``Atlas500.GroupC.TCS6649,
    ``Atlas500.GroupC.TCS5010,
    ``Atlas500.GroupC.TCS7193,
    ``Atlas500.GroupC.TCS7159,
    ``Atlas500.GroupC.TCS7256,
    ``Atlas500.GroupC.TCS6601,
    ``Atlas500.GroupC.TCS7162,
    ``Atlas500.GroupC.TCS6663,
    ``Atlas500.GroupC.TCS5332,
    ``Atlas500.GroupC.TCS6602,
    ``Atlas500.GroupC.TCS1099,
    ``Atlas500.GroupC.TCS1253,
    ``Atlas500.GroupC.TCS1098,
    ``Atlas500.GroupC.TCS5114,
    ``Atlas500.GroupC.TCS6603,
    ``Atlas500.GroupC.TCS6604,
    ``Atlas500.GroupC.TCS6581,
    ``Atlas500.GroupC.TCS6605,
    ``Atlas500.GroupC.TCS5326,
    ``Atlas500.GroupC.DensityCommunication.polynomialRelation,
    ``Atlas500.GroupC.TCS6664,
    ``Atlas500.GroupC.TCS7219,
    ``Atlas500.GroupC.TCS5892,
    ``Atlas500.GroupC.TCS6710,
    ``Atlas500.GroupC.TCS7523,
    ``Atlas500.GroupC.TCS6503,
    ``Atlas500.GroupC.WordRAM.TCS7179,
    ``Atlas500.GroupC.WordRAM.TCS6596,
    ``Atlas500.GroupC.TCS6597,
    ``Atlas500.GroupC.WordRAM.TCS6598,
    ``Atlas500.GroupC.TCS6937,
    ``Atlas500.GroupC.WordRAM.TCS6599,
    ``Atlas500.GroupC.TCS0003,
    ``Atlas500.GroupC.TCS0026,
    ``Atlas500.GroupC.TCS6600,
    ``Atlas500.GroupC.TCS6699,
    ``Atlas500.GroupC.TCS1005,
    ``Atlas500.GroupC.TCS5341,
    ``Atlas500.GroupC.TCS6879,
    ``Atlas500.GroupC.TCS7271,
    ``Atlas500.GroupC.TCS1015,
    ``Atlas500.GroupC.TCS6693,
    ``Atlas500.GroupC.TCS6592,
    ``Atlas500.GroupC.WordRAM.TCS6594,
    ``Atlas500.GroupC.TCS6731,
    ``Atlas500.GroupC.TCS6660,
    ``Atlas500.GroupC.TCS6734,
    ``Atlas500.GroupC.TCS6974,
    ``Atlas500.GroupC.TCS7035,
    ``Atlas500.GroupC.TCS7181,
    ``Atlas500.GroupC.TCS6728,
    ``Atlas500.GroupC.TCS0006,
    ``Atlas500.GroupC.TCS6587,
    ``Atlas500.GroupC.TCS7160,
    ``Atlas500.GroupC.TCS6588,
    ``Atlas500.GroupC.TCS7266,
    ``Atlas500.GroupC.TCS7282,
    ``Atlas500.GroupC.TCS7281,
    ``Atlas500.GroupC.TCS7356,
    ``Atlas500.GroupC.TCS6590,
    ``Atlas500.GroupC.TCS6575,
    ``Atlas500.GroupC.TCS7316,
    ``Atlas500.GroupC.TCS6576,
    ``Atlas500.GroupC.TCS6638,
    ``Atlas500.GroupC.TCS7317,
    ``Atlas500.GroupC.TCS6577,
    ``Atlas500.GroupC.TCS6640,
    ``Atlas500.GroupC.TCS6676,
    ``Atlas500.GroupC.calibrationExponent,
    ``Atlas500.GroupC.TCS7473,
    ``Atlas500.GroupC.TCS7478,
    ``Atlas500.GroupC.TCS7479,
    ``Atlas500.GroupC.TCS0012,
    ``Atlas500.GroupC.TCS6656,
    ``Atlas500.GroupC.TCS6657,
    ``Atlas500.GroupC.TCS6684,
    ``Atlas500.GroupC.TCS7238,
    ``Atlas500.GroupC.TCS6658,
    ``Atlas500.GroupC.UnboundedReal.randomAssignment,
    ``Atlas500.GroupC.UnboundedReal.randomTSP,
    ``Atlas500.GroupC.TCS7388,
    ``Atlas500.GroupC.TCS7381,
    ``Atlas500.GroupC.TCS6621,
    ``Atlas500.GroupC.TCS6668,
    ``Atlas500.GroupC.TCS6622,
    ``Atlas500.GroupC.TCS6843,
    ``Atlas500.GroupC.TCS7480,
    ``Atlas500.GroupC.TCS7485,
    ``Atlas500.GroupC.TCS6857,
    ``Atlas500.GroupC.TCS2861,
    ``Atlas500.GroupC.TCS7404,
    ``Atlas500.GroupC.TCS6851,
    ``Atlas500.GroupC.TCS6628,
    ``Atlas500.GroupC.TCS6820,
    ``Atlas500.GroupC.TCS6629,
    ``Atlas500.GroupC.TCS6821,
    ``Atlas500.GroupC.TCS1004,
    ``Atlas500.GroupC.TCS7112,
    ``Atlas500.GroupC.TCS7240,
    ``Atlas500.GroupC.TCS7086,
    ``Atlas500.GroupC.TCS7488,
    ``Atlas500.GroupC.TCS0805,
    ``Atlas500.GroupC.TCS6652,
    ``Atlas500.GroupC.TCS7248,
    ``Atlas500.GroupC.TCS2783,
    ``Atlas500.GroupC.TCS6653,
    ``Atlas500.GroupC.TCS7216,
    ``Atlas500.GroupC.TCS7218,
    ``Atlas500.GroupC.TCS7251,
    ``Atlas500.GroupC.TCS6654,
    ``Atlas500.GroupC.TCS6683,
    ``Atlas500.GroupC.TCS7289,
    ``Atlas500.GroupC.TCS7222,
    ``Atlas500.GroupC.TCS6536,
    ``Atlas500.GroupC.TCS6538,
    ``Atlas500.GroupC.TCS7525,
    ``Atlas500.GroupC.TCS6511,
    ``Atlas500.GroupC.TCS7228,
    ``Atlas500.GroupC.WordRAM.TCS6539,
    ``Atlas500.GroupC.TCS7263,
    ``TCS500.Full.D.vertexConnectivity,
    ``TCS500.Full.D.planarTreewidth,
    ``TCS500.Full.D.splayOptimal,
    ``TCS500.Full.D.staticHard,
    ``TCS500.Full.D.staticDictionary,
    ``TCS500.Full.D.dynamicProbeLower,
    ``TCS500.Full.D.matrixProbes,
    ``TCS500.Full.D.setDisjoint,
    ``TCS500.Full.D.onlineLabels,
    ``TCS500.Full.D.dequeConjecture,
    ``TCS500.Full.D.Extra.pairingHeap,
    ``TCS500.Full.D.Extra.External.bfs,
    ``TCS500.Full.D.dynamicConnectivity,
    ``TCS500.Full.D.dynamicMatching,
    ``TCS500.Full.D.dynamicAPSP,
    ``TCS500.Full.D.dynamicForest,
    ``TCS500.Full.D.dynamicCut,
    ``TCS500.Full.D.topologicalUpdates,
    ``TCS500.Full.D.dynFO,
    ``TCS500.Full.D.dynamicPlanarity,
    ``TCS500.Full.D.dynamicEdit,
    ``TCS500.Full.D.RealExtra.dynamicHull,
    ``TCS500.Full.D.traceSamples,
    ``TCS500.Full.D.nearLinearEdit,
    ``TCS500.Full.D.smallestGrammar,
    ``TCS500.Full.D.alignment,
    ``TCS500.Full.D.nearExactEdit,
    ``TCS500.Full.D.superstring,
    ``TCS500.Full.D.hammingAlign,
    ``TCS500.Full.D.treeEdits,
    ``TCS500.Full.D.lzMatch,
    ``TCS500.Full.D.Extra.suffixTree,
    ``TCS500.Full.D.Auction.universallyTruthful,
    ``TCS500.Full.D.scheduleTruth,
    ``TCS500.Full.D.Auction.truthfulSubadditive,
    ``TCS500.Full.D.Auction.blackBoxTruth,
    ``TCS500.Full.D.maximin,
    ``TCS500.Full.D.RealExtra.robertsonWebb,
    ``TCS500.Full.D.priceStability,
    ``TCS500.Full.D.positional,
    ``TCS500.Full.D.distortion,
    ``TCS500.Full.D.matrixMultTwo,
    ``TCS500.Full.D.intMulRate,
    ``TCS500.Full.D.pit,
    ``TCS500.Full.D.fieldFactor,
    ``TCS500.Full.D.monoidWord,
    ``TCS500.Full.D.sqrtSum,
    ``TCS500.Full.D.groupIso,
    ``TCS500.Full.D.linearProduct,
    ``TCS500.Full.D.RealExtra.kruskalTensor,
    ``TCS500.Full.D.kroneckerPoly,
    ``TCS500.Full.D.additionChain,
    ``TCS500.Full.D.vpVnp,
    ``TCS500.Full.D.permanentFormulas,
    ``TCS500.Full.D.permanentDet,
    ``TCS500.Full.D.branchingPrograms,
    ``TCS500.Full.D.determinantFormulas,
    ``TCS500.Full.D.tau,
    ``TCS500.Full.D.tensorSuperlinear,
    ``TCS500.Full.D.asymptoticRank,
    ``TCS500.Full.D.bssEq,
    ``TCS500.Full.D.ncLower,
    ``TCS500.Full.D.rationalHilbert10,
    ``TCS500.Full.D.factorization,
    ``TCS500.Full.D.discreteLog,
    ``TCS500.Full.D.approxSVP,
    ``TCS500.Full.D.leastNonresidue,
    ``TCS500.Full.D.quantumSVP,
    ``TCS500.Full.D.primeByLength,
    ``TCS500.Full.D.svpHard,
    ``TCS500.Full.D.shortSpaceSVP,
    ``TCS500.Full.D.binaryRate,
    ``TCS500.Full.D.broadcastCapacity,
    ``TCS500.Full.D.liLi,
    ``TCS500.Full.D.interferenceCapacity,
    ``TCS500.Full.D.gvGap,
    ``TCS500.Full.D.localDecode,
    ``TCS500.Full.D.entropyDecision,
    ``TCS500.Full.D.shannonComputable,
    ``TCS500.Full.D.explicitTreeCodes,
    ``TCS500.Full.D.deletionRate,
    ``TCS500.Full.D.nonlinearGap,
    ``TCS500.Full.D.hereditaryClassifier,
    ``TCS500.Full.D.testEstimation,
    ``TCS500.Full.D.quasipolynomialTriangleRemoval,
    ``TCS500.Full.D.submodTest,
    ``TCS500.Full.D.planarLocal,
    ``TCS500.Full.D.isoTesting,
    ``TCS500.Full.D.tolerantMono,
    ``TCS500.Full.D.gaussianConvex,
    ``TCS500.Full.D.rankQueries,
    ``TCS500.Full.D.identitySampling,
    ``TCS500.Full.D.markovIdentity,
    ``TCS500.Full.D.pcspDichotomy,
    ``TCS500.Full.D.colourThree,
    ``TCS500.Full.D.bodirskyPinsker,
    ``TCS500.Full.D.randomSatThreshold,
    ``TCS500.Full.D.pcspSearch,
    ``TCS500.Full.D.restrictedCsp,
    ``TCS500.Full.D.deltaMatroidEdgeCSP,
    ``TCS500.Full.D.omegaCSP,
    ``TCS500.Full.D.linearBCK,
    ``TCS500.Full.D.coreSiggers,
    ``TCS500.Full.D.bagContainment,
    ``TCS500.Full.D.enumerateCQ,
    ``TCS500.Full.D.keyDichotomy,
    ``TCS500.Full.D.resilience,
    ``TCS500.Full.D.descriptionEntailment,
    ``TCS500.Full.D.entropicBound,
    ``TCS500.Full.D.bddFC,
    ``TCS500.Full.D.stableRounds,
    ``TCS500.Full.D.reliability,
    ``TCS500.Full.D.JoinMPC.fullJoin,
    ``TCS500.Full.D.sunflower,
    ``TCS500.Full.D.balanceOrder,
    ``TCS500.Full.D.ramseyBase,
    ``TCS500.Full.D.hadamard,
    ``TCS500.Full.D.rota,
    ``TCS500.Full.D.capExponent,
    ``TCS500.Full.D.feige,
    ``TCS500.Full.D.nivat,
    ``TCS500.Full.D.lonelyRunner]
  for name in targets do
    let mut output := (← getConstInfo name).type
    while output.isForall do output := output.bindingBody!
    unless output == .sort .zero do
      throwError "{name} must be a proposition or return a proposition for a candidate answer"
  let supportingTheorems := #[
    ``TCS500.Full.D.traceNoOfSuperpolynomial,
    ``AtlasA.Starling.decodePair_eq_some_iff,
    ``AtlasA.Starling.convertible_iff_common_reduct,
    ``AtlasA.CKA.semanticOrderDecidable_iff,
    ``Atlas500.B.Extended.cubeLearning_iff,
    ``Atlas500.B.Determinacy.martinsConjecture_iff,
    ``Atlas500.GroupC.calibrationExponent_iff]
  for name in targets ++ supportingTheorems do
    let deps ← collectAxioms name
    for dep in deps do
      unless allowed.contains dep do
        throwError "{name} depends on unexpected axiom {dep}"
