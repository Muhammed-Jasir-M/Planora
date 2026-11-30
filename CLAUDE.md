# Planora — Claude Code Instructions

This file only points to the shared instructions. It contains no rules of its own.

@AGENTS.md

If your session does not expand the `@AGENTS.md` import above, open `AGENTS.md` in the repo root and read it completely before doing anything else.

Claude Code does not automatically load `.agents/rules/`, `.agents/references/`, or `.agents/skills/`. After reading `AGENTS.md`:

1. Read `.agents/references/known-issues.md`.
2. Use the change-type router in `AGENTS.md` §7 and read the matching rule files, references, and skill (`SKILL.md`) with your file-reading tool before editing.

Precedence when sources disagree: source code and configuration, then `.agents/references/`, then rules and skills, then human-facing docs. Do not fix unrelated known issues without scope approval.
