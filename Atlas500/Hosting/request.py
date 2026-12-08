"""Print a Prove2Me request for one card without contacting the server."""
import argparse
import json
import re
from pathlib import Path

import candidate

HERE = Path(__file__).resolve().parent
ATLAS = HERE.parent
REPO = ATLAS.parent


def load(path):
    return json.loads(path.read_text())


def render(card_id, env, host_module, *, answer=None, approval=None, review_only=False,
           lake_project=None, proof_module=None, proof=None):
    plan = load(HERE / "import-plan.json")
    entry = next((r for r in plan["cards"] if r["id"] == card_id), None)
    if entry is None:
        raise ValueError(f"Unknown card ID: {card_id}")
    review = load(ATLAS / "semantic-review.json")["cards"][card_id]
    declaration = entry["local"]["declaration"]
    if review["declaration"] != declaration or entry["local"]["review"] != review["verdict"]:
        raise ValueError("Refresh the staging manifest and semantic review first.")
    if entry["local"]["review"] == "hold":
        raise ValueError("The semantic review identifies an unresolved mismatch. See semantic-review.json.")
    checking = entry["role"] != "proposition"
    if not checking and any([answer, approval, review_only, lake_project, proof_module, proof]):
        raise ValueError("Candidate admission applies only to declarations with answer arguments.")
    if checking and answer is None:
        raise ValueError("Supply a separate --answer file, then use --review-only before submitting its proof.")
    if not env and not host_module and "pilot_payload" in entry:
        return {**load(REPO / entry["pilot_payload"]["file"]), "private": True}
    if not env or not re.fullmatch(r"[0-9a-f]{40}", env):
        raise ValueError("Pass the target environment's 40-character lowercase Mathlib revision with --env.")
    if not host_module or not re.fullmatch(r"[A-Za-z_][A-Za-z_0-9]*(?:\.[A-Za-z_][A-Za-z_0-9]*)*", host_module):
        raise ValueError("Pass the exact server module exporting the local declaration with --host-module.")
    card = next(r for r in load(REPO / "cards.json")["cards"] if r["id"] == card_id)
    name = "TCS500.Atlas." + card_id.replace("-", "")
    imports = [host_module]
    goal = declaration
    public = entry.get("public_formulation")
    if public and host_module == public["import"]:
        goal = public["goal"]
    description = ""
    if checking:
        if review_only and approval is not None:
            raise ValueError("Choose --review-only or supply the completed --approval receipt.")
        if bool(proof) != bool(proof_module) or (review_only and proof):
            raise ValueError("Use --proof and --proof-module together with an approved candidate.")
        project = (lake_project or ATLAS).resolve()
        record = candidate.review_record(entry, answer, project, env, host_module, plan, card, review)
        if review_only:
            return candidate.receipt(record)
        if approval is not None:
            candidate.require_approval(record, approval)
        elif record["admission"] == "substantive_review":
            raise ValueError("This specification needs substantive mathematical review. Use --review-only, then --approval.")
        if proof:
            return candidate.check_proof(record, project, proof_module, proof)
        imports = record["imports"]
        goal = " ".join([declaration, *(a["term"] for a in record["arguments"])])
        name += ".Answer" + candidate.digest(record)[:24]
        description = "\n\nSubmitted candidate\n\n" + "\n".join(
            f"- **{a['name']}** ({a['term']}) — {a['specification']}" for a in record["arguments"])
        if "transitions_A0_to_F1" in record:
            table = record["transitions_A0_to_F1"]
            description += "\n\n| State | Read 0 | Read 1 |\n|---|---|---|"
            for i, label in enumerate("ABCDEF"):
                moves = []
                for write, right, next_state in table[2*i:2*i+2]:
                    dest = "HALT" if next_state is None else "ABCDEF"[next_state]
                    moves.append(f"{int(write)}, {'R' if right else 'L'}, {dest}")
                description += f"\n| {label} | {moves[0]} | {moves[1]} |"
        description += "\n\nProve the positive statement for these specific choices.\n\n" + card["answer_criterion"]
    url = "https://vaclavrozhon.github.io/atlas/index.html#" + card_id
    title = card["title"] + " (" + card_id + ")"
    if len(title) > 200:
        title = card["title"]
    if len(title) > 200:
        raise ValueError("Choose a title within the platform's limit of 200 characters.")
    definitions = card["definitions"]
    if isinstance(definitions, list):
        definitions = "\n\n".join(definitions)
    natural = card["formal"].strip() + "\n\n" + definitions.strip() + description
    natural = natural.replace("](definitions.html#", "](https://vaclavrozhon.github.io/atlas/definitions.html#")
    if review["verdict"] == "qualified":
        natural += "\n\nScope of this Lean formulation. " + review["check"]
    problem = {
        "theorem_name": name,
        "theorem_title": title,
        "natural_language_statement": natural,
        "preamble": "\n".join("import " + m for m in imports),
        "formal_statement": f"theorem {name} : {goal} := by sorry",
        "source": f"{card_id}, {card['title']}. {url}",
        "tags": ["tcs500", "theoretical-computer-science"],
    }
    return {"env": env, "private": True, "problems": [problem]}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("card_id", help="e.g. TCS-0001")
    parser.add_argument("--env", help="Mathlib revision of the environment in which the module was staged")
    parser.add_argument("--host-module", help="verified import path in that environment")
    parser.add_argument("--answer", type=Path, help="separately specified candidate JSON")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--review-only", action="store_true", help="typecheck the candidate and print a pending review receipt")
    mode.add_argument("--approval", type=Path, help="reviewed receipt for exactly this candidate")
    parser.add_argument("--lake-project", type=Path, help="trusted compiled staging project for the exact --env pin")
    parser.add_argument("--proof", help="check this compiled theorem against the approved positive goal instead of staging")
    parser.add_argument("--proof-module", help="import path of that theorem")
    args = parser.parse_args()
    try:
        payload = render(args.card_id.upper(), args.env, args.host_module,
                         answer=load(args.answer) if args.answer else None,
                         approval=load(args.approval) if args.approval else None,
                         review_only=args.review_only, lake_project=args.lake_project,
                         proof=args.proof, proof_module=args.proof_module)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(json.dumps(payload, ensure_ascii=False, indent=2))
