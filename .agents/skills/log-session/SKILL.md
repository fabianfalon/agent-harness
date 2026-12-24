---
name: log-session
description: Write a short log of the current session (what was done, decisions and why, what is pending, the next step) so the work can be resumed cold in a new session. Use before /clear, before closing the agent, at a natural stopping point, or when the user asks to log or save the session.
---

# Log the session

A commit says what changed. The log says what you were trying to do, what you decided and why, and where to resume. Keep it short: summarize, do not judge.

## 1. Collect the facts

Run, and use only what they show:

```bash
git rev-parse --abbrev-ref HEAD
git status --short
git log --oneline -10
git diff --stat HEAD
```

Never guess file names, commits, or check results. Never copy secrets, tokens, environment values, or `.env` content into the log.

If more than one plan in `.agents/plans/` has `status: in_progress`, ask which work this session belongs to before writing.

## 2. Choose where it goes

Write the entry under `.agents/sessions/YYYY-MM-DD-<short-slug>.md`. If a file for the same day and slug exists, append to it.

Do not write the log into a plan file. If an active plan matches this work, name its path in the entry.

## 3. Write the entry

Write the log in English.

```markdown
### YYYY-MM-DD HH:MM · <branch>

**Goal:** <one line: what this session was trying to do>

**Done**
- <what changed, with paths or commits>

**Decisions**
- <decision>: <why, and what was ruled out>

**Verified**
- <check or test that actually ran, and its result>

**Pending**
- <unfinished work, open questions, known problems>

**Next step:** <the single first thing to do when resuming>
```

- Omit a section that has nothing in it, except **Next step**, which is always there.
- **Verified** lists only checks that actually ran in this session. If nothing ran, write "Nothing verified in this session".
- The log is append-only. If an earlier entry is wrong, add a new entry that corrects it; never edit or delete old entries.
- Uncommitted changes go under **Pending** with their paths, so the next session knows the tree is dirty.

## 4. Finish

- Do not commit the log unless the user asks. `.agents/sessions/` is gitignored.
- Do not add tool, model, or AI attribution.
- Print the path of the file you wrote and the **Next step** line.

## Resuming

At the start of a new session, when the user asks to continue earlier work: read the newest file in `.agents/sessions/`, then run `git status --short` to confirm the tree still matches it before acting.
