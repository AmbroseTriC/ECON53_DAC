# Codex Migration Plan

**Date:** 2026-03-19
**Task:** Non-destructive Claude Code -> Codex compatibility migration

## Objectives

- Preserve `CLAUDE.md`, `.claude/skills`, and `.claude/agents`
- Add minimal Codex compatibility shims beside the Claude setup
- Expose Claude skills to Codex through `.agents/skills`
- Translate Claude agents into `.codex/agents/*.toml`
- Record all changes in `MIGRATION_REPORT.md`

## Execution Checklist

- [x] Inspect `CLAUDE.md`, existing `AGENTS.md`, `.claude/skills`, `.claude/agents`, `.agents/skills`, and existing Codex config surfaces
- [x] Decide minimal compatibility approach for instructions, skills, agents, and reporting
- [x] Patch `AGENTS.md` conservatively so Codex defers to `CLAUDE.md`
- [x] Add project-local `.codex/config.toml`
- [x] Create `.codex/agents/*.toml` adapters from Claude agents
- [x] Replace divergent `.agents/skills` exposure with preferred symlink while preserving prior contents
- [x] Write `MIGRATION_REPORT.md`
- [x] Validate final setup and summarize caveats
