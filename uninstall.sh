#!/usr/bin/env bash
set -e

CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"

# Colors
BOLD='\033[1m'
DIM='\033[2m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

ok()   { printf "  ${GREEN}✓${NC} %s\n" "$1"; }
warn() { printf "  ${YELLOW}!${NC} %s\n" "$1"; }
err()  { printf "  ${RED}✗${NC} %s\n" "$1"; }
step() { printf "\n${BOLD}%s${NC}\n" "$1"; }

printf "\n${CYAN}${BOLD}claude-prompt-pin${NC} ${DIM}uninstaller${NC}\n"
printf "${DIM}─────────────────────────────${NC}\n"

# Patch settings.json
step "Patching settings.json"

if [ ! -f "$SETTINGS" ]; then
  warn "No settings.json found — skipping"
else
  # Remove only our keys; leave all other settings untouched.
  JQ_FILTER='
    (if .statusLine.command? == "bash ~/.claude/statusline.sh" then del(.statusLine) else . end) |
    (if .hooks.UserPromptSubmit then
      .hooks.UserPromptSubmit |= map(select(.hooks | any(.command == "bash ~/.claude/hooks/prompt-title.sh") | not))
    else . end) |
    (if (.hooks.UserPromptSubmit // []) | length == 0 then del(.hooks.UserPromptSubmit) else . end) |
    (if .hooks and (.hooks | keys | length == 0) then del(.hooks) else . end)
  '
  jq "$JQ_FILTER" "$SETTINGS" > "${SETTINGS}.tmp"
  mv "${SETTINGS}.tmp" "$SETTINGS"
  ok "settings.json patched"

  # Clean up stale backup from old installs
  if [ -f "$SETTINGS.bak" ]; then
    rm "$SETTINGS.bak"
    ok "Removed stale settings.json.bak"
  fi
fi

# Remove installed scripts
step "Removing files"

if [ -f "$CLAUDE_DIR/statusline.sh" ]; then
  rm "$CLAUDE_DIR/statusline.sh"
  ok "Removed statusline.sh"
fi

if [ -f "$CLAUDE_DIR/hooks/prompt-title.sh" ]; then
  rm "$CLAUDE_DIR/hooks/prompt-title.sh"
  ok "Removed hooks/prompt-title.sh"
fi

# Remove prompt sidecar files stored alongside transcripts
PROMPT_FILES=$(find "$CLAUDE_DIR/projects" -name "*.last-prompt" 2>/dev/null)
if [ -n "$PROMPT_FILES" ]; then
  COUNT=$(echo "$PROMPT_FILES" | wc -l | tr -d ' ')
  echo "$PROMPT_FILES" | xargs rm -f
  ok "Removed $COUNT .last-prompt file(s)"
fi

printf "\n${GREEN}${BOLD}Done!${NC} Restart Claude Code to apply changes.\n\n"
