"""Print a Prove2Me request for one card without contacting the server."""
import argparse
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ATLAS = HERE.parent
REPO = ATLAS.parent


def load(path):
    return json.loads(path.read_text())


def render(card_id, env, host_module):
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
    if not env and not host_module and "pilot_payload" in entry:
        return {**load(REPO / entry["pilot_payload"]["file"]), "private": True}
    if entry["role"] != "proposition":
        raise ValueError("This card takes an independently specified answer. Read its typed goals in import-plan.json.")
    if not env or not re.fullmatch(r"[0-9a-f]{40}", env):
        raise ValueError("Pass the target environment's 40-character lowercase Mathlib revision with --env.")
    if not host_module or not re.fullmatch(r"[A-Za-z_][A-Za-z_0-9]*(?:\.[A-Za-z_][A-Za-z_0-9]*)*", host_module):
        raise ValueError("Pass the exact server module exporting the local declaration with --host-module.")
    card = next(r for r in load(REPO / "cards.json")["cards"] if r["id"] == card_id)
    name = "TCS500.Atlas." + card_id.replace("-", "")
    url = "https://vaclavrozhon.github.io/atlas/index.html#" + card_id
    title = card["title"] + " (" + card_id + ")"
    if len(title) > 200:
        title = card["title"]
    if len(title) > 200:
        raise ValueError("Choose a title within the platform's limit of 200 characters.")
    definitions = card["definitions"]
    if isinstance(definitions, list):
        definitions = "\n\n".join(definitions)
    natural = card["formal"].strip() + "\n\n" + definitions.strip()
    natural = natural.replace("](definitions.html#", "](https://vaclavrozhon.github.io/atlas/definitions.html#")
    if review["verdict"] == "qualified":
        natural += "\n\nScope of this Lean formulation. " + review["check"]
    problem = {
        "theorem_name": name,
        "theorem_title": title,
        "natural_language_statement": natural,
        "preamble": "import " + host_module,
        "formal_statement": f"theorem {name} : {declaration} := by sorry",
        "source": f"{card_id}, {card['title']}. {url}",
        "tags": ["tcs500", "theoretical-computer-science"],
    }
    return {"env": env, "private": True, "problems": [problem]}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("card_id", help="e.g. TCS-0001")
    parser.add_argument("--env", help="Mathlib revision of the environment in which the module was staged")
    parser.add_argument("--host-module", help="verified import path in that environment")
    args = parser.parse_args()
    try:
        payload = render(args.card_id.upper(), args.env, args.host_module)
    except ValueError as error:
        parser.error(str(error))
    print(json.dumps(payload, ensure_ascii=False, indent=2))
