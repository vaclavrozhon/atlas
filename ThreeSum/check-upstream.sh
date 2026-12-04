#!/usr/bin/env bash
# Rebuild the real solver and its adapted corollaries in the authors' pinned project.
set -euo pipefail
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 /path/to/anthropics-formal-math-checkout" >&2
    exit 2
fi
pilot=$(cd -- "$(dirname -- "$0")" && pwd)
upstream=$(cd -- "$1" && pwd)
pin=e1a4e6508154ea59f030480661590a9fe3018011
if [[ $(git -C "$upstream" rev-parse HEAD) != "$pin" ]]; then
    echo "Expected the authors' commit $pin" >&2
    exit 1
fi
git -C "$upstream" diff --quiet HEAD -- 3sum-apsp
if [[ -n $(git -C "$upstream" ls-files --others --exclude-standard -- 3sum-apsp) ]]; then
    echo "The upstream project has untracked sources. Use the pinned checkout." >&2
    exit 1
fi
cd "$upstream/3sum-apsp"
cmp EndStatement.lean "$pilot/EndStatement.lean"
lake build +ThreeSumApsp.Statements.EndStatement
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
for module in Pilot Card WidthBridge Adopted ChargedStream AdoptedProof; do
    cp "$pilot/$module.lean" "$out/"
    lake env sh -c 'export LEAN_PATH="$1:$LEAN_PATH"; exec lean -R "$1" -DautoImplicit=false -DwarningAsError=true -o "$1/$2.olean" "$1/$2.lean"' sh "$out" "$module"
done
cat > "$out/Audit.lean" <<'EOF'
import AdoptedProof
import Lean.Util.CollectAxioms
import Lean.Elab.Command

open Lean
run_cmd do
  let allowed := #[``propext, ``Classical.choice, ``Quot.sound]
  for name in #[``TCS500.ThreeSum.Adopted.publishedBound, ``TCS500.ThreeSum.Adopted.solution,
      ``TCS500.ThreeSum.Adopted.encodedThreeListSolution, ``TCS500.ThreeSum.Adopted.chargedThreeListSolution] do
    let axioms ← collectAxioms name
    for axiomName in axioms do
      unless allowed.contains axiomName do throwError "{name}: unexpected axiom {axiomName}"
    logInfo m!"{name}: {axioms}"
EOF
lake env sh -c 'export LEAN_PATH="$1:$LEAN_PATH"; exec lean -R "$1" -DwarningAsError=true "$1/Audit.lean"' sh "$out"
