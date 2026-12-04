"""Compile the Hadwiger target and transfer lemmas using Mathlib 4.30.0."""
from hashlib import sha256
from pathlib import Path
import os
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent


def main():
    lean = os.environ.get("LEAN_BIN", "lean")
    with tempfile.TemporaryDirectory(prefix="tcs500-hadwiger-") as name:
        root = Path(name)
        env = os.environ.copy()
        library_dirs = [str(Path(d).resolve()) for d in env.get("LEAN_PATH", "").split(os.pathsep) if d]
        env["LEAN_PATH"] = os.pathsep.join([name, *library_dirs])
        files = []
        deps = [
            ("Lax342547/CliqueMinor.lean", "bb0e8c2d8512a987292394271189dbb5164820c9cde36f9892c8c1c0d32014a4"),
            ("Lax342547Proofs/CliqueMinor.lean", "d30fdbc9ba83eea6d81b7767d9b9fdf947cebffe29c321892044742a16499480"),
        ]
        for target, checksum in deps:
            data = (HERE / "Upstream" / target).read_bytes()
            if sha256(data).hexdigest() != checksum:
                raise ValueError("Unexpected source digest for " + target)
            dest = root / target
            dest.parent.mkdir(parents=True)
            # The library renamed this import between the local and archive versions.
            dest.write_text(data.decode().replace("Mathlib.Order.Lattice.Nat", "Mathlib.Data.Nat.Lattice"))
            files.append(Path(target))
        for target in ["Card.lean", "Checks.lean"]:
            code = (HERE / target).read_text()
            (root / target).write_text(code.replace("import Mathlib\n", "import Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring\n", 1))
            files.append(Path(target))
        for f in files:
            subprocess.run([lean, "-DautoImplicit=false", "-o", str(f.with_suffix(".olean")), str(f)], cwd=root, env=env, check=True)
        audit = """import Checks
#print axioms TCS500.Hadwiger.threshold_iff
#print axioms TCS500.Hadwiger.order_one
#print axioms TCS500.Hadwiger.refutes_of_gap
#print axioms TCS500.Hadwiger.fromArchivedCounterexamples
"""
        subprocess.run([lean, "--stdin"], text=True, input=audit, cwd=root, env=env, check=True)


if __name__ == "__main__":
    main()
