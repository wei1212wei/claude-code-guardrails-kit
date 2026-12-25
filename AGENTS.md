# Project Agent Rules (AGENTS.md / CLAUDE.md)

## Quick Commands
- Install: `npm ci` (or `uv sync` / `pnpm install`)
- Test: `npm test` (must pass before finishing any task)
- Lint / Typecheck: `npm run lint && npm run typecheck`

## Engineering Standards
- Keep changes minimal and scoped to the user's request; avoid drive-by refactors.
- Reproduce bugs with a failing test before editing production code.
- Prefer pure, unit-testable functions with explicit error handling (never silent `catch {}`).
- Never hardcode API keys, tokens, or secrets; never commit `.env` or `.claude/settings.local.json`.

## Git & Safety Guardrails
- Always work on a feature branch; never push directly to `main` / `master` or run `git push --force`.
- Never run `rm -rf`, `git reset --hard`, or `curl ... | sh` without explicit human confirmation.
- Report exact files modified and actual test command outputs when done.
