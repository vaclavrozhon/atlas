"""Admission and local proof checking for a named, independently specified answer."""
import hashlib
from fractions import Fraction
import json
import re
import subprocess
import shutil
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
NAME = re.compile(r"[A-Za-z_][A-Za-z_0-9']*(?:\.[A-Za-z_][A-Za-z_0-9']*)*")
# These quantities are precisely what the corresponding card asks to determine.
RESERVED = {
    "TCS-6785": ["AtlasA.spannerExponent"],
    "TCS-7358": ["AtlasA.steinerOptRatio"],
    "TCS-5407": ["Atlas500.B.MatroidOracle.optimum"],
    "TCS-7319": ["Atlas500.GroupC.TCS7319"],
    "TCS-5651": ["AtlasA.buchiRecognition"],
}


# These cards explicitly require a noncircular characterization, an independent
# specification, or substantive structural/class content beyond the Lean predicate.
REVIEW_OF_SPECIFICATION = {
    "TCS-6785", "TCS-7358", "TCS-5651", "TCS-0969", "TCS-0724", "TCS-5407",
    "TCS-7447", "TCS-6519", "TCS-0029", "TCS-6526", "TCS-7184", "TCS-7319", "TCS-1010", "TCS-6665", "TCS-7210",
    "TCS-4524", "TCS-1029", "TCS-6748", "TCS-0441", "TCS-7534",
}


def rational_literal(data, ty):
    if ty == "Option ℝ" and data is None:
        return "(none : Option ℝ)"
    if ty not in ("ℝ", "ℚ", "Option ℝ"):
        raise ValueError(f"Use a named answer for a binder of type {ty}.")
    if not isinstance(data, dict) or set(data) != {"numerator", "denominator"}:
        raise ValueError("Use integer numerator and positive integer denominator fields for a rational literal.")
    n, d = data["numerator"], data["denominator"]
    if type(n) is not int or type(d) is not int or d < 1:
        raise ValueError("The numerator must be an integer and the denominator a positive integer.")
    value = Fraction(n, d)
    scalar = "ℚ" if ty == "ℚ" else "ℝ"
    term = f"(({value.numerator} : {scalar}) / {value.denominator})"
    return f"(some {term})" if ty == "Option ℝ" else term


def digest(data):
    return hashlib.sha256(json.dumps(data, sort_keys=True, ensure_ascii=False,
                                     separators=(",", ":")).encode()).hexdigest()


def identifier(name):
    if not isinstance(name, str) or not NAME.fullmatch(name):
        raise ValueError(f"Expected a qualified Lean declaration or module name, found {name!r}.")
    return name


def required_text(obj, key):
    text = obj.get(key)
    if not isinstance(text, str) or not text.strip():
        raise ValueError("Supply a nonempty " + key + ".")
    return text.strip()


def run(command, project):
    proc = subprocess.run(command, cwd=project, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True)
    if proc.returncode:
        tail = [line for line in proc.stdout.splitlines() if not line.startswith("TCS500-MODULE ")]
        raise ValueError("Local verification failed.\n" + "\n".join(tail[-20:]))
    return proc.stdout.strip()


def verify_project(project, revision, plan):
    version = {plan["shared_mathlib_rev"]: plan["shared_lean_toolchain"].split(":v")[-1],
               plan["platform_compatibility"]["mathlib_rev"]: plan["platform_compatibility"]["lean"]}.get(revision)
    if not version:
        raise ValueError("Use a pinned environment listed in the import plan.")
    manifest = json.loads((project / "lake-manifest.json").read_text())
    packages = project / manifest["packagesDir"]
    mathlib = next(p for p in manifest["packages"] if p["name"] == "mathlib")
    if mathlib["rev"] != revision or run(["git", "rev-parse", "HEAD"], packages / "mathlib") != revision:
        raise ValueError("The staging project's Mathlib checkout does not match --env.")
    actual = run(["lake", "env", "lean", "--version"], project)
    if f"version {version}," not in actual:
        raise ValueError(f"Expected Lean {version}, found {actual}.")
    return actual


def normalize(entry, proposal):
    if not isinstance(proposal, dict) or proposal.get("card_id") != entry["id"]:
        raise ValueError("The candidate must identify the requested card.")
    imports = proposal.get("imports", [])
    if not isinstance(imports, list):
        raise ValueError("imports must be a list of compiled Lean modules.")
    declared = proposal.get("arguments")
    if not isinstance(declared, dict) or set(declared) != {a["name"] for a in entry["arguments"]}:
        raise ValueError("Supply exactly the argument names listed in import-plan.json.")
    result = []
    for expected in entry["arguments"]:
        field = declared[expected["name"]]
        if not isinstance(field, dict):
            raise ValueError("Each argument needs its term, specification and independence_evidence.")
        arg = dict(expected)
        if entry["role"] == "decision_answer_checker":
            term = field.get("term")
            if type(term) is not bool:
                raise ValueError("For a Boolean answer supply the JSON literal true or false.")
            arg["term"] = "Bool.true" if term else "Bool.false"
            arg["automatic"] = "Boolean literal"
        elif "literal" in field:
            literal = rational_literal(field["literal"], expected["type"])
            arg.update(term=identifier(field["term"]) if "term" in field else literal,
                       literal=literal, automatic="Explicit scalar literal")
        elif entry["id"] == "TCS-6685":
            arg.update(term=identifier(field.get("term")), automatic="Kernel-reduced twelve-transition table")
        else:
            arg.update(term=identifier(field.get("term")),
                       specification=required_text(field, "specification"),
                       independence_evidence=required_text(field, "independence_evidence"))
        if "automatic" in arg:
            # Display the checked value. Optional prose cannot change its meaning.
            arg["specification"] = arg.get("literal", arg["term"])
            arg["independence_evidence"] = arg["automatic"]
        result.append(arg)
    return sorted(set(map(identifier, imports))), result


def probe(project, modules, function, names, extras, bb6_term=None, declarations=""):
    source = (HERE / "CandidateCheck.lean").read_text()
    if bb6_term:
        modules = [*modules, "GroupB.BBWitnessCheck"]
    source = "".join("import " + identifier(m) + "\n" for m in modules) + source + "\n" + declarations + "\n"
    joined = lambda ns: ", ".join("``" + identifier(n) for n in ns)
    source += "\nrun_cmd TCS500.Hosting." + function + " " + " ".join(
        "``" + identifier(n) for n in names) + " " + " ".join("#[" + joined(group) + "]" for group in extras) + "\n"
    if bb6_term:
        source += "#check_bb6_table " + identifier(bb6_term) + "\n"
    with tempfile.TemporaryDirectory(prefix="tcs500-candidate-") as tmp:
        file = Path(tmp) / "Inspect.lean"
        file.write_text(source)
        return run(["lake", "env", "lean", str(file)], project).splitlines()


def verified_sources(project, module_names, ported):
    atlas = HERE.parent
    overrides = {}
    if ported:
        patch = (HERE / "compat-4.33.1.patch").read_text()
        paths = re.findall(r"^--- a/(.+)$", patch, re.MULTILINE)
        with tempfile.TemporaryDirectory(prefix="tcs500-model-") as tmp:
            root = Path(tmp)
            for rel in paths:
                (root / rel).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(atlas / rel, root / rel)
            run(["patch", "-p1", "-i", str(HERE / "compat-4.33.1.patch")], root)
            overrides = {rel: (root / rel).read_bytes() for rel in paths}
    for mod in module_names:
        if not re.fullmatch(r"Group[ABCD]\.[\w.]+", mod):
            continue
        rel = mod.replace(".", "/") + ".lean"
        if (project / rel).read_bytes() != overrides.get(rel, (atlas / rel).read_bytes()):
            raise ValueError(f"The staged source of {mod} differs from the reviewed edition.")


def module_receipt(project, lines):
    # The compiler reports all imports, including transitive dependencies. Hash
    # every binary outside the toolchain and pinned Lake dependency builds.
    prefix = Path(run(["lake", "env", "lean", "--print-prefix"], project)).resolve()
    manifest = json.loads((project / "lake-manifest.json").read_text())
    depbase = project / manifest["packagesDir"]
    # Only the official dependency set is covered by the Mathlib pin. An
    # additional package may itself contain the submitted answer or a helper.
    mathlib = depbase / "mathlib"
    upstream = json.loads((mathlib / "lake-manifest.json").read_text())["packages"]
    locked = {p["name"]: p["rev"] for p in upstream}
    locked["mathlib"] = run(["git", "rev-parse", "HEAD"], mathlib)
    pins = []
    for p in manifest["packages"]:
        checkout = depbase / p["name"]
        if p.get("rev") == locked.get(p["name"]) and p["name"] in locked:
            if run(["git", "rev-parse", "HEAD"], checkout) != p["rev"]:
                raise ValueError("The installed dependency differs from the pinned checkout: " + p["name"])
            pins.append((checkout / ".lake/build").resolve())
    modules = {}
    for line in lines:
        if not line.startswith("TCS500-MODULE "):
            continue
        mod, filename = json.loads(line.removeprefix("TCS500-MODULE "))
        path = Path(filename)
        path = (project / path).resolve()
        if path.is_relative_to(prefix) or any(path.is_relative_to(dep) for dep in pins):
            continue
        # Newer Lean splits internal material among several .olean parts.
        for part in [path, path.with_suffix(".olean.private"), path.with_suffix(".olean.server")]:
            if part.is_file():
                modules[mod + str(part)[len(str(path)):]] = hashlib.sha256(part.read_bytes()).hexdigest()
    return modules


def probe_arguments(arguments):
    decls = []
    names = []
    for i, arg in enumerate(arguments):
        if "literal" not in arg:
            names.append(arg["term"])
            continue
        local = f"TCS500.Hosting.ConcreteValue{i}"
        # Both the type and literal have been constructed using the scalar
        # allowlist. Named candidates must reduce to the declared literal.
        decls.append(f"noncomputable def {local} : {arg['type']} := {arg['literal']}")
        if arg["term"] != arg["literal"]:
            name = identifier(arg["term"])
            decls.append(f"example : {name} = {local} := rfl")
            names.append(name)
        else:
            names.append(local)
    return names, "\n".join(decls)


def review_record(entry, proposal, project, revision, host_module, plan, card, review):
    imports, args = normalize(entry, proposal)
    version = verify_project(project, revision, plan)
    modules = sorted(set([identifier(host_module), *imports]))
    terms, decls = probe_arguments(args)
    original_module = entry["local"]["import"]
    run(["lake", "build", "+" + identifier(original_module)], project)
    decl = entry["local"]["declaration"]
    reserved = RESERVED.get(entry["id"], [])
    busy_beaver = entry["id"] == "TCS-6685"
    if busy_beaver:
        run(["lake", "build", "+GroupB.BBWitnessCheck"], project)
    lines = probe(project, modules, "inspect", [decl], [terms, reserved], terms[0] if busy_beaver else None, decls)
    ax = [json.loads(s.removeprefix("TCS500-CHECK ")) for s in lines if s.startswith("TCS500-CHECK ")]
    signatures = [json.loads(s.removeprefix("TCS500-SIGNATURE ")) for s in lines if s.startswith("TCS500-SIGNATURE ")]
    expected = [[a["name"], a["type"]] for a in entry["arguments"]]
    if signatures != [expected]:
        raise ValueError("Compiled argument types differ from the import plan. Refresh it for this edition.")
    origins = [json.loads(s.removeprefix("TCS500-ORIGIN ")) for s in lines if s.startswith("TCS500-ORIGIN ")]
    if origins != [original_module]:
        raise ValueError("The server-facing module must export the reviewed Lean declaration from " + original_module)
    artifacts = module_receipt(project, lines)
    if original_module not in artifacts:
        raise ValueError("Cannot identify the reviewed model among the pinned project binaries.")
    group_modules = [m for m in artifacts if not m.endswith((".private", ".server"))]
    verified_sources(project, group_modules, revision == plan["platform_compatibility"]["mathlib_rev"])
    if len(ax) != 1:
        raise ValueError("Missing Lean admission result.")
    record = {"format": "tcs500-candidate-v1", "card_id": entry["id"], "declaration": decl,
            "imports": modules, "arguments": args, "candidate_axioms": ax[0],
            "reserved_dependencies": [decl, *reserved], "mathlib_rev": revision, "lean": version,
            "card_sha256": digest({k: card[k] for k in ["formal", "definitions", "answer_criterion"]}),
            "semantic_check": review["check"], "local_modules_sha256": artifacts}
    if busy_beaver:
        tables = [json.loads(s.removeprefix("TCS500-BB6 ")) for s in lines if s.startswith("TCS500-BB6 ")]
        if len(tables) != 1 or len(tables[0]) != 12:
            raise ValueError("The candidate does not reduce to twelve explicit BB(6) transitions.")
        record["transitions_A0_to_F1"] = tables[0]
    record["admission"] = ("concrete" if all("automatic" in a for a in args) else
                           "substantive_review" if entry["id"] in REVIEW_OF_SPECIFICATION else "specified")
    return record


def receipt(record):
    return {"candidate_sha256": digest(record), "record": record,
            "decision": "pending" if record["admission"] == "substantive_review" else "admitted",
            "reviewer": "", "assessment": ""}


def require_approval(record, approval):
    if not isinstance(approval, dict) or approval.get("candidate_sha256") != digest(record) or approval.get("record") != record:
        raise ValueError("The approval does not bind this exact candidate, installed model, evidence and edition. Repeat --review-only.")
    if record["admission"] != "substantive_review" and approval.get("decision") == "admitted":
        return
    if approval.get("decision") != "approved":
        raise ValueError("The independent candidate review is pending or declined.")
    required_text(approval, "reviewer")
    required_text(approval, "assessment")


def check_proof(record, project, module, name):
    terms, decls = probe_arguments(record["arguments"])
    lines = probe(project, sorted(set([identifier(module), *record["imports"]])), "inspectProof",
                  [record["declaration"], identifier(name)], [terms], declarations=decls)
    found = [json.loads(s.removeprefix("TCS500-PROOF ")) for s in lines if s.startswith("TCS500-PROOF ")]
    if len(found) != 1:
        raise ValueError("Missing Lean proof verification result.")
    return {"card_id": record["card_id"], "candidate_sha256": digest(record),
            "proof": name, "goal": " ".join([record["declaration"], *(a["term"] for a in record["arguments"])]),
            "proof_axioms": found[0], "mathlib_rev": record["mathlib_rev"], "locally_verified": True}
