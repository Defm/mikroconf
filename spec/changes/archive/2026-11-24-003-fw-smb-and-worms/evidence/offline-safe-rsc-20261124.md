# Evidence: offline accept via doBackup → gitwatch

- **T0 doBackup anna:** 2026-11-24 16:07:07 MSK → `✓ SUCCESS` (~101 s).
- **gitwatch commit:** `94765a4` — `Scripted auto-commit on change (2026-11-24 13:09:23)` (UTC).
- **Export stamp in file:** `# 2026-11-24 16:07:14 by RouterOS 7.25.1`
- **Local:** `git pull --ff-only mikroconf _autobranch` → `src/config/anna.safe.rsc` updated (+6 / −38 filter lines).

## Criteria vs snapshot

| Criterion | Snapshot |
| --- | --- |
| `chain-smb-control` jump/accept/return, comments | Present, contiguous after reverse-proxy |
| No input NetBIOS 137–139 SMB accept | Absent |
| No `chain-smb-staged-control` | Absent (removed in diff) |
| No `chain-worms-detector` | Absent (removed in diff) |

Agent did not write `*.safe.rsc` directly; file arrived via device backup pipeline.
