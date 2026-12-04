#!/bin/sh
# Independently replay the pinned proof archive before applying the TCS500 adapter.
set -eu
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 /path/to/hadwiger-counterexample" >&2
  exit 2
fi
card_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
archive_dir=$(CDPATH='' cd -- "$1" && pwd)
pin=7681499cc08e2ba78b6470d47d2983fdf3fbaed8
test "$(git -C "$archive_dir" rev-parse HEAD)" = "$pin"
test -z "$(git -C "$archive_dir" status --porcelain --untracked-files=normal)"
cd -- "$archive_dir"
lax build . --replay
python3 scripts/check_completion.py
cd proofs
lake build Lax342547Proofs.Counterexample Lax342547Proofs.CliqueMinor
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
for module in Card Checks Negative; do
  cp "$card_dir/$module.lean" "$tmpdir/"
  lake env sh -c 'export LEAN_PATH="$1:$LEAN_PATH"; exec lean -DautoImplicit=false -R "$1" -o "$1/$2.olean" "$1/$2.lean"' sh "$tmpdir" "$module"
done
