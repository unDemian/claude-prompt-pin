#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
HOOKS_DIR="$CLAUDE_DIR/hooks"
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

printf "\n${CYAN}${BOLD}claude-prompt-pin${NC} ${DIM}installer${NC}\n"
printf "${DIM}─────────────────────────────${NC}\n"

# Check dependencies
step "Checking dependencies"
if ! command -v jq &>/dev/null; then
  err "jq is required but not installed"
  printf "      ${DIM}macOS:${NC}  brew install jq\n"
  printf "      ${DIM}Linux:${NC}  apt install jq\n"
  exit 1
fi
ok "jq $(jq --version)"

# Install files
step "Installing files"

mkdir -p "$HOOKS_DIR"

cp "$SCRIPT_DIR/hooks/prompt-title.sh" "$HOOKS_DIR/prompt-title.sh"
chmod +x "$HOOKS_DIR/prompt-title.sh"
ok "hooks/prompt-title.sh → $HOOKS_DIR/prompt-title.sh"

cp "$SCRIPT_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh"
chmod +x "$CLAUDE_DIR/statusline.sh"
ok "statusline.sh → $CLAUDE_DIR/statusline.sh"

# Patch settings.json
step "Patching settings.json"

if [ ! -f "$SETTINGS" ]; then
  echo "{}" > "$SETTINGS"
fi

# Merge in-place: set statusLine and add our hook to UserPromptSubmit,
# preserving all other existing settings and hooks.
JQ_FILTER='
  .statusLine = {"type": "command", "command": "bash ~/.claude/statusline.sh"} |
  .hooks.UserPromptSubmit = (
    ((.hooks.UserPromptSubmit // []) |
     map(select(.hooks | any(.command == "bash ~/.claude/hooks/prompt-title.sh") | not))) +
    [{"matcher": "", "hooks": [{"type": "command", "command": "bash ~/.claude/hooks/prompt-title.sh"}]}]
  )
'
jq "$JQ_FILTER" "$SETTINGS" > "${SETTINGS}.tmp"
mv "${SETTINGS}.tmp" "$SETTINGS"
ok "settings.json patched"

printf "\n${GREEN}${BOLD}Done!${NC} Start a new Claude Code session to see it in action.\n\n"
