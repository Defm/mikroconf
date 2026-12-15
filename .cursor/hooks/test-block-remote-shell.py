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


def run(command: str, gate: Path, env_extra: dict[str, str] | None = None) -> str:
    env = os.environ.copy()
    env["MIKROCONF_SSH_GATE_FILE"] = str(gate)
    # Isolate from a live canary flag on the developer machine.
    env["MIKROCONF_CHR_SSH_STAGE_BYPASS_FILE"] = str(gate.parent / "no-bypass-flag")
    env.pop("MIKROCONF_CHR_SSH_STAGE_BYPASS", None)
    if env_extra:
        env.update(env_extra)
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
        bypass = Path(tmp) / "chr-bypass"
        cases = [
            ("local", "rg chain=input src/config/anna.safe.rsc", "allow", None),
            ("first-chr", "ssh -o HostKeyAlias=chr automation@chr-gate.test true", "ask", None),
            ("second-chr", "ssh -o HostKeyAlias=chr automation@chr-gate.test true", "deny", None),
            ("two-in-one", "ssh automation@a.example true; ssh automation@b.example true", "deny", None),
            ("first-canary", "ssh -o HostKeyAlias=capxl automation@capxl.home true", "allow", None),
            ("second-canary", "ssh -o HostKeyAlias=capxl automation@capxl.home true", "allow", None),
            (
                "two-canary",
                "ssh -o HostKeyAlias=anna automation@anna.home true; ssh -o HostKeyAlias=anna automation@anna.home true",
                "deny",
                None,
            ),
            (
                "alias-then-title",
                "ssh -o HostKeyAlias=lab -p 2223 automation@lab-gate.test true",
                "ask",
                None,
            ),
            (
                "title-after-alias",
                "ssh -o ControlMaster=no lab '/system identity print'",
                "deny",
                None,
            ),
            (
                "chr-bypass-env",
                "ssh -o HostKeyAlias=chr automation@chr-bypass.test true",
                "allow",
                {"MIKROCONF_CHR_SSH_STAGE_BYPASS": "1"},
            ),
            (
                "chr-bypass-file",
                "ssh -o HostKeyAlias=chr automation@chr-bypass-file.test true",
                "allow",
                {"MIKROCONF_CHR_SSH_STAGE_BYPASS_FILE": str(bypass)},
            ),
            (
                "chr-bypass-still-one",
                "ssh -o HostKeyAlias=chr a@x true; ssh -o HostKeyAlias=chr a@x true",
                "deny",
                {"MIKROCONF_CHR_SSH_STAGE_BYPASS": "1"},
            ),
        ]
        bypass.write_text("017-canary\n", encoding="utf-8")
        for name, command, expect, env_extra in cases:
            got = run(command, gate, env_extra)
            status = "OK" if got == expect else "FAIL"
            print(f"{status} {name}: expect={expect} got={got}")
            if got != expect:
                ok = False
    print("ALL_OK" if ok else "SOME_FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
