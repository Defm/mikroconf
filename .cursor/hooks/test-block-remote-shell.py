#!/usr/bin/env python3
"""Local checks for block-remote-shell.py (not a Cursor hook)."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / ".cursor" / "hooks" / "block-remote-shell.py"


def run(command: str, gate: Path) -> str:
    env = os.environ.copy()
    env["MIKROCONF_SSH_GATE_FILE"] = str(gate)
    proc = subprocess.run(
        [sys.executable, str(SCRIPT)],
        input=json.dumps({"command": command}),
        text=True,
        capture_output=True,
        cwd=str(ROOT),
        env=env,
    )
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr)
    return json.loads(proc.stdout)["permission"]


def main() -> int:
    ok = True
    with tempfile.TemporaryDirectory() as tmp:
        gate = Path(tmp) / "gate.json"
        cases = [
            ("local", "rg chain=input src/config/anna.safe.rsc", "allow"),
            ("first-chr", "ssh automation@usetheforce.io '/system identity print'", "ask"),
            ("second-chr", "ssh automation@usetheforce.io '/system identity print'", "deny"),
            ("two-in-one", "ssh automation@a.example true; ssh automation@b.example true", "deny"),
            ("first-canary", "ssh -o HostKeyAlias=capxl automation@capxl.home true", "allow"),
            ("second-canary", "ssh -o HostKeyAlias=capxl automation@capxl.home true", "allow"),
            (
                "two-canary",
                "ssh -o HostKeyAlias=anna automation@anna.home true; ssh -o HostKeyAlias=anna automation@anna.home true",
                "deny",
            ),
        ]
        for name, command, expect in cases:
            got = run(command, gate)
            status = "OK" if got == expect else "FAIL"
            print(f"{status} {name}: expect={expect} got={got}")
            if got != expect:
                ok = False
    print("ALL_OK" if ok else "SOME_FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
