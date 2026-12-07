"""Build and kernel-replay the shared Atlas declarations on the Prove2Me Lean pin."""
import argparse
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ATLAS = HERE.parent
MATHLIB_REV = "0df444a360eaa60ab8c11dca51a86af692955474"


def revision(path):
    return subprocess.check_output(["git", "-C", str(path), "rev-parse", "HEAD"], text=True).strip()


def prepare(mathlib, output):
    if revision(mathlib) != MATHLIB_REV:
        raise SystemExit(f"Expected Mathlib {MATHLIB_REV} at {mathlib}")
    toolchain = (mathlib / "lean-toolchain").read_text()
    if toolchain.strip() != "leanprover/lean4:v4.33.1":
        raise SystemExit(f"Unexpected Lean toolchain {toolchain.strip()}")
    if not (mathlib / ".lake/build/lib/lean/Mathlib.olean").is_file():
        raise SystemExit("Run 'lake exe cache get Mathlib' in the pinned Mathlib checkout first.")

    dependencies = json.loads((mathlib / "lake-manifest.json").read_text())["packages"]
    package_dirs = {"mathlib": mathlib}
    for dep in dependencies:
        checkout = mathlib / ".lake/packages" / dep["name"]
        if revision(checkout) != dep["rev"]:
            raise SystemExit(f"Unexpected revision for {dep['name']} in {checkout}")
        package_dirs[dep["name"]] = checkout.resolve()

    if output.exists() and any(output.iterdir()):
        raise SystemExit(f"The output directory must be empty: {output}")
    output.mkdir(parents=True, exist_ok=True)
    for group in ATLAS.glob("Group?"):
        shutil.copytree(group, output / group.name)
    shutil.copy2(ATLAS / "AtlasAudit.lean", output / "AtlasAudit.lean")
    config = (ATLAS / "lakefile.toml").read_text()
    source_pin = 'rev = "v4.30.0"'
    if config.count(source_pin) != 1:
        raise SystemExit("Could not identify the original Lake Mathlib dependency.")
    (output / "lakefile.toml").write_text(config.replace(source_pin, f'rev = "{MATHLIB_REV}"'))
    (output / "lean-toolchain").write_text(toolchain)

    manifest = json.loads((ATLAS / "lake-manifest.json").read_text())
    package = next(d for d in manifest["packages"] if d["name"] == "mathlib")
    package.update(rev=MATHLIB_REV, inputRev=MATHLIB_REV)
    manifest["packages"] = [package, *(dict(d, inherited=True) for d in dependencies)]
    (output / "lake-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    packages = output / ".lake/packages"
    packages.mkdir(parents=True)
    for name, path in package_dirs.items():
        (packages / name).symlink_to(path, target_is_directory=True)
    subprocess.run(["patch", "-p1", "-i", str(HERE / "compat-4.33.1.patch")],
                   cwd=output, check=True)


def verify(mathlib, output):
    prepare(mathlib, output)
    version = subprocess.check_output(["lake", "env", "lean", "--version"], cwd=output, text=True).strip()
    if "version 4.33.1," not in version:
        raise SystemExit(f"Expected the hosting compiler, found {version}")
    print(version, flush=True)
    targets = ["GroupA", "GroupB", "GroupC", "GroupD", "AtlasAudit"]
    subprocess.run(["lake", "build", *targets], cwd=output, check=True)
    subprocess.run(["lake", "env", "leanchecker", "-v", *targets], cwd=output, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mathlib", type=Path, help="Checkout at 0df444a with its complete Lake cache")
    parser.add_argument("--output", type=Path, help="Retain the verified Lake project in this empty directory")
    args = parser.parse_args()
    mathlib = args.mathlib.resolve()
    if args.output:
        verify(mathlib, args.output.resolve())
    else:
        with tempfile.TemporaryDirectory(prefix="tcs500-host-") as tmp:
            verify(mathlib, Path(tmp))


if __name__ == "__main__":
    main()
