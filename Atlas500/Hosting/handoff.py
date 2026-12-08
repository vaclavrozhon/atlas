"""Build or check the Prove2Me staging plan from the reviewed Lean declarations.

Run after building Atlas500. The optional --lake-project can point at a clean
build of this edition with the same pinned dependencies. No network calls.
"""
import argparse
import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path

ATLAS = Path(__file__).resolve().parents[1]
REPO = ATLAS.parent
PLAN = Path(__file__).with_name("import-plan.json")
PILOT_PAYLOADS = {
    "TCS-0011": "EFX/problem.json",
    "TCS-6558": "Cerny/Hosting/problem.json",
}
# These goals can also be stated using the shared definitions already published
# on Prove2Me. The local probe checks each expression against its primary target.
PUBLIC_PROPOSITIONS = {
    "TCS-5088": ("Definitions.Def_TCS500_B_Learning", "Atlas500.B.tcs5088"),
    "TCS-6646": ("Definitions.Def_TCS500_B_Determinacy",
                 "∀ (A : Type) (M : Atlas500.B.Determinacy.Model A), Atlas500.B.Determinacy.zf M → "
                 "∀ a : Atlas500.B.Determinacy.Arithmetic M, Atlas500.B.Determinacy.DC M → "
                 "Atlas500.B.Determinacy.AD M a → Atlas500.B.Determinacy.conjecture M a"),
}
PUBLISHED_TARGET_MODULES = {"TCS-0441", "TCS-0724", "TCS-0969", "TCS-1029",
                            "TCS-5651", "TCS-5682", "TCS-6748", "TCS-7447"}
# These links describe comparisons documented in PLATFORM.md and the pilot
# projects. They do not establish an import of this edition's target.
PLATFORM_LINKS = {
    "TCS-0007": ("different_exponent", "theorems/f2b5622a-3bca-4b8f-92a1-381d10af16e3"),
    "TCS-0557": ("solver_in_adopted_model", "submissions/25f6d0e8-f754-4566-953f-4f42d2881dc9"),
    "TCS-6593": ("all_zero_theorem_in_adopted_encoding", "theorems/0ad3acfb-83ca-4629-8868-c1f3b253ddb8"),
    "TCS-6595": ("all_zero_theorem_in_adopted_encoding", "theorems/0ad3acfb-83ca-4629-8868-c1f3b253ddb8"),
    "TCS-6615": ("promised_inputs_only", "theorems/c438c837-a23e-4147-8879-bc8c8d96867a"),
    "TCS-6623": ("accepted_disproof_transfers_to_card", "submissions/20c74fa1-c106-4825-8c29-c4c4692dab38"),
    "TCS-6651": ("corresponding_conjecture", "theorems/8579f7a6-dc13-46f0-99e3-716e54248574"),
    "TCS-7314": ("bound_implies_card", "theorems/22be6be2-94e7-47b4-86c2-d6c868541e6c"),
    "TCS-7514": ("equivalent_density_statement", "theorems/c1306db3-e77b-47c6-93ec-11045fa87a5d"),
    "TCS-7516": ("dimension_seven_only", "theorems/38a78c5c-c6c7-4190-81e0-80beafecd860"),
    "TCS-7517": ("positive_speed_formulation", "theorems/27e04238-c7d0-4736-9c4b-df5c3b1bf0e6"),
    "TCS-7520": ("single_real_vector_transversal", "theorems/12fe52f7-88a6-4276-b888-1ad4e56638a7"),
}


def read(path):
    return json.loads(path.read_text())


def module_of(path):
    return ".".join(Path(path).with_suffix("").parts[1:])


def argument_types(rows, lake_project):
    imports = sorted({module_of(row["module"]) for row in rows})
    names = [row["declaration"] for row in rows]
    header = "\n".join(f"import {name}" for name in imports)
    name_list = ",\n".join("``" + name for name in names)
    aliases = "\n".join(f"example : {row['declaration']} = ({PUBLIC_PROPOSITIONS[row['id']][1]}) := rfl"
                        for row in rows if row["id"] in PUBLIC_PROPOSITIONS)
    source = header + "\nimport Lean\n" + aliases + "\n" + """
open Lean Meta Elab Command
set_option pp.fullNames true
set_option maxRecDepth 8192
set_option maxHeartbeats 0
-- These exercises check representative submission shapes, without assuming
-- answers or registering the instantiated expressions as problem solutions.
example : Prop := ¬ AtlasA.TCS0004
example : Prop := AtlasA.TCS7358 (3 / 2)
example : Prop := AtlasA.goodForMDPInPSpace
example : Prop := ¬ AtlasA.tcs5682
example : Prop := ¬ Atlas500.B.Determinacy.martinsConjecture
example : Prop := Atlas500.GroupC.calibrationExponent (3 / 4)
run_cmd do
  liftTermElabM do
    for n in #[NAMES] do
      let ty := (← getConstInfo n).type
      forallTelescope ty fun args tail => do
        unless tail == .sort .zero do throwError "Expected a proposition-valued target at {n}"
        let mut binders : Array (String × String) := #[]
        for arg in args do
          let d ← arg.fvarId!.getDecl
          binders := binders.push (d.userName.toString, (← ppExpr d.type).pretty 2048)
        IO.println <| Json.compress <| toJson (n.toString, binders)
""".replace("NAMES", name_list)
    with tempfile.TemporaryDirectory() as tmp:
        probe = Path(tmp) / "Probe.lean"
        probe.write_text(source)
        result = subprocess.run(["lake", "env", "lean", str(probe)], cwd=lake_project,
                                stdout=subprocess.PIPE, text=True)
    if result.returncode:
        raise SystemExit(result.stdout)
    shapes = dict(json.loads(line) for line in result.stdout.splitlines() if line.startswith("["))
    if set(shapes) != set(names):
        raise ValueError("Incomplete Lean reflection of answer arguments")
    return shapes


def pilot_import(row):
    file = Path(row["module"])
    # The core Černý suite compiles from the parent directory. Each other
    # pilot gets its own search path, including the two modules named Card.
    if file.parts[0] == "Cerny":
        return ".", ".".join(file.with_suffix("").parts)
    return file.parts[0], module_of(file)


def make_plan(lake_project):
    cards = read(REPO / "cards.json")["cards"]
    review_file = read(ATLAS / "semantic-review.json")
    audit = review_file["cards"]
    rows = [row for g in "ABCD" for row in read(ATLAS / f"Group{g}/review.json")]
    if len(rows) != 500 or [r["id"] for r in rows] != [c["id"] for c in cards] or len(audit) != 500:
        raise ValueError("Unmatched review, catalog or audit edition")
    for source in {r["module"] for r in rows}:
        if hashlib.sha256((REPO / source).read_bytes()).hexdigest() != review_file["sources_sha256"][source]:
            raise ValueError(f"{source}: refresh the semantic review for the current source")
    shapes = argument_types([r for r in rows if r["status"] != "pilot"], lake_project)
    entries = []
    for row, card in zip(rows, cards):
        key, decl = row["id"], row["declaration"]
        if audit[key]["declaration"] != decl:
            raise ValueError(f"{key}: refresh semantic-review.json for the selected declaration")
        pilot = row["status"] == "pilot"
        if pilot:
            base, module = pilot_import(row)
            text = (REPO / row["module"]).read_text()
            if not re.search(r'\b(?:abbrev|def)\s+' + re.escape(decl.split(".")[-1]) + r'\s*:\s*Prop\b', text):
                raise ValueError(f"{key}: check the pilot's declaration type in its separate project")
        else:
            base, module = "Atlas500", module_of(row["module"])
        args = [] if pilot else shapes[decl]
        if not args:
            role = "proposition"
        elif all(t == "Bool" for _, t in args):
            role = "decision_answer_checker"
        else:
            role = "submitted_answer_checker"
        parameters = [{"name": name, "type": ty} for name, ty in args]
        applied = " ".join([decl] + ["{" + name + "}" for name, _ in args])
        record = {
            "id": key, "title": card["title"],
            "local": {"source": row["module"], "module_root": base, "import": module,
                      "declaration": decl, "review": audit[key]["verdict"]},
            "role": role,
            "goals": {"prove": applied} if args else {"prove": decl, "disprove": "¬ " + decl},
        }
        if args:
            record["arguments"] = parameters
        if key in PUBLIC_PROPOSITIONS:
            public_module, goal = PUBLIC_PROPOSITIONS[key]
            record["public_formulation"] = {"import": public_module, "goal": goal}
        if key in PUBLISHED_TARGET_MODULES:
            record["public_formulation"] = {"import": "Definitions.Def_TCS500_Target_" + key[4:], "goal": decl}
        if key in PILOT_PAYLOADS:
            file = PILOT_PAYLOADS[key]
            payload = read(REPO / file)
            record["pilot_payload"] = {"file": file, "mathlib_rev": payload["env"],
                                       "theorem_name": payload["problems"][0]["theorem_name"],
                                       "local_check": "replayed with full upstream definitions on Lean 4.33.1",
                                       "server_import": {
                                           "status": "PUBLISHED",
                                           "visibility": "private",
                                           "verified_on_utc": "2026-12-07",
                                           "verified_on_pacific": "2026-12-06",
                                           "scope": "Same statement and imports under a private test theorem name. The canonical theorem name was not submitted in this check.",
                                       }}
        if key in PLATFORM_LINKS:
            relation, path = PLATFORM_LINKS[key]
            record["existing_comparison"] = {"relation": relation, "url": "https://prove2.me/" + path}
        entries.append(record)
    packages = read(ATLAS / "lake-manifest.json")["packages"]
    mathlib_rev = next(p["rev"] for p in packages if p["name"] == "mathlib")
    return {
        "format": "tcs500-prove2me-handoff-v1",
        "edition": "cards.json",
        "catalog_sha256": hashlib.sha256((REPO / "cards.json").read_bytes()).hexdigest(),
        "shared_lean_toolchain": (ATLAS / "lean-toolchain").read_text().strip(),
        "shared_mathlib_rev": mathlib_rev,
        "platform_compatibility": {
            "lean": "4.33.1",
            "mathlib_rev": "0df444a360eaa60ab8c11dca51a86af692955474",
            "shared_declarations": len(shapes),
            "check": "Local Lake build and independent leanchecker replay of the shared modules.",
            "reproducer": "Atlas500/Hosting/check_shared.py",
        },
        "semantic_review": "Atlas500/semantic-review.json",
        "hosting_status": "All 500 cards have verified public Prove2Me pages, including 476 theorems and 24 answer criteria. Atlas500/PROVE2ME.md lists every direct link. Browse the collection at https://prove2.me/formalpedia?q=tcs500cards. The earlier private pilot published separate test copies of the Černý and complete positive EFX statements.",
        "usage": {
            "proposition": "The public theorem accepts a proof of the positive proposition or a disproof via its negation.",
            "submitted_answer_checker": "Use Hosting/request.py --answer to submit concrete values or independently specified named Lean definitions. --review-only records automatic admission or any substantive review required by that card before staging its positive instantiated goal.",
            "environment": "Local module roots are relative to this repository. Stage the selected module dependencies in a compatible Prove2Me environment before constructing an API request.",
            "review": "Read the per-card semantic review and answer criterion before staging. Hold rows need repair. Qualified rows state any missing model bridge or manual grading condition.",
            "comparison": "Known related catalog entries are listed where a specific comparison was documented. Absence of an entry is unknown. Import status is separate from mathematical proof status.",
        },
        "cards": entries,
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lake-project", type=Path, default=ATLAS)
    parser.add_argument("--check", action="store_true", help="check the committed manifest without writing")
    args = parser.parse_args()
    result = json.dumps(make_plan(args.lake_project.resolve()), ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if PLAN.read_text() != result:
            raise SystemExit("The Prove2Me import plan is out of date.")
    else:
        PLAN.write_text(result)
