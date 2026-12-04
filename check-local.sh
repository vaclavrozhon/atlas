#!/usr/bin/env bash
# Replay the local 4.30 suites with one shared, pinned mathlib installation.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here/Komlos"
lean_prefix=$(lean --print-prefix)
export PATH="$lean_prefix/bin:$PATH"
[[ $(lean --version) == 'Lean (version 4.30.0,'* ]] || { echo 'This suite uses Lean 4.30.0.' >&2; exit 1; }
if [[ -n "${TCS500_PACKAGES:-}" ]]; then
    packages=$(cd "$TCS500_PACKAGES" && pwd)
else
    # Collect the actual Mathlib imports and the older names used by the two ports.
    {
        awk '$1 == "import" && $2 ~ /^Mathlib\./ {print $2}
             $1 == "public" && $2 == "import" && $3 ~ /^Mathlib\./ {print $3}' \
            "$here"/Komlos/*.lean "$here"/DistinctSubsetSums/*.lean "$here"/FranklUnionClosed/{Frankl/,}*.lean \
            "$here"/SAT/Upstream/*.lean "$here"/EFX/*.lean "$here"/Hadwiger/Upstream/*/*.lean
        echo Mathlib.Data.Nat.Lattice
        echo Mathlib.Data.Fintype.Basic
        echo Mathlib.Algebra.Order.BigOperators.Group.Finset
        echo Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring
    } | sort -u | awk '$0 != "Mathlib.Order.Lattice.Nat"' | xargs lake exe cache get
    packages="$here/Komlos/.lake/packages"
fi
pin=c5ea00351c28e24afc9f0f84379aa41082b1188f
[[ $(git -C "$packages/mathlib" rev-parse HEAD) == "$pin" ]]
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
LEAN_BIN="$lean_prefix/bin/lean" "$here/check-core.sh"

replay() {
    local project=$1
    shift
    local src="$here/$project" dest="$work/$project"
    mkdir -p "$dest/.lake"
    ln -s "$packages" "$dest/.lake/packages"
    cp "$src"/*.lean "$src/lean-toolchain" "$src/lakefile.toml" "$src/lake-manifest.json" "$dest/"
    if [[ -d "$src/Upstream" ]]; then cp -R "$src/Upstream" "$dest/"; fi
    if [[ -d "$src/Frankl" ]]; then cp -R "$src/Frankl" "$dest/"; fi
    (
        cd "$dest"
        echo "Building $project"
        lake build
        lake env leanchecker -v "$@"
    )
}
replay Komlos KomlosCard DahiaMatrixProof
replay DistinctSubsetSums SubsetSumCard EpochDisproof Disproof
replay FranklUnionClosed Frankl.Defs Frankl.Basic FranklCard Frankl.HostedDefinitions HostedFrankl
replay SAT ThreeSatStatement KSatStatement KSatFreeCodeStatement BenchmarkSAT AlignedSAT SATAudit
cd "$work/DistinctSubsetSums"
lake env python3 "$here/DistinctSubsetSums/check-hosting.py"
cd "$work/FranklUnionClosed"
lake env python3 "$here/FranklUnionClosed/check-hosting.py"
cd "$work/Komlos"
lake build Mathlib.Data.Real.Basic Mathlib.Data.Fintype.Basic Mathlib.Algebra.BigOperators.Fin \
    Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Tactic.NormNum \
    Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring \
    Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected Mathlib.Data.Fintype.Card Mathlib.Data.Nat.Lattice
lake env python3 "$here/EFX/check.py"
lake env python3 "$here/Hadwiger/check.py"
cd "$work/SAT"
lake env python3 "$here/SAT/check-platform.py"
