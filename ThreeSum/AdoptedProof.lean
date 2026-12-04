import ChargedStream
import ThreeSumApsp.Statements.EndStatement

/-! Build against the authors' proof project at commit
e1a4e6508154ea59f030480661590a9fe3018011. -/
namespace TCS500.ThreeSum.Adopted

/-- Alman and Vassilevska Williams's exponent, formally proved by Anthropic. -/
theorem publishedBound : PublishedBound :=
  ThreeSumApsp.endStatement_theorem_22_3SUM

theorem solution : Statement := ofPublished publishedBound

theorem encodedThreeListSolution : EncodedThreeListBound :=
  encodedOfPublished publishedBound

/-- All stream preprocessing and every upstream instruction count from the
ordinary input through the verdict in the two-stage model. -/
theorem chargedThreeListSolution : ChargedStream.Statement :=
  ChargedStream.ofPublished publishedBound

end TCS500.ThreeSum.Adopted
