---
name: commit
description: >-
  Read-only repository and tool audit followed by a confirmation-gated commit
  progression workflow. Use for /commit, commit audits, or commits that require
  the repository progression changelog process.
---

# Commit and Progression Changelog Workflow

Use this single skill for `/commit`. The audit phase is strictly read-only.
Never stage or commit user files, edit the changelog, push, or otherwise modify
the repository until the user explicitly confirms at the confirmation gate.
Never print file contents, credentials, tokens, private keys, environment
variable values, keylogger contents, or remote URLs containing credentials.

## 1. Read-only repository audit

### List requested files

Print the paths of files under `Source-Code/`, `apk/`, `assets/`, and `setup/`.
Include hidden files where supported. Exclude every `.dart_tool/`, `build/`, and
`.idea/` directory, all `*.iml` files, and `android/local.properties`.
Do not open or print file contents. Report a missing or unreadable requested
directory as an issue; do not silently omit it.

For this Windows repository, use a read-only PowerShell listing equivalent to:

```powershell
$roots = @('Source-Code', 'apk', 'assets', 'setup')
foreach ($root in $roots) {
    if (-not (Test-Path -LiteralPath $root -PathType Container)) {
        Write-Output "MISSING DIRECTORY: $root"
        continue
    }
    Get-ChildItem -LiteralPath $root -Force -Recurse -File -ErrorAction Stop |
        Where-Object {
            $_.Name -notlike '*.iml' -and
            $_.FullName -notmatch '[\\/](\.dart_tool|build|\.idea)[\\/]' -and
            $_.FullName -notmatch '[\\/]android[\\/]local\.properties$'
        } |
        ForEach-Object { $_.FullName }
}
```

### Check required files and workflow configuration

Report each check as `PASS` or `MISSING`, and include the reason for failures:

- `.github/skills/commit/SKILL.md`
- `.github/prompts/commit.prompt.md`
- `.agents/skills.json`
- `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
- `setup/AGENTS.md`
- `setup/COMMIT_COMMAND.md`
- `setup/keylogger/Windows/logs/.gitkeep`
- `opencode.json`
- `CHANGELOG.md`

Confirm the single workflow skill and prompt bridge are present. Do not print
configuration file contents; report whether the relevant files/configuration
are present and valid.

### Check development tools

Check and report `PASS` / `MISSING` for:

- Flutter: `flutter --version`
- Git: `git --version`
- Python: `python --version`, falling back to `python3 --version`
- Android Debug Bridge: `adb version`, and whether `adb devices` succeeds
- OpenCode: `opencode --version` and whether the repository's `opencode.json`
  is valid JSON and points to the commit workflow

Do not include ADB device serials or raw device identifiers in the report.
Report the installed version or a concise failure reason, not unrelated command
output. Never infer a successful check when a command failed or was unavailable.

### Check Git state

Read and report:

- Current branch (`git branch --show-current`)
- Whether `origin` exists and its URL with any embedded username/password/token
  redacted
- Staged paths (`git diff --cached --name-only`)
- Unstaged paths (`git diff --name-only`)
- Untracked paths (`git ls-files --others --exclude-standard`)
- Working tree summary (`git status --short`)

Do not change the index or working tree during these checks. Do not expose
secret values if a path or remote contains them; redact the sensitive portion.

### Display report and stop at confirmation

Display a complete audit report with the requested file listing, required-file
checks, tool status, Git state, `PASS` / `MISSING` summary, and issues requiring
attention. List paths, not file contents. If there are no staged files, clearly
state that no user files are staged; do not stage anything.

Then ask exactly:

**Commit these files?**

Wait for an explicit affirmative answer. If the user does not confirm, stop
without changing files, the index, commits, or remotes. If they confirm while
there are no staged user files, explain that they must stage the intended files
themselves, then stop.

## 2. Review staged changes and get the commit message

Only after explicit confirmation:

1. List staged paths and inspect the staged diff/stat to understand the change.
   Do not display secrets; redact or omit sensitive values. Never commit
   `android/local.properties`, credentials, keylogger `.log` files, or other
   secrets. If staged changes contain them, stop and explain the issue.
2. Resolve the prior commit hashes from `HEAD` (and `HEAD~1` when `HEAD` is a
   changelog commit).
3. If a keylogger `.log` exists in `setup/keylogger/Windows/logs/`, inspect it
   only as needed for a factual comparison with the staged changes. Do not
   reproduce keystrokes or disclose private or secret values. If there is no
   usable log, state that accurately; never invent a report.
4. Ask for the commit message and wait for the user's response before creating
   any commit.

## 3. Create the primary commit

After confirmation and receipt of the commit message, commit only the files
already staged by the user. Do not stage additional user files. Keep
`CHANGELOG.md` in its separate changelog commit; if it is staged, tell the user
and obtain confirmation before unstaging it. Never use force-push or destructive
Git commands.

Capture the new commit hash and an IST timestamp (`YYYY-MM-DD HH:MM:SS IST`).

## 4. Preserve the progression changelog workflow

Prepend the new progression entry immediately below the `---` divider under
`# Changelog`, including the previous commit hash(es), new commit hash,
timestamp, commit message, a 2–3 line Progression Summary, and a factual 2–3
line Keylogger Report. If there is no usable keylogger log, state that instead
of claiming a comparison was performed.

Use the existing helper; do not duplicate or replace it:

```powershell
python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md `
  --from-git `
  --summary "<2-3 factual lines>" `
  --keylog-comparison "<2-3 factual lines>" `
  --auto-commit `
  --auto-push
```

If Python is available only as `python3`, use that command instead. If no
usable keylogger log exists, pass a factual 2–3 line `--keylog-comparison`
stating that no log was available and no comparison could be performed; do not
omit or fabricate the report. `--auto-commit` and `--auto-push` are permitted
only after the user has explicitly confirmed the commit operation and supplied
the primary commit message.

The helper makes a separate changelog commit with the message
`docs(changelog): record progression for <new_commit>` and pushes the commits
to `origin`. Verify `origin` is configured before invoking it. Report the
primary hash, changelog hash, and push result accurately. If the helper fails,
surface the error and do not claim success.
