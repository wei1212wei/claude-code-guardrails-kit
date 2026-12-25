#!/usr/bin/env bash
# .claude/hooks/guard-main-push.sh (v1.0.1 — fail-closed JSON extraction)
# Branch-aware Claude Code PreToolUse guard:
# Allows "git push" on feature/dev branches, blocks direct pushes to main/master/production (Exit 2).
# Customize visually: https://wei1212wei.github.io/claude-hooks-builder/

set -euo pipefail

INPUT="$(cat)"

block_main() {
  echo "BLOCKED by .claude/hooks/guard-main-push.sh: $1" >&2
  exit 2
}

# 3-tier JSON extraction (jq -> node -> python3); fail-closed (exit 2) if no parser exists
extract_cmd() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$INPUT" | jq -r '.tool_input.command // empty'
    return 0
  elif command -v node >/dev/null 2>&1; then
    printf '%s' "$INPUT" | node -e "const d=JSON.parse(require('fs').readFileSync(0,'utf8')||'{}');process.stdout.write(String(d?.tool_input?.command??''));"
    return 0
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$INPUT" | python3 -c "import sys,json;d=json.loads(sys.stdin.read() or '{}');print(d.get('tool_input',{}).get('command',''),end='')"
    return 0
  fi
  return 1
}

if ! CMD="$(extract_cmd 2>/dev/null)"; then
  block_main "Fail-closed: unable to parse hook JSON safely (install jq, node, or python3)."
fi

if ! printf '%s' "$CMD" | grep -Eiq '(^|[;&|[:space:]"\'\''])git[[:space:]]+push([[:space:]]|$)'; then
  exit 0
fi

if printf '%s' "$CMD" | grep -Eiq 'git[[:space:]]+push[[:space:]].*(--all|--mirror)'; then
  block_main "'git push --all/--mirror' can overwrite protected branches. Push your specific feature branch instead."
fi

if printf '%s' "$CMD" | grep -Eiq 'git[[:space:]]+push[[:space:]].*([[:space:]]|:)(refs/heads/)?(main|master|production)([[:space:];&|]|$)'; then
  block_main "Direct push to protected branch (main/master/production) is blocked. Push to a feature branch and open a PR, or ask the user to confirm."
fi

CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "production" ]; then
  if ! printf '%s' "$CMD" | grep -Eiq 'git[[:space:]]+push[[:space:]]+[^[:space:]-]+[[:space:]]+[^[:space:]:]+:[^[:space:]]+'; then
    block_main "HEAD is currently on protected branch '$CURRENT_BRANCH'. Checkout a feature branch before pushing, or ask the user to push manually."
  fi
fi

exit 0
