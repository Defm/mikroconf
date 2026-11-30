# LLM Rules

Agent-maintained behavior rules for this project. Write this file only through
the `/evolve` command with per-entry user approval.

Last /evolve run: 2026-11-26

## Active rules

| ID | Trigger | USER-RULES anchor |
|----|---------|-------------------|
| R-001 | Pre-send ritual | Ритуал ответов по ограничениям USER-RULES.md |
| R-002 | `/sdd-archive` | Архив SDD mikroconf |

### R-001 — Apply the USER-RULES ritual before acting (2026-11-10)

- **Rule:** After the bootstrap reads `USER-RULES.md`, perform a pre-send gate
  before every user-visible reply and before every tool call other than reading
  the rules themselves. Identify all applicable operational requirements and
  restrictions. A relevant `ask` section triggers the ritual even when the
  current request already contains consent; an active `never` section always
  triggers it; an `always` section triggers it when it changes the requested
  order, method, composition, scope, or number of actions, requires refusal,
  waiting, a mandatory preparatory step, or an alternate procedure, or bans a
  tool or step. When triggered, start the first visible reply with the exact
  prefix required by `USER-RULES.md`, list every triggering section and label
  once, then comply immediately. Do not put progress narration, reasoning, or
  unrelated tool calls before the prefix. Language, terminology, style,
  formatting, and routine quality requirements do not trigger the ritual by
  themselves.
- **Scope:** Every user request and every user-visible reply in this project.
- **Evidence:** On 2026-11-10 the user approved the complete USER-RULES
  harness for `mikroconf`, including the section-by-section wording review,
  exact ritual semantics, and this pre-send gate.
- **Refines:** `USER-RULES.md → Ритуал ответов по ограничениям USER-RULES.md`;
  `.cursor/rules/user-rules-bootstrap.mdc`; `AGENTS.md → Agent harness`.

### R-002 — Finish SDD archive only when the old path is gone (2026-11-26)

- **Rule:** Move the change directory into `spec/changes/archive/` before
  writing `Статус: archived`. Write that status only in the archived
  `proposal.md`. After the move, check that `spec/changes/<NNN-name>` does
  not exist. A link search does not prove the directory is gone. If the
  editor saves the old buffer and recreates the path, delete that duplicate
  when its files match the archive. Do not finish the archive while the old
  directory remains.
- **Scope:** `/sdd-archive` and any move of an SDD change into
  `spec/changes/archive/` in this project.
- **Evidence:** On 2026-11-26 the user required this after two episodes.
  Archiving 004 left a `proposal.md` at the old path. Archiving 007 wrote
  the status, then moved the directory; the editor saved the buffer back and
  recreated `spec/changes/007-www-ssl-and-staged-cleanup/proposal.md`,
  byte-identical to the archive.
- **Refines:** `USER-RULES.md → Архив SDD mikroconf`;
  `.cursor/skills/sdd-archive/SKILL.md`; `.cursor/rules/sdd.mdc`.

## Superseded
