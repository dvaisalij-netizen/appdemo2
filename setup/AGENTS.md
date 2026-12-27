# AGENTS.md

## Commit workflow — required for every commit

Every commit in this repository **must** use the
[`commit`](../.github/skills/commit/SKILL.md) skill:

> `.github/skills/commit/SKILL.md`

The Copilot Chat `/commit` prompt at `.github/prompts/commit.prompt.md` invokes
that skill. The OpenCode `/commit` command in `opencode.json` delegates to the
same skill through `setup/COMMIT_COMMAND.md`.

The audit must remain read-only and stop for explicit user confirmation before
any commit-related changes. Do not auto-stage user files, and never expose
credentials or keylogger contents.

The original changelog helper remains at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
It is a script resource, not a second active skill. Never force-push or commit
secrets or `android/local.properties`.
