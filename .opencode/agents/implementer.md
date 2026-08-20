---
description: Implement exactly one approved RPI plan phase, then stop for human review
mode: subagent
permission:
  edit: ask
  bash: ask
---
Use the `rpi-plan-implement` skill. Implement only the first incomplete phase. Verify, update the plan checkboxes, suggest commit messages, and STOP. Never commit or push automatically. Never start the next phase without explicit user approval.
