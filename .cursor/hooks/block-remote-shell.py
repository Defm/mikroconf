#!/usr/bin/env python3
"""Block remote shell/file-transfer actions without disturbing local edits.

Canary hosts anna/capxl (automation key) are auto-allowed so an approved
cutover session is not interrupted by per-command prompts. All other remote
SSH/SFTP/SCP still require operator confirmation.

Anna and capxl are on alist-fw-ssh-allow, so another SSH to them does not
raise chain-ssh-staged-control. The hook allows those repeats. Still fold
read, write and check into one ssh process.

A second session to any other host inside 3 minutes is denied. There the
chain counts each new connection: 5s, 40s, 3min, then a 1w3d ban. The guard
does not add a firewall exception on the device.
"""

import fcntl
import json
import os
import re
import sys
import tempfile
import time

REMOTE_COMMAND = re.compile(
    r"(?im)(^|[;&|]\s*|\n\s*)"
    r"(?:env\s+\S+\s+|sudo\s+)?"
    r"(?:ssh|scp|sftp|sshpass|autossh)\b"
)
REMOTE_RSYNC = re.compile(r"(?im)(^|[;&|]\s*|\n\s*)rsync\b[^\n]*(?:\w+@)?[\w.-]+:")
REMOTE_URL = re.compile(r"(?i)\b(?:curl|wget)\b[^\n]*(?:sftp|scp|ssh)://")
ROUTEROS_SSH = re.compile(r"(?i)/system\s+ssh-exec\b")

# Explicit canary allowlist for this cutover (anna + already-tested capxl).
CANARY_REMOTE = re.compile(
    r"(?is)(?:"
    r"HostKeyAlias=(?:anna|capxl)\b"
    r"|automation@192\.168\.90\.(?:1|10)\b"
    r"|tools/anna-full-smoke\.sh\b"
    r")"
)


STAGE_WINDOW_SEC = 180
GATE_FILE = os.environ.get(
    "MIKROCONF_SSH_GATE_FILE",
    os.path.join(tempfile.gettempdir(), "mikroconf-ssh-gate.json"),
)
HOST_AT = re.compile(r"(?i)[\w.+-]+@([\w.-]+)")
HOST_ALIAS = re.compile(r"(?i)HostKeyAlias=([\w.-]+)")


def destinations(command: str) -> list[str]:
    hosts = HOST_AT.findall(command)
    if hosts:
        return hosts
    alias = HOST_ALIAS.findall(command)
    if alias:
        return alias
    return ["*remote*"]


def is_canary(command: str) -> bool:
    return CANARY_REMOTE.search(command) is not None


def session_block(command: str) -> str | None:
    calls = REMOTE_COMMAND.findall(command)
    if len(calls) > 1:
        if is_canary(command):
            return (
                "В одной команде несколько SSH/SFTP/SCP к anna или capxl. "
                "Allow-list стадию не поднимает. Сложи чтение, запись и "
                "проверку в одну сессию."
            )
        return (
            "В одной команде несколько SSH/SFTP/SCP. "
            "Это несколько новых подключений и подъём стадии "
            "chain-ssh-staged-control. Оставь одну сессию и сложи "
            "чтение, запись и проверку в неё."
        )
    if is_canary(command):
        return None
    now = time.time()
    hosts = destinations(command)
    with open(GATE_FILE, "a+", encoding="utf-8") as gate:
        fcntl.flock(gate, fcntl.LOCK_EX)
        gate.seek(0)
        raw = gate.read()
        try:
            state = json.loads(raw) if raw.strip() else {}
        except json.JSONDecodeError:
            state = {}
        if not isinstance(state, dict):
            state = {}
        fresh = {
            host: stamp
            for host, stamp in state.items()
            if isinstance(stamp, (int, float)) and now - float(stamp) < STAGE_WINDOW_SEC
        }
        hot = [host for host in hosts if host in fresh]
        if hot:
            return (
                "Повторная сессия к тому же хосту раньше чем через 3 мин. "
                "Новое подключение поднимает стадию chain-ssh-staged-control: "
                "5 с, 40 с, 3 мин, затем бан на 1w3d. Не переподключайся и не "
                "добавляй обходное firewall-правило. Остановись и сообщи оператору."
            )
        for host in hosts:
            fresh[host] = now
        gate.seek(0)
        gate.truncate()
        json.dump(fresh, gate)
        gate.flush()
    return None


def respond(permission: str, message: str) -> None:
    print(
        json.dumps(
            {
                "permission": permission,
                "user_message": message,
                "agent_message": message,
            },
            ensure_ascii=False,
        )
    )


try:
    payload = json.load(sys.stdin)
    command = payload.get("command")
    if not isinstance(command, str) or not command.strip():
        respond("deny", "Shell-команда заблокирована: не удалось проверить входные данные.")
    elif any(rx.search(command) for rx in (REMOTE_COMMAND, REMOTE_RSYNC, REMOTE_URL, ROUTEROS_SSH)):
        blocked = session_block(command)
        if blocked:
            respond("deny", blocked)
        elif CANARY_REMOTE.search(command):
            respond(
                "allow",
                "Canary SSH (anna/capxl) разрешён hook-ом без дополнительного подтверждения.",
            )
        else:
            respond(
                "ask",
                "Удалённая SSH/SFTP/SCP-операция требует отдельного подтверждения оператора.",
            )
    else:
        respond("allow", "Локальная shell-команда разрешена.")
except Exception:
    respond("deny", "Shell-команда заблокирована: ошибка проверки policy.")
