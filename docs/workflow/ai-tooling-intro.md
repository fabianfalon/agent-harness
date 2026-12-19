# AI Tooling: Picking the Right Tools

There are many AI coding tools available today. You don't need to use all of them. Start with one that fits how you already work.

## The landscape

AI coding tools generally fall into three categories:

| Category | What it does | Examples |
|---|---|---|
| **Chat interfaces** | You describe a problem, it answers or generates code | Claude, ChatGPT |
| **IDE extensions** | Autocomplete and inline suggestions as you type | GitHub Copilot, Codeium |
| **Agentic CLIs / editors** | Reads your codebase, edits files, runs commands autonomously | Claude Code, Cursor, Windsurf |

## Where to start

### If you are new to AI tools entirely

Start with a **chat interface**. It has no setup, no integration risk, and gives you an intuition for what these models can and can't do.

1. Go to [claude.ai](https://claude.ai) or [chatgpt.com](https://chatgpt.com)
2. Paste a function you wrote and ask: *"What does this do?"* or *"How would you improve this?"*
3. Try it for a week before adding anything else

### If you want AI suggestions inside your editor

Add **GitHub Copilot** to VS Code or JetBrains. It's the most widely adopted, has the least friction to set up, and works with most languages.

- Install the extension from the marketplace
- It will suggest completions as you type — press `Tab` to accept, `Esc` to ignore
- Don't accept every suggestion blindly. Treat it like an autocomplete that guesses intent

### If you want to go further: agentic tools

**Agentic tools** can read your repo, make multi-file edits, run tests, and iterate. They require more trust and attention, but unlock significantly more leverage.

Good entry points:

- **Cursor** — a fork of VS Code with AI deeply integrated. Familiar if you use VS Code.
- **Claude Code** — a CLI that runs in your terminal and operates on your actual codebase.

Start with Cursor if you prefer staying in an IDE. Start with Claude Code if you're comfortable in the terminal and want something more powerful for complex tasks.

## Decision guide

```
Do you want to stay in your current editor?
├── Yes → GitHub Copilot (extension) or Cursor (editor replacement)
└── No / comfortable with terminal → Claude Code

Do you want to experiment first with no commitment?
└── Claude.ai or ChatGPT in the browser
```

## What to avoid early on

- Don't switch tools every week chasing the latest release
- Don't try to automate everything at once
- Don't skip reading AI-generated code before committing it

## Next step

Once you have a tool installed and have used it for a few real tasks, see the harness [README.md](../../README.md) to install the skills.
