"""Build the human index and executable Lean audit from the four review registers."""
import argparse
import collections
import hashlib
import json
import re
import urllib.parse
from pathlib import Path

root = Path(__file__).resolve().parent
bundle = root.parent
edition = json.loads((bundle / "cards.json").read_text())
cards = edition["cards"]
glossary = {e["id"]: e["text"] for e in edition["shared_definitions"]["entries"]}
report = json.loads((root / "semantic-review.json").read_text())
notes = report["cards"]
verdicts = {"aligned": "Aligned", "qualified": "Read qualification", "hold": "Hold"}
states = {"formalized", "adapted", "pilot", "partial", "skipped"}
labels = {"formalized": "Original target", "adapted": "Model or encoding variant",
          "pilot": "Existing pilot", "partial": "Partial or restricted target", "skipped": "Deferred"}
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--check", action="store_true", help="verify the generated artifacts without writing them")
parser.add_argument("--card", metavar="TCS-ID", help="show one original question and its selected Lean declaration")
args = parser.parse_args()
check = args.check

def save(path, contents):
    if check:
        if path.read_text() != contents:
            raise ValueError(f"Generated file is out of date: {path}")
    else:
        path.write_text(contents)

rows = []
for group in "ABCD":
    part = json.loads((root / f"Group{group}" / "review.json").read_text())
    if len(part) != 125:
        raise ValueError(f"Group {group} has {len(part)} records")
    rows.extend(part)
if len(cards) != 500 or [c["id"] for c in cards] != [r["id"] for r in rows]:
    raise ValueError("Review order must equal the pinned 500-card list")
if len({c["id"] for c in cards}) != 500:
    raise ValueError("Duplicate card ID")
if list(notes) != [card["id"] for card in cards]:
    raise ValueError("The semantic review must cover the current edition in order")
for name, digest in report["sources_sha256"].items():
    if hashlib.sha256((bundle / name).read_bytes()).hexdigest() != digest:
        raise ValueError(f"Source changed since the semantic review: {name}")
for card, row in zip(cards, rows):
    note = notes[card["id"]]
    terms = [(key, glossary[key]) for key in sorted(card.get("definition_refs", []))]
    inputs = [card["formal"], card["definitions"], card["answer_criterion"], terms]
    digest = hashlib.sha256(json.dumps(inputs, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
    if (note["statement_sha256"] != digest or note["declaration"] != row["declaration"]
            or note["verdict"] not in verdicts or not note["check"].strip()):
        raise ValueError(f"Semantic review and statement disagree for {card['id']}")
if args.card:
    key = args.card.upper()
    original = next((card for card in cards if card["id"] == key), None)
    if original is None:
        parser.error(f"No such card in the frozen TCS500 edition: {key}")
    review = next(row for row in rows if row["id"] == key)
    print(f"{key} · {original['title']}\n")
    print(original["formal"].strip(), "\n")
    print(labels[review["status"]], "·", review["note"])
    print(verdicts[notes[key]["verdict"]], "·", notes[key]["check"])
    if review["status"] == "pilot":
        print(f"\n{review['module']}\n{review['declaration']}")
    elif review["module"]:
        module = ".".join(Path(review["module"]).with_suffix("").parts[1:])
        print(f"\nimport {module}\n#print {review['declaration']}")
    raise SystemExit(0)

modules = set()
targets = []
index = ["# TCS500 statement index", "", "The numbering follows the frozen 500-card edition. Each row links to the Lean declaration or records the reason for deferral. A target is a question or an answer-checking predicate. Compiling it does not settle the problem.", ""]
counts = collections.Counter(r["status"] for r in rows)
index.extend(["| Review status | Cards |", "|---|---:|",
              *(f"| {labels[s]} | {counts[s]} |" for s in ("formalized", "adapted", "pilot", "partial", "skipped"))])
def card_url(card_id):
    return "https://vaclavrozhon.github.io/atlas/index.html#" + urllib.parse.quote(card_id)
for state in ("skipped", "partial"):
    group = [row["id"] for row in rows if row["status"] == state]
    if group:
        index.extend(["", f"**{labels[state]} ({len(group)})**  " +
                      ", ".join(f"[{key}]({card_url(key)})" for key in group)])
index.extend(["", "The [semantic review](SEMANTIC-REVIEW.md) explains the verdicts and the handling of submitted answers. Each final column compares the chosen target with its English question. [English statements and definitions](../cards.json) · [Documented platform matches](PLATFORM.md)", "",
              "| # | Card | Target | Formalization note | Semantic review |", "|---:|---|---|---|---|"])
flat = []
for i, (card, row) in enumerate(zip(cards, rows), 1):
    status = row["status"]
    if status not in states or not row["note"].strip():
        raise ValueError(row)
    link = labels[status]
    line = None
    if status == "skipped":
        if row["declaration"] is not None or row["module"] is not None:
            raise ValueError(row)
    else:
        src = bundle / row["module"]
        short = row["declaration"].split(".")[-1]
        lines = src.read_text().splitlines()
        line = next((j for j, t in enumerate(lines, 1) if re.search(
            rf"\b(?:def|theorem|abbrev|structure)\s+{re.escape(short)}(?=\s|:|\()", t)), None)
        if line is None:
            raise ValueError(f"{row['id']}: missing {short} in {src}")
        link = f"[{link}](../{row['module']}#L{line})"
        if status != "pilot":
            modules.add(".".join(src.relative_to(root).with_suffix("").parts))
            targets.append(row["declaration"])
    text = (card["id"] + " · " + card["title"]).replace("|", "&#124;")
    note = row["note"].replace("|", "&#124;").replace("\n", " ")
    comparison = notes[card["id"]]
    comment = comparison["check"].replace("|", "&#124;").replace("\n", " ")
    index.append(f"| {i} | [{text}]({card_url(card['id'])}) | {link} | {note} | **{verdicts[comparison['verdict']]}** · {comment} |")
    flat.append({"position": i, "id": card["id"], "title": card["title"], **row, "line": line})
if len(targets) != len(set(targets)):
    raise ValueError("A new target is reused for multiple benchmark cards")
save(root / "INDEX.md", "\n".join(index) + "\n")
save(root / "review.json", json.dumps(flat, ensure_ascii=False, indent=2) + "\n")
modules.update(".".join(p.relative_to(root).with_suffix("").parts) for p in root.glob("Group?/*.lean"))
supporting_theorems = [
    "TCS500.Full.D.traceNoOfSuperpolynomial",
    "AtlasA.Starling.decodePair_eq_some_iff",
    "AtlasA.Starling.convertible_iff_common_reduct",
    "AtlasA.CKA.semanticOrderDecidable_iff",
    "Atlas500.B.Extended.cubeLearning_iff",
    "Atlas500.B.Determinacy.martinsConjecture_iff",
    "Atlas500.GroupC.calibrationExponent_iff",
]
audit = [*(f"import {name}" for name in sorted(modules)), "import Lean.Util.CollectAxioms", "import Lean.Elab.Command",
         "", "open Lean", "", "set_option maxRecDepth 8192", "set_option maxHeartbeats 0", "", "/- The list is generated from the reviewed card IDs. -/", "run_cmd do",
         "  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]", "  let targets := #["]
audit.extend(f"    ``{name}{',' if i+1 < len(targets) else ']'}" for i, name in enumerate(targets))
audit.extend(["  for name in targets do",
              "    let mut output := (← getConstInfo name).type",
              "    while output.isForall do output := output.bindingBody!",
              "    unless output == .sort .zero do",
              '      throwError "{name} must be a proposition or return a proposition for a candidate answer"',
              "  let supportingTheorems := #["])
audit.extend(f"    ``{name}{',' if i+1 < len(supporting_theorems) else ']'}"
             for i, name in enumerate(supporting_theorems))
audit.extend(["  for name in targets ++ supportingTheorems do",
              "    let deps ← collectAxioms name", "    for dep in deps do", "      unless allowed.contains dep do",
              '        throwError "{name} depends on unexpected axiom {dep}"'])
save(root / "AtlasAudit.lean", "\n".join(audit) + "\n")
