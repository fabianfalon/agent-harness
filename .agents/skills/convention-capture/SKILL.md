---
name: convention-capture
description: Turn a human correction or repeated project convention into a focused doc under .agents/docs using the documentation standard.
compatibility: opencode
---
# Convention Capture

When the human corrects the agent or a project-specific convention is discovered, capture it as reusable documentation.

## Steps

1. Identify the actual rule.
2. Explain why it exists.
3. Give a good example.
4. Give a counterexample when useful.
5. State exceptions.
6. Check existing docs under `.agents/docs/` for conflicts (including related files in the same area).
7. Create or update a focused document under `.agents/docs/`, following [`.agents/docs/documentation-standard.md`](../../docs/documentation-standard.md).
8. If you add a new top-level area or important doc, update the harness-side [`.agents/docs-index.md`](../../docs-index.md) (do not put the index inside the playbook tree).

## Notes

- `.agents/docs` is a **symlink to the playbook** `docs/`. Writing here updates the playbook on this machine (intentional live sync).
- Capture project knowledge, not generic style advice.
- Prefer one convention per file.
