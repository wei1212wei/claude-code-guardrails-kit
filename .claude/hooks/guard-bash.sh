#!/usr/bin/env bash
# .claude/hooks/guard-bash.sh (v1.0.1 — fail-closed JSON extraction)
# Claude Code PreToolUse safety guardrail (Exit 2 blocks tool execution and returns stderr to Claude).
# Customize visually: https://wei1212wei.github.io/claude-hooks-builder/

set -euo pipefail

INPUT="$(cat)"

block() {
  echo "BLOCKED by .claude/hooks/guard-bash.sh: $1" >&2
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
  block "Fail-closed: unable to parse hook JSON safely (install jq, node, or python3)."
fi

if [ -z "$CMD" ]; then
  exit 0
fi

# 1. Block recursive force delete
if printf '%s' "$CMD" | grep -Eiq '(^|[;&|[:space:]"\'\''])rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f|(^|[;&|[:space:]"\'\''])rm[[:space:]]+-[a-zA-Z]*f[a-zA-Z]*r'; then
  block "Destructive 'rm -rf' is blocked. Ask the user to run it manually if truly needed."
fi

# 2. Block git force push & hard reset
if printf '%s' "$CMD" | grep -Eiq '(^|[;&|[:space:]"\'\''])git[[:space:]]+push[[:space:]].*(--force|-f([[:space:]]|$))'; then
  block "'git push --force' is blocked by safety policy."
fi

if printf '%s' "$CMD" | grep -Eiq '(^|[;&|[:space:]"\'\''])git[[:space:]]+reset[[:space:]]+--hard'; then
  block "'git reset --hard' is blocked to protect uncommitted work."
fi

# 3. Block pipe-to-shell remote execution
if printf '%s' "$CMD" | grep -Eiq '(curl|wget)[[:space:]].*\|[[:space:]]*(sh|bash|zsh)'; then
  block "Piping remote scripts directly into a shell is blocked."
fi

# 4. Block reading or printing .env secrets via shell
if printf '%s' "$CMD" | grep -Eiq '(cat|less|more|head|tail|grep|awk|sed)[[:space:]].*(^|[[:space:]/])\.env($|[.[[:space:]])'; then
  block "Reading .env files via Bash is blocked to prevent secret leaks."
fi

exit 0
