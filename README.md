# Claude Code & Cursor Guardrails Starter Kit (MIT)

[![CI](https://github.com/wei1212wei/claude-code-guardrails-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/wei1212wei/claude-code-guardrails-kit/actions/workflows/ci.yml)

Drop-in, battle-tested **`.claude/settings.json`**, fail-closed branch-aware **`PreToolUse` safety hooks** (`exit 2`, `v1.0.1` 3-tier JSON extraction), lean **`AGENTS.md`** (`<35` lines), **`SKILL.md`**, and **Cursor `.mdc`** rules — so Claude Code and Cursor move fast without deleting uncommitted work, leaking `.env` secrets, or pushing directly to `main`.

- **Customize Visually (100% Browser-Local, Zero Uploads):** [Claude Code Hooks & Permissions Studio](https://wei1212wei.github.io/claude-hooks-builder/)
- **Generate More Skills / Cursor `.mdc`:** [Agent SKILL.md & Cursor .mdc Studio](https://wei1212wei.github.io/ai-skill-builder/)
- **Scrub Logs & `.env` Before Pasting to AI:** [Browser-Local Secret Redactor](https://wei1212wei.github.io/env-secret-redactor/)
- **All 27 Free Zero-Backend Tools:** https://wei1212wei.github.io/

---

## What's Included

| File | Purpose |
| :--- | :--- |
| `.claude/settings.json` | Three-tier `allow` / `ask` / `deny` permission matrix + wired `PreToolUse` hooks |
| `.claude/hooks/guard-bash.sh` | Blocks `rm -rf`, `git push --force`, `git reset --hard`, `curl \| sh`, and shell reads of `.env` via exit code `2` |
| `.claude/hooks/guard-main-push.sh` | Branch-aware guard: allows `git push` on feature branches, blocks direct pushes to `main` / `master` / `production` (including bare `git push` via `git rev-parse --abbrev-ref HEAD`) |
| `.claude/skills/pr-security-reviewer/SKILL.md` | Spec-compliant PR security & regression review skill with clear positive/negative trigger boundaries |
| `.cursor/rules/core-guardrails.mdc` | Matching Cursor MDC guardrails (`alwaysApply: false` to avoid context bloat) |
| `AGENTS.md` | Concise 32-line repo operating manual for Claude Code, Cursor, Codex, and Copilot |
| `scripts/verify.mjs` | Zero-dependency Node test verifying JSON syntax, hook exit-2 logic, and frontmatter integrity |

---

## 30-Second Install

```bash
# 1. Clone or download the latest Release ZIP
git clone https://github.com/wei1212wei/claude-code-guardrails-kit.git /tmp/cc-kit

# 2. Copy into your project root
cp -R /tmp/cc-kit/.claude /tmp/cc-kit/.cursor /tmp/cc-kit/AGENTS.md ./

# 3. Make hook scripts executable (macOS / Linux / Git Bash)
chmod +x .claude/hooks/guard-bash.sh .claude/hooks/guard-main-push.sh

# 4. Run the built-in verification test (Node 18+)
node --test /tmp/cc-kit/scripts/verify.mjs
```

Commit `.claude/settings.json` and `.claude/hooks/*.sh` so your whole team shares identical guardrails. Keep personal overrides in `.claude/settings.local.json` (gitignored).

---

## Free Companion Browser Tools (100% Client-Side, MIT)

| Tool | What it solves |
| :--- | :--- |
| [Claude Code Hooks & Permissions Studio](https://wei1212wei.github.io/claude-hooks-builder/) | Visually edit `.claude/settings.json`, audit existing configs (13 rules) & download custom `.claude/` ZIPs |
| [Agent SKILL.md & Cursor .mdc Studio](https://wei1212wei.github.io/ai-skill-builder/) | Write a workflow once -> export `SKILL.md` + `.mdc` + `/command` ZIP & run 10-rule trigger linter |
| [Log & Prompt Secret Redactor](https://wei1212wei.github.io/env-secret-redactor/) | Scrub API keys, JWTs, Bearer headers & DB URLs in RAM + catch `NEXT_PUBLIC_`/`VITE_` secret leaks |
| [AGENTS.md / CLAUDE.md Generator](https://wei1212wei.github.io/agents-md-generator/) | Generate concise `<35`-line stack-specific project rules |
| [MCP Tool JSON Schema Builder & Linter](https://wei1212wei.github.io/mcp-schema-builder/) | Build strict MCP `inputSchema` + TS Zod / Python FastMCP stubs & lint `mcp.json` |
| [Repo2Prompt Local Packer](https://wei1212wei.github.io/repo-to-prompt-local/) | Pack local repo folders to XML with secret redaction & token weights (zero uploads) |
| [LLM Token & API Cost Calculator](https://wei1212wei.github.io/llm-token-cost-calculator/) | Count EN/Code/CJK tokens, simulate 90% caching & compare 2026 model API budgets |

---

## Zero-Dependency MIT Starter Suite (All Green CI)

| Repository | What it solves |
| :--- | :--- |
| [git-agent-hooks](https://github.com/wei1212wei/git-agent-hooks) | Native Git `pre-commit` & `pre-push` guardrails (zero Husky) blocking `.env`/secrets/conflicts & direct pushes to `main` across Claude Code, Cursor, Codex & terminals |
| [claude-code-guardrails-kit](https://github.com/wei1212wei/claude-code-guardrails-kit) | Hardened `.claude/settings.json` + fail-closed `guard-bash.sh` & branch-aware `guard-main-push.sh` (`v1.0.1`) |
| [mcp-server-minimal-starter](https://github.com/wei1212wei/mcp-server-minimal-starter) | Pure Node 18+ JSON-RPC 2.0 stdio MCP server (`0` npm deps) with E2E stdio tests |
| [llm-prompt-eval-starter](https://github.com/wei1212wei/llm-prompt-eval-starter) | Zero-dep LLM prompt regression runner with hard-fail `assert` vs soft `warn` severities (`v1.1.0`) |
| [ai-context-budget-cli](https://github.com/wei1212wei/ai-context-budget-cli) | Terminal & CI repo token budget, agent-rule bloat & secret-leak auditor |
| [chrome-mv3-zero-backend-starter](https://github.com/wei1212wei/chrome-mv3-zero-backend-starter) | Review-friendly Chrome MV3 boilerplate + `privacy.html` + CWS preflight CLI |

---

## Need 50 Production Prompts + 10 Stack Rules + Terminal Secret Redactor CLI?

If you want to go further without building your prompt library from scratch, grab our **[2026 AI Coding Agent Playbook & 50-Prompt Vault](https://weiwave3.gumroad.com/l/ai-coding-vault/LAUNCH25)** (**$3.75 one-time** — 25% off $5 with code `LAUNCH25`):
- 10 concise (`<35`-line) stack-specific `AGENTS.md` / `CLAUDE.md` templates (Next.js, Python/FastAPI, Go, Chrome MV3, SaaS, CLI, etc.)
- 50 copy-paste engineering prompts (architecture, debugging, refactoring, security audit, TDD — Markdown + PromptSlash JSON)
- Standalone zero-dependency Node CLI log secret redactor for piping terminal/CI logs safely

*(Free `$0+` Starter Pack also available at https://weiwave3.gumroad.com/l/dpxrvc)*

## License
MIT — free for personal and commercial repositories.
