/**
 * OpenCode safety guardrail (not a hard security boundary).
 *
 * Blocks common shell patterns that dump environment variables or read .env files.
 * Easy to bypass (e.g. custom Python one-liners). Prefer secret managers and
 * least-privilege tool permissions for real protection.
 *
 * Auto-loaded from .opencode/plugins/ when OpenCode starts.
 */
export const BlockEnvDump = async () => ({
  "tool.execute.before": async (
    input: { tool: string },
    output: { args?: { command?: string } },
  ) => {
    if (input.tool !== "bash") return

    const command = String(output.args?.command ?? "")
      .replace(/\s+/g, " ")
      .trim()

    const blocked = [
      /\bprintenv\b/i,
      /(^|\s|;|&&|\|\|)env\s*$/i,
      /(^|\s|;|&&|\|\|)env\s*\|/i,
      /(^|\s|;|&&|\|\|)export\s*$/i,
      /(^|\s|;|&&|\|\|)export\s*\|/i,
      /\bset\s*\|\s*(grep|sort|less|head|tail)?\s*$/i,
      /\bdeclare\s+-p\b/i,
      /\bcompgen\s+-e\b/i,
      /\b(cat|head|tail|less|more)\s+(\.\/)?\.env(\.\w+)?\b/i,
    ]

    if (blocked.some((pattern) => pattern.test(command))) {
      throw new Error(
        "Blocked by personal-agent-harness: command may dump environment variables or secrets. (Guardrail only — not a security boundary.)",
      )
    }
  },
})
