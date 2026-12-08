"""Exercise the independent-answer workflow against a trusted, built staging project."""
import argparse
import copy
import json
import os
import tempfile
from pathlib import Path

import candidate
import request

FIXTURE = """import GroupA.More
namespace TCS500TestAnswers
noncomputable def realValue : ℝ := 3 / 2
noncomputable def copiedValue : ℝ := AtlasA.steinerOptRatio
noncomputable def copiedIndirect : ℝ := copiedValue
axiom unsupported : ℝ
noncomputable def basedOnAxiom : ℝ := unsupported
def bit : Nat := 1
def fixture (n : Nat) := n = 1
theorem correct : fixture bit := rfl
theorem wrong : ¬ (bit = 2) := by decide
theorem unfinished : fixture bit := by sorry
end TCS500TestAnswers
"""


def rejection(f, part):
    try:
        f()
    except ValueError as exc:
        if part not in str(exc):
            raise AssertionError(f"Unexpected rejection: {exc}") from exc
    else:
        raise AssertionError("Expected rejection: " + part)


def checks(project, scratch):
    revision = next(p["rev"] for p in json.loads((project / "lake-manifest.json").read_text())["packages"]
                    if p["name"] == "mathlib")
    candidate.run(["lake", "build", "+GroupA.More"], project)
    f = scratch / "TCS500TestAnswers.lean"
    f.write_text(FIXTURE)
    candidate.run(["lake", "env", "lean", "-R", str(scratch), "-o", str(f.with_suffix(".olean")), str(f)], project)
    module = "TCS500TestAnswers"
    arg = {"term": module + ".realValue", "specification": "The real number three halves.",
           "independence_evidence": "The definition consists of rational arithmetic on literals."}
    proposal = {"card_id": "TCS-7358", "imports": [module], "arguments": {"answer": arg}}

    def run(card=proposal, host="GroupA.More", **kw):
        return request.render(card["card_id"], revision, host, answer=card, lake_project=project, **kw)

    report = run(review_only=True)
    assert report["decision"] == "pending" and module in report["record"]["local_modules_sha256"]
    rejection(lambda: candidate.require_approval(report["record"], report), "pending")
    ok = {**report, "decision": "approved", "reviewer": "Regression fixture",
          "assessment": "The proposed literal value has an independent definition."}
    msg = run(approval=ok)
    statement = msg["problems"][0]["formal_statement"]
    assert msg["private"] and " : AtlasA.TCS7358 TCS500TestAnswers.realValue := by sorry" in statement
    assert "∃" not in statement and "¬" not in statement
    changed = copy.deepcopy(report["record"])
    changed["arguments"][0]["specification"] = "Another candidate."
    rejection(lambda: candidate.require_approval(changed, ok), "does not bind")
    for term, reason in [("bit", "expected"), ("copiedIndirect", "reserved benchmark"), ("basedOnAxiom", "unapproved axiom")]:
        altered = copy.deepcopy(proposal)
        altered["arguments"]["answer"]["term"] = module + "." + term
        rejection(lambda: run(altered, review_only=True), reason)

    plan = json.loads((request.HERE / "import-plan.json").read_text())
    direct = [row for row in plan["cards"] if "public_formulation" in row]
    assert {row["id"] for row in direct} == {"TCS-0441", "TCS-0724", "TCS-0969", "TCS-1029", "TCS-5088",
                                              "TCS-5651", "TCS-5682", "TCS-6646", "TCS-6748", "TCS-7447"}
    rejection(lambda: request.render("TCS-6359", revision, "GroupA.Pomsets"), "Unknown card ID")
    for row in direct:
        key, host = row["id"], row["local"]["import"]
        page = request.render(key, revision, host)["problems"][0]
        assert page["formal_statement"].endswith(f" : {row['local']['declaration']} := by sorry")
        public = row["public_formulation"]
        published = request.render(key, revision, public["import"])["problems"][0]
        assert published["preamble"] == "import " + public["import"]
        assert published["formal_statement"].endswith(f" : {public['goal']} := by sorry")
        rejection(lambda: run({"card_id": key, "arguments": {}}, host), "only to declarations with answer arguments")
    literal = {"card_id": "TCS-7358", "arguments": {"answer": {"literal": {"numerator": 6, "denominator": 4}}}}
    quick = run(literal, review_only=True)
    assert quick["decision"] == "admitted"
    literal_msg = run(literal, approval=quick)["problems"][0]["formal_statement"]
    assert "AtlasA.TCS7358 ((3 : ℝ) / 2)" in literal_msg
    named_literal = copy.deepcopy(proposal)
    named_literal["arguments"]["answer"]["literal"] = {"numerator": 3, "denominator": 2}
    assert run(named_literal, review_only=True)["decision"] == "admitted"
    named_literal["arguments"]["answer"]["literal"]["numerator"] = 4
    rejection(lambda: run(named_literal, review_only=True), "failed")
    # Use a fixture with a known proof to test completion. No actual open
    # benchmark theorem is being asserted by these positive/negative controls.
    local = {**report["record"], "declaration": module + ".fixture",
             "arguments": [{"term": module + ".bit"}]}
    result = candidate.check_proof(local, project, module, module + ".correct")
    assert result["locally_verified"] and result["proof_axioms"] == []
    rejection(lambda: candidate.check_proof(local, project, module, module + ".wrong"), "positive instantiated goal")
    rejection(lambda: candidate.check_proof(local, project, module, module + ".unfinished"), "sorryAx")
    print("Verified candidate admission, positive staging, direct propositions, model pinning, evidence binding, "
          "typed terms, circular/axiomatic rejection and positive proof controls.")


def every_signature(project, scratch, plan=None):
    if plan is None:
        plan = json.loads((request.HERE / "import-plan.json").read_text())
    rows = [row for row in plan["cards"] if row["role"] != "proposition"]
    assert len(rows) == 24
    modules = sorted({row["local"]["import"] for row in rows} | {"GroupB.BBWitnessCheck"})
    candidate.run(["lake", "build", *["+" + m for m in modules]], project)
    file = scratch / "EveryAnswer.lean"
    script = "".join("import " + m + "\n" for m in modules)
    script += (request.HERE / "CandidateCheck.lean").read_text()
    for row in rows:
        names = []
        for j, a in enumerate(row["arguments"]):
            name = "Fixture" + row["id"][4:] + "Arg" + str(j)
            if a["type"] == "Bool":
                names.append("Bool.true" if j == 0 else "Bool.false")
                continue
            ty = a["type"]
            if ty == "Atlas500.B.BBWitness":
                value = "Atlas500.B.BBWitness.ofTable (fun _ _ => (false, false, none))"
            elif ty == "AtlasA.Lang → Prop":
                value = "fun _ => True"
            elif ty == "Option ℝ":
                value = "none"
            else:
                value = "by\n  repeat' intro\n  exact 0"
            script += f"\nnoncomputable def {name} : {ty} := {value}\n"
            names.append(name)
        terms = ", ".join("``" + n for n in names)
        decl = row["local"]["declaration"]
        forbidden = ", ".join("``" + n for n in candidate.RESERVED.get(row["id"], []))
        script += f"\nrun_cmd TCS500.Hosting.inspect ``{decl} #[{terms}] #[{forbidden}] false\n"
        if row["id"] == "TCS-6685":
            script += "#check_bb6_table " + names[0] + "\n"
    file.write_text(script)
    lines = candidate.run(["lake", "env", "lean", str(file)], project).splitlines()
    signatures = [json.loads(line.split(" ", 1)[1]) for line in lines if line.startswith("TCS500-SIGNATURE ")]
    expected = [[[a["name"], a["type"]] for a in row["arguments"]] for row in rows]
    if signatures != expected or not any(line.startswith("TCS500-BB6 ") for line in lines):
        raise AssertionError("Compiled signatures, candidate arguments or concrete Busy Beaver table differ from the plan.")
    print(f"Verified typed candidate applications for all {len(rows)} answer checkers.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lake-project", type=Path, required=True)
    parser.add_argument("--all-signatures", action="store_true", help="also exercise every candidate binder in the current plan")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="tcs500-answer-check-") as tmp:
        # Lake appends this directory after the existing project and dependency paths.
        old = os.environ.get("LEAN_PATH", "")
        os.environ["LEAN_PATH"] = os.pathsep.join([tmp, old]) if old else tmp
        checks(args.lake_project.resolve(), Path(tmp))
        if args.all_signatures:
            every_signature(args.lake_project.resolve(), Path(tmp))
