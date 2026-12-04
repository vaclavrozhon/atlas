"""Check the actual Prove2Me payload, then fill it with the locally proved theorem."""

import json
from pathlib import Path
import subprocess


def main():
    root = Path(__file__).resolve().parent
    payload = json.loads((root / "problem.json").read_text())
    manifest = json.loads((root / "lake-manifest.json").read_text())
    mathlib = next(pkg for pkg in manifest["packages"] if pkg["name"] == "mathlib")
    if payload["env"] != mathlib["rev"]:
        raise ValueError("The hosted environment differs from the local Mathlib pin.")

    problem, = payload["problems"]
    statement = problem["formal_statement"]
    placeholder = " := by sorry"
    if not statement.startswith("theorem " + problem["theorem_name"] + " :") or not statement.endswith(placeholder):
        raise ValueError("The declaration must name its Prove2Me target and carry its placeholder.")

    source = problem["preamble"] + "\n\n" + statement
    subprocess.run(["lean", "--stdin"], input=source, text=True, check=True)
    proof = "import Disproof\n" + source.removesuffix(placeholder)
    proof += " := TCS500.DistinctSubsetSums.counterexamples\n"
    proof += "#print axioms " + problem["theorem_name"] + "\n"
    subprocess.run(["lean", "-DwarningAsError=true", "--stdin"], input=proof, text=True, check=True)


if __name__ == "__main__":
    main()
