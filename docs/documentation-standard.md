# Documentation Standard

## Purpose

Each team convention lives in its own markdown file. This makes it easy for humans to find and for AI agents to consume without loading unrelated context.

## File structure

```
docs/
├── backend/
├── database/
├── frontend/
├── security/
└── testing/
```

One file per convention. Do not group unrelated conventions in the same file.

## Template

Every convention file must follow this structure:

```markdown
# Convention Name

## Convention

One or two sentences describing the rule clearly.

## Why

Why this convention exists. What problem it solves or what mistake it prevents.

## Good example

\```python
# code showing the right approach
\```

## Bad example

\```python
# code showing what NOT to do
\```

## Real-world example

A concrete case from the codebase where this applies.

## Related

- Links to related convention files
```

## Rules

- Use the template above — do not skip sections
- Examples must be in Python, Vue, or SQL depending on the area
- Keep examples minimal — no more than 20 lines each
- Bad examples must show a real mistake, not a strawman
- "Why" must be specific — "it's cleaner" is not acceptable

## Creating a new convention doc

Use the `create-doc` skill. Prefer running it after a correction so it can extract the convention from the conversation; otherwise it will prompt you to describe the convention, then generate the file using this standard.
