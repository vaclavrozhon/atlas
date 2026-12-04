#!/usr/bin/env bash
# Recompile Davis's published proof with the atlas, then check the imported proof terms.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
atlas="$here/../Atlas500"
revision=18018627681269b1a4f021bf6d39b64c403f98b2
upstream=""
packages=""

# Resolve optionally supplied relative paths before changing directories.
if [[ -n "${TCS500_DAVIS_REPO:-}" ]]; then
  upstream=$(cd "$TCS500_DAVIS_REPO" && pwd)
fi
if [[ -n "${TCS500_PACKAGES:-}" ]]; then
  packages=$(cd "$TCS500_PACKAGES" && pwd)
fi
cd "$atlas"
prefix=$(lean --print-prefix)
export PATH="$prefix/bin:$PATH"
[[ $(lean --version) == 'Lean (version 4.30.0,'* ]]
if [[ -z "$packages" ]]; then
  lake exe cache get Mathlib.Logic.Relation
  packages="$PWD/.lake/packages"
fi
[[ $(git -C "$packages/mathlib" rev-parse HEAD) == c5ea00351c28e24afc9f0f84379aa41082b1188f ]]

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [[ -z "$upstream" ]]; then
  upstream="$work/upstream"
  git init --quiet "$upstream"
  git -C "$upstream" fetch --quiet --depth=1 https://github.com/sigilante/lean-ski.git "$revision"
fi
[[ $(git -C "$upstream" rev-parse "$revision^{commit}") == "$revision" ]]
git -C "$upstream" archive "$revision" Ski LICENSE | tar -xf - -C "$work"
mkdir -p "$work/.lake" "$work/GroupA"
ln -s "$packages" "$work/.lake/packages"
cp GroupA/{Computation,Starling}.lean "$work/GroupA/"
cp lakefile.toml lake-manifest.json lean-toolchain "$here/Davis.lean" "$here/Audit.lean" "$work/"
cd "$work"
cat >>lakefile.toml <<'EOF'

[[lean_lib]]
name = "Ski"
globs = ["Ski.+"]

[[lean_lib]]
name = "Davis"
EOF
# Building Davis selects the transitive import closure of Ski.SmallJoin.
lake build Davis
lake env lean Audit.lean
LEAN_NUM_THREADS="${LEAN_NUM_THREADS:-2}" lake env leanchecker -v Ski GroupA Davis
