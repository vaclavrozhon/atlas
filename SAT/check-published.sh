#!/usr/bin/env bash
# Run the local cards against the actual proof library at its published Lean pin.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
pin=16a5ce41304fcdaea4e0be7c132e1c361dc26da5
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [[ $# -eq 0 ]]; then
    repo="$tmp/formal-math"
    git init -q "$repo"
    git -C "$repo" remote add origin https://github.com/anthropics/formal-math.git
    git -C "$repo" sparse-checkout init --cone
    git -C "$repo" sparse-checkout set eth
    git -C "$repo" fetch --filter=blob:none --depth 1 origin "$pin"
    git -C "$repo" checkout -q --detach FETCH_HEAD
elif [[ $# -eq 1 ]]; then
    repo=$(cd "$1" && pwd)
else
    echo 'Usage: check-published.sh [formal-math checkout]' >&2; exit 2
fi
test "$(git -C "$repo" rev-parse HEAD)" = "$pin"
git -C "$repo" diff --quiet HEAD -- eth
for f in ThreeSatStatement KSatStatement KSatFreeCodeStatement; do
    cmp "$here/Upstream/$f.lean" "$repo/eth/proof/statements/$f.lean"
done
cd "$repo/eth"
lake exe cache get
lake build FromPrinted.FreeCode
mkdir "$tmp/cards"
for f in BenchmarkSAT AlignedSAT PublishedAnswers; do
    cp "$here/$f.lean" "$tmp/cards/"
    lake env sh -c '
        export LEAN_PATH="$1:$LEAN_PATH"
        exec lean -R "$1" -DautoImplicit=false -o "$1/$2.olean" "$1/$2.lean"
    ' sh "$tmp/cards" "$f"
done
lake env sh -c 'export LEAN_PATH="$1:$LEAN_PATH"; exec leanchecker -v PublishedAnswers' sh "$tmp/cards"
