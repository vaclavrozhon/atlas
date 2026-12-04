#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

lean_bin=${LEAN_BIN:-lean}
version=$("$lean_bin" --version)
case "$version" in
    "Lean (version 4.33.1,"*|"Lean (version 4.30.0,"*) ;;
    *) echo "The tested versions are Lean 4.33.1 and 4.30.0. Found $version" >&2; exit 1 ;;
esac
echo "$version"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
mkdir "$build/Cerny"
export LEAN_PATH="$build"
check() {
    echo "Checking $1"
    "$lean_bin" -DautoImplicit=false -DwarningAsError=true -o "$build/$2.olean" "$1.lean"
}
check Cerny/Statement Cerny/Statement
check Cerny/Examples Cerny/Examples
(
    cd ThreeSum
    for module in EndStatement Pilot Card MachineChecks WidthBridge Adopted ChargedStream; do
        check "$module" "$module"
    done
)
"$lean_bin" -DautoImplicit=false CoreAudit.lean
if [[ "$version" == "Lean (version 4.33.1,"* ]]; then
    echo "Checking the proposed Černý target against its published definitions"
    python3 Cerny/Hosting/check.py --lean "$lean_bin"
fi
