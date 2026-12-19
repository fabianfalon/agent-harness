# Conventional Commits

Reference: https://www.conventionalcommits.org/

## Convention

All commits follow the Conventional Commits format. This enables automatic changelog generation, clear history, and consistent communication across the team.

## Format

```
<type>(<scope>): <short description>

<body — optional>

<footer — optional>
```

### Type

Prefer the **most specific** type over a generic one (e.g. `perf` over `refactor`, `build` over `chore` for build system or dependency changes, `ci` over `build` for CI workflows).

| Type | When to use |
|---|---|
| `feat` | A new feature visible to the user |
| `fix` | A bug fix |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | Performance improvement |
| `test` | Adding or updating tests |
| `docs` | Documentation only |
| `build` | Build system or external dependencies |
| `chore` | Other tooling changes that are not `build` or `ci` |
| `ci` | CI/CD configuration |
| `style` | Formatting, missing semicolons — no logic change |
| `revert` | Reverts a previous commit |

### Scope

Optional. The area of the codebase affected. Use the app or module name. Prefer scopes already present in recent `git log`.

```
feat(accounts): add email verification flow
fix(billing): correct prorate calculation on downgrade
build(deps): bump fastapi to 0.116.1
```

### Short description

- Lowercase first letter, no period at the end
- Imperative mood: "add", "fix", "update" — not "added", "fixed", "updated"
- Max 72 characters
- Never capitalize the description (rejected by the commit-msg hook)

### AI attribution

Never mention AI tools or models in the subject, body, or footers. Do not add `Co-Authored-By` trailers for AI. Commits are authored by the team member only.

### Body

Explain the **why**, not the what. The diff already shows what changed.

```
fix(auth): prevent token reuse after logout

JWT tokens were being accepted after logout because we only
deleted them client-side. Added a server-side blacklist checked
on every request.
```

### Breaking changes

Mark breaking commits with `!` after the type/scope, and add a `BREAKING CHANGE:` footer:

```
feat(api)!: change pagination response shape

BREAKING CHANGE: list endpoints now return { count, next, previous, results }
instead of a plain array. Clients must update their response handling.
```

---

## Good examples

```
feat(accounts): add deactivate endpoint
fix(orders): return 404 when order belongs to another user
refactor(billing): extract invoice calculation to service layer
test(accounts): add factory for UserProfile model
build(deps): pin all requirements to exact versions
docs(api): add pagination examples to API design doc
ci: add pip-audit to security checks
revert: revert feat(accounts): add deactivate endpoint
```

## Bad examples

```
fix stuff                          # no type, no description
WIP                                # not descriptive
Fixed the bug                      # past tense, no type, no scope
feat: Added new feature for users  # past tense, uppercase
FEAT(USERS): ADD ENDPOINT          # all caps
```

---

## Enforcement

A `commit-msg` git hook validates the format before the commit is created.
If the message does not follow the convention, the commit is rejected with an explanation.

To install the hook in a project, copy `.git-hooks/commit-msg` to `.git/hooks/commit-msg`:

```bash
cp .git-hooks/commit-msg .git/hooks/commit-msg
chmod +x .git/hooks/commit-msg
```

Or run `make install-hooks` if the project has a Makefile target for it.

---

## Branches

- Never commit directly to `main`, `master`, or `develop` — always work on a feature branch
- Branch names follow `<type>/<short-slug>` — e.g. `feat/email-verification`, `fix/order-ownership`
- Never force push to `main` or `master`

## Pull requests

- PR title = commit short description, without the `type(scope):` prefix
- PR title and body must be written entirely in English
- PR body must include: what changed, why it changed, and any relevant notes for the reviewer

---

## Using the AI agent

When asking the agent to commit, use:

```bash
/commit
```

The agent will:

1. Review staged and unstaged changes
2. Determine the appropriate type and scope (reusing scopes from recent history when sensible)
3. Write a short description and an explanatory body
4. Show you the message for confirmation before committing

You can also just say "make a commit" or "commit the changes" — the agent will always follow this convention.

After `/implement-plan-phase`, you can reply `commit with 2` to accept one of the three suggested messages; that still runs `/commit`.
