---
name: create-doc
description: Capture and formalize a team convention into a markdown doc under docs/. Prefer extracting the convention from a correction in the current conversation; otherwise ask the user. Use when a new convention is identified or the user asks to document a practice.
---

Capture and formalize a team convention into `docs/`.

## Prefer conversation context

This skill is often run after the user corrected an implementation based on a team rule that is not documented yet. Derive as much as possible from that conversation:

1. **The convention**: what rule or practice did the user correct?
2. **The category**: list `docs/` and pick the best folder (`backend`, `database`, `frontend`, `security`, `testing`, `workflow`). Create a new folder only if none fit.
3. **Why / benefits**: what problems does this prevent?
4. **Good examples**: the user's corrected version.
5. **Bad examples**: the incorrect approach that was corrected.
6. **Real-world examples**: existing files in the codebase that already follow it.
7. **Related**: links to existing docs.

Only ask the user when the convention, category, or exceptions are ambiguous. If the conversation is clear, draft and confirm before writing.

If there is no prior correction (fresh session), ask:

1. What convention do you want to document? (one or two sentences)
2. Which area? (backend / database / frontend / security / testing / workflow)

## Write the doc

1. Check `docs/<area>/` for related files. If one exists, ask whether to extend it or add a new file.
2. Draft using the structure from `docs/documentation-standard.md`:
   - Convention
   - Why
   - Good example
   - Bad example
   - Real-world example
   - Related
3. Show the draft and wait for confirmation.
4. Write `docs/<area>/<convention-name>.md`.
5. Update the Docs map table in `AGENTS.md` with a link to the new file.
6. Remind the user to link it from any related existing docs.

Do not write the file without explicit user confirmation.
