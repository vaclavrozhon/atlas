#!/usr/bin/env bash
# Replay every indexed target outside the nine card-specific pilot projects.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/Atlas500"
prefix=$(lean --print-prefix)
export PATH="$prefix/bin:$PATH"
[[ $(lean --version) == 'Lean (version 4.30.0,'* ]]
python3 index.py --check
if [[ -n "${TCS500_PACKAGES:-}" ]]; then
  packages=$(cd "$TCS500_PACKAGES" && pwd)
else
  awk '$1 == "import" && $2 ~ /^Mathlib\./ {print $2}' Group*/*.lean | sort -u | xargs lake exe cache get
  packages="$PWD/.lake/packages"
fi
[[ $(git -C "$packages/mathlib" rev-parse HEAD) == c5ea00351c28e24afc9f0f84379aa41082b1188f ]]
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/.lake"
ln -s "$packages" "$work/.lake/packages"
cp -R Group? AtlasAudit.lean lakefile.toml lake-manifest.json lean-toolchain "$work/"
cd "$work"
lake build
# Each prefix selects every compiled module in that group.
LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}" lake env leanchecker -v GroupA GroupB GroupC GroupD AtlasAudit
