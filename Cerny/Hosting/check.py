"""Check the proposed Prove2Me target against the local TCS500 card."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
SOURCE_SHA256 = "aa772a6af876cb1a244e0081703e80e3a5ce27b68125a967ba7dc8216f575987"


def definition_source(full):
    data = (HERE / "PublishedAutomata.lean").read_bytes()
    if hashlib.sha256(data).hexdigest() != SOURCE_SHA256:
        raise ValueError("The exported platform module differs from the reviewed revision.")
    source = data.decode("utf-8")
    if full:
        return source
    # The first three declarations depend only on Lean core. Keep their bodies verbatim.
    start = source.index("section Generic")
    end = source.index("/-- The length of a shortest synchronizing word.", start)
    return "namespace SyncPrefix.Huffman\n" + source[start:end] + "end Generic\nend SyncPrefix.Huffman\n"


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--lean", default="lean", help="Path to the Lean 4.33.1 executable")
    cli.add_argument("--full", action="store_true", help="Check the entire published definition module (needs Mathlib on LEAN_PATH)")
    args = cli.parse_args()
    version = subprocess.check_output([args.lean, "--version"], text=True)
    if "version 4.33.1," not in version:
        cli.error("Use the platform's Lean 4.33.1 toolchain.")
    problem, = json.loads((HERE / "problem.json").read_text())["problems"]
    header = "theorem " + problem["theorem_name"] + " :"
    statement = problem["formal_statement"]
    if not statement.startswith(header) or not statement.endswith(" := by sorry"):
        raise ValueError("Unexpected theorem header or submission placeholder")
    proposition = statement[len(header):-len(" := by sorry")]
    with tempfile.TemporaryDirectory(prefix="tcs500-cerny-hosting-") as name:
        root = Path(name)
        env = os.environ.copy()
        library_dirs = [str(Path(d).resolve()) for d in env.get("LEAN_PATH", "").split(os.pathsep) if d]
        env["LEAN_PATH"] = os.pathsep.join([name, *library_dirs])
        (root / "Cerny").mkdir()
        shutil.copyfile(HERE.parent / "Statement.lean", root / "Cerny/Statement.lean")
        (root / "Definitions").mkdir()
        module = Path("Definitions/Def_SyncPrefix_Huffman_Automata.lean")
        (root / module).write_text(definition_source(args.full))
        preamble = problem["preamble"] + "\n"
        (root / "PlatformSubmission.lean").write_text(preamble + statement + "\n")
        (root / "Readback.lean").write_text(
            preamble + "import Cerny.Statement\n"
            + "def hostedCard : Prop :=" + proposition + "\n"
            + "theorem sameCard : hostedCard ↔ TCS500.Cerny.Statement := Iff.rfl\n"
            + "#print axioms sameCard\n"
        )
        for source in [module, Path("Cerny/Statement.lean"), Path("PlatformSubmission.lean"), Path("Readback.lean")]:
            subprocess.run([args.lean, "-DautoImplicit=false", "-o", str(source.with_suffix(".olean")), str(source)],
                           cwd=root, env=env, check=True)
    print("Checked the submission signature and its definitional equivalence to the TCS500 card.")


if __name__ == "__main__":
    main()
