"""Type-check the pinned Prove2Me theorem signature against the equivalence endpoint."""

from hashlib import sha256
from pathlib import Path
import subprocess


root = Path(__file__).resolve().parent
expected = {
    "HostedStatement.lean.txt": "8e65841c8a12a40212c15231fdbcde08148a87e52e918023aa01234a7fb1f9ef",
    "Frankl/HostedDefinitions.lean": "a95b31766666ae5eabc8b4b939e0dd9348531df7f5e9e69271f44469d99719d4",
}
for name, digest in expected.items():
    if sha256((root / name).read_bytes()).hexdigest() != digest:
        raise ValueError(f"{name} differs from the pinned Formalpedia export.")

# Preserve the published binder list and conclusion. Supply the proposed type
# as one extra hypothesis and check that the resulting theorem is the identity on it.
source = (root / "HostedStatement.lean.txt").read_text()
source = source.replace("import Definitions.hex_fe.hex_c3.Def_TenChallenges_Challenge_09", "import HostedFrankl\n\nuniverse u")
source = source.replace("theorem challenge_09 ", "theorem challenge_09 (h : TCS500.Frankl.Hosted.{u}) ")
source = source.replace("{U : Type*}", "{U : Type u}")
source = source.replace(":= by sorry", ":= h F hF hne")
source += "\nexample : TCS500.Frankl.Hosted.{u} → TCS500.Frankl.Hosted.{u} := @TenChallenges.challenge_09\n"
subprocess.run(["lean", "-DwarningAsError=true", "--stdin"], input=source, text=True, check=True)
print("Published binder list and conclusion match the locally proved equivalence.")
