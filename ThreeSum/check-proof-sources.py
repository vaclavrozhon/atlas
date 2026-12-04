#!/usr/bin/env python3
"""Compare the accepted Prove2Me proof and Big O Speedrun receipt with our source."""

import hashlib
import json
from pathlib import Path
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
AUTHORS = "e1a4e6508154ea59f030480661590a9fe3018011"
SNAPSHOT = "1c722fbb72f12f5c9755891f9b71eba9c2d52fff"
FORMALPEDIA = f"https://raw.githubusercontent.com/prove2me/formalpedia/{SNAPSHOT}/envs/0df444a"
SOURCES = "https://bigospeedrun.com/sources"
TARGET = "ThreeSumApsp.endStatement_theorem_22_3SUM"


def get(url):
    with urlopen(url, timeout=40) as response:
        return response.read()


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    receipt = json.loads(get(f"{SOURCES}/anthropic-comparator-receipt.json"))
    require(receipt["state"] == "passed" and receipt["comparator_exit_code"] == 0,
            "Comparator did not accept")
    require(receipt["lean_kernel"] == receipt["nanoda"] == "accepted",
            "The receipt does not record two successful checker runs")
    require(TARGET in receipt["targets"] and receipt["upstream_commit"] == AUTHORS,
            "Unexpected target or source revision")
    statement = (HERE / "EndStatement.lean").read_bytes()
    require(digest(statement) == receipt["statement_sha256"], "Local statement differs")
    upstream = get(f"https://raw.githubusercontent.com/anthropics/formal-math/{AUTHORS}/"
                   "3sum-apsp/EndStatement.lean")
    require(statement == upstream, "Local specification differs from the authors' source")
    log = get(f"{SOURCES}/anthropic-comparator-endstatement.log")
    require(digest(log) == receipt["log_sha256"], "Receipt log hash differs")

    accepted = get(f"{FORMALPEDIA}/Solutions/hex_07/hex_f6/Sol_TrulySubquadratic3SUM_threeSum.lean")
    require(digest(accepted) == "bd719f03fde6d625e26a8b21cda40c7abdc84b86c9a5b216739ad46eee03e5ad",
            "Formalpedia solution hash differs")
    require(b"-- status  : ACCEPTED" in accepted and
            b"theorem solution : EndStatement.ThreeSum.SolvedInTime 1.9992 :=" in accepted,
            "The archived proof does not have the expected status and type")

    print(f"Published Comparator receipt: Lean and nanoda accepted {TARGET}.")
    print(f"Local statement matches the receipt and upstream commit {AUTHORS}.")
    print("Formalpedia: accepted proof 25f6d0e8-f754-4566-953f-4f42d2881dc9 "
          "has the expected SHA-256 and type.")
    print("Source and receipt comparison only. For a local proof rebuild run check-upstream.sh.")


if __name__ == "__main__":
    main()
