"""Check the EFX card against the pinned published Prove2Me definitions."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import json
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
DEFINITION = HERE / "Upstream/Def_ParetoEFX296_Approx_Setting.lean"
SHA256 = "cd4af494af489fafd646a1f1dac0edb0ecc0ce783ad3aae9759c5a221f9aa790"


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--full", action="store_true",
                     help="Compile the byte-for-byte platform module with the pinned Lean 4.33.1 and Mathlib")
    args = cli.parse_args()
    lean = os.environ.get("LEAN_BIN", "lean")
    if args.full and "version 4.33.1," not in subprocess.check_output([lean, "--version"], text=True):
        cli.error("The full hosting check needs the platform's Lean 4.33.1 toolchain.")
    data = DEFINITION.read_bytes()
    if sha256(data).hexdigest() != SHA256:
        raise ValueError("The published allocation module differs from the reviewed revision.")
    source = data.decode()
    # The 4.30 compatibility build uses the Mathlib modules needed here.
    # The module body, including every imported definition, remains identical.
    imports = """import Mathlib.Data.Real.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
"""
    with tempfile.TemporaryDirectory(prefix="tcs500-efx-") as tmp:
        root = Path(tmp)
        module = Path("Definitions/Def_ParetoEFX296_Approx_Setting.lean")
        (root / module.parent).mkdir()
        module_source = source if args.full else source.replace("import Mathlib\n", imports, 1)
        (root / module).write_text(module_source)
        for filename in ["Card.lean", "Checks.lean"]:
            shutil.copyfile(HERE / filename, root / filename)
        env = os.environ.copy()
        library_dirs = [str(Path(d).resolve()) for d in env.get("LEAN_PATH", "").split(os.pathsep) if d]
        env["LEAN_PATH"] = os.pathsep.join([tmp, *library_dirs])
        for name in [module, Path("Card.lean"), Path("Checks.lean")]:
            subprocess.run([lean, "-DautoImplicit=false", "-o", str(name.with_suffix(".olean")), str(name)],
                           cwd=root, env=env, check=True)
        proposal, = json.loads((HERE / "problem.json").read_text())["problems"]
        formal = proposal["formal_statement"]
        prefix = "theorem " + proposal["theorem_name"] + " :"
        if not formal.startswith(prefix) or not formal.endswith(" := by sorry"):
            raise ValueError("Unexpected open-problem statement format")
        proposition = formal[len(prefix):-len(" := by sorry")]
        signature = proposal["preamble"] + "\n" + formal + "\n"
        subprocess.run([lean, "-DautoImplicit=false", "--stdin"], input=signature,
                       text=True, cwd=root, env=env, check=True)
        readback = "import Card\n" + proposal["preamble"] + "\n"
        readback += "def hostedEFX : Prop :=" + proposition + "\n"
        readback += "theorem sameTarget : hostedEFX ↔ TCS500.EFX.Statement := Iff.rfl\n#print axioms sameTarget\n"
        subprocess.run([lean, "-DautoImplicit=false", "--stdin"], input=readback,
                       text=True, cwd=root, env=env, check=True)
        audit = """import Checks
#print axioms TCS500.EFX.ofAllGoods
#print axioms TCS500.EFX.exists_of_goods_le_agents
#print axioms TCS500.EFX.positiveGoodConventionDiffers
"""
        subprocess.run([lean, "--stdin"], input=audit, text=True, cwd=root, env=env, check=True)


if __name__ == "__main__":
    main()
