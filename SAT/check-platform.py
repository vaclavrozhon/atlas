"""Check both projections with the upstream result as an explicit hypothesis."""
import os
from pathlib import Path
import subprocess

file = Path(__file__).resolve().with_name("PlatformAnswers.lean")
imports = "import Definitions.Def_KSatFreeCodeStatement\nimport Theorems.Thm_SatFree_allZero\n"
source = file.read_text()
if not source.startswith(imports):
    raise ValueError("Update the local check to match the dependency names.")
body = source.removeprefix(imports).replace("SatFree.allZero", "upstreamResult")

# This local environment has the pinned statement files; supplying the proved
# platform fact as a binder keeps the checked implications free of proof stubs.
program = """import AlignedSAT
set_option autoImplicit false
section
variable (upstreamResult : SatFree.AllZero)
include upstreamResult
""" + body + """
example : ¬ TCS500.SAT.AlignedETH := TCS500.SAT.Platform.ethAnswer upstreamResult
example : ¬ TCS500.SAT.AlignedSETH := TCS500.SAT.Platform.sethAnswer upstreamResult
end
#print axioms TCS500.SAT.Platform.ethAnswer
#print axioms TCS500.SAT.Platform.sethAnswer
"""
subprocess.run([os.environ.get("LEAN_BIN", "lean"), "--stdin"], input=program, text=True, check=True)
