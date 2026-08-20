---
name: git-conventional-commit
description: Prepare a Conventional Commits message from the diff, confirm with the user, and commit only when explicitly asked. Never push or open a PR unless asked.
compatibility: opencode
---
# Git conventional commit

Create a commit following Conventional Commits. **Never commit, push, or open a PR unless the user explicitly asks.**

Read [`.agents/docs/workflow/conventional-commits.md`](../../docs/workflow/conventional-commits.md) when available.

## Steps

1. Run `git status`, `git diff`, and `git log -5 --oneline` (or equivalent) to understand changes and message style.
2. If there is nothing to commit, say so and stop.
3. Draft a message:
   - **type:** feat | fix | refactor | perf | test | docs | chore | ci | style
   - **scope:** optional app/module
   - **description:** imperative, lowercase, max ~72 chars, no trailing period
   - **body:** explain *why* when non-trivial
4. Show the full proposed message (and which files would be staged). Ask for confirmation.
5. **Only after explicit confirmation**, stage the agreed files and commit (HEREDOC for the message). Do not use `--no-verify` unless the user insists.
6. Push / PR **only** if the user explicitly asks after the commit.

## Format

```text
<type>(<scope>): <short description>

<body>
```

## Rules

- Prefer the target repo's commit conventions if they differ; state the conflict.
- Never update git config.
- Never force-push to main/master.
- Never commit secrets (`.env`, credentials, etc.); warn if asked.
- When `rpi-plan-implement` suggests 3 messages, this skill can execute the chosen one after the user picks it.
