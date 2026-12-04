#!/bin/sh
# Check the matrix card against Guo, Fang and Lu's actual pinned proof.
set -eu
pilot=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pin=ec64f1bcda0661b55f864627ba7e4be0fb815ac0
if [ "$#" -gt 1 ]; then
  echo "Usage: $0 [existing pinned Komlos checkout]" >&2
  exit 2
fi
if [ "$#" -eq 1 ]; then
  repo=$1
else
  repo=$(mktemp -d "${TMPDIR:-/tmp}/tcs500-komlos-source.XXXXXXXX")
  git init -q "$repo"
  git -C "$repo" fetch --depth 1 https://github.com/junwei-lu/Komlos.git "$pin"
  git -C "$repo" checkout -q --detach FETCH_HEAD
fi
cd -- "$repo"
test "$(git rev-parse HEAD)" = "$pin"
test -z "$(git status --porcelain --untracked-files=normal)"
lake exe cache get
lake build Komlos.Main
out=$(mktemp -d "${TMPDIR:-/tmp}/tcs500-komlos-audit.XXXXXXXX")
trap 'rm -rf "$out"' EXIT
for module in KomlosCard KomlosProof KomlosAudit; do
  cp "$pilot/$module.lean" "$out/"
done
for module in KomlosCard KomlosProof KomlosAudit; do
  lake env sh -c 'export LEAN_PATH="$1:$LEAN_PATH"; exec lean -R "$1" -o "$1/$2.olean" "$1/$2.lean"' sh "$out" "$module"
done
