#!/usr/bin/env bash
INPUT=$(cat)

# Show last prompt line (per-session only)
PROMPT=""
TRANSCRIPT=$(echo "$INPUT" | jq -r '.transcript_path // ""' 2>/dev/null)
if [ -n "$TRANSCRIPT" ]; then
  PROMPT_FILE="${TRANSCRIPT%.jsonl}.last-prompt"
  if [ -f "$PROMPT_FILE" ]; then
    PROMPT=$(cat "$PROMPT_FILE")
  fi
fi

if [ -n "$PROMPT" ]; then
  FIRST_LINE=$(echo "$PROMPT" | head -1)
  MAX=120
  if [ ${#FIRST_LINE} -gt $MAX ]; then
    DISPLAY="${FIRST_LINE:0:$MAX}…"
  else
    DISPLAY="$FIRST_LINE"
  fi
  # Bold yellow arrow + bold white text
  printf '\033[0m\033[1;33m↳\033[0m \033[1m%s\033[0m\n' "$DISPLAY"
  printf '\033[0m\n'
fi

# Delegate to claude-hud if installed
CLAUDE_HUD_PATH=$(ls -td ~/.claude/plugins/cache/claude-hud/claude-hud/*/ 2>/dev/null | head -1)
BUN_BIN=$(command -v bun 2>/dev/null || echo "$HOME/.bun/bin/bun")
if [ -n "$CLAUDE_HUD_PATH" ] && [ -x "$BUN_BIN" ]; then
  echo "$INPUT" | "$BUN_BIN" "${CLAUDE_HUD_PATH}src/index.ts"
fi
