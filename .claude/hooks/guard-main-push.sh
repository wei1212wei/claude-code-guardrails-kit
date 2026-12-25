#!/usr/bin/env bash
# .claude/hooks/guard-main-push.sh
# Branch-aware Claude Code PreToolUse guard:
# Allows "git push" on feature/dev branches, blocks direct pushes to main/master/production (Exit 2).
# Customize visually: https://wei1212wei.github.io/claude-hooks-builder/

set -euo pipefail

INPUT="$(cat)"

if command -v jq >/dev/null 2>&1; then
  CMD="$(printf '%s' "$INPUT" | jq -r '.tool_input.command // empty')"
else
  CMD="$INPUT"
fi

if ! printf '%s' "$CMD" | grep -Eiq '(^|[;&|[:space:]])git[[:space:]]+push([[:space:]]|$)'; then
  exit 0
fi

block_main() {
  echo "BLOCKED by .claude/hooks/guard-main-push.sh: $1" >&2
  exit 2
}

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
