#!/usr/bin/env bash
if ! command -v jq &>/dev/null; then
  [ -w /dev/tty ] && printf '\033]0;claude: [jq not found — install it to enable prompt-pin]\007' > /dev/tty
  exit 0
fi

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | jq -r '.prompt // ""')
TRANSCRIPT=$(echo "$INPUT" | jq -r '.transcript_path // ""')

# Persist for statusline to read — stored alongside the transcript so it's
# naturally scoped to this session (same unique path Claude Code uses)
if [ -n "$TRANSCRIPT" ]; then
  echo "$PROMPT" > "${TRANSCRIPT%.jsonl}.last-prompt"
fi

# Set terminal title via /dev/tty (bypasses hook stdout, which goes to Claude context)
if [ -w /dev/tty ]; then
  TITLE=$(echo "$PROMPT" | head -1 | cut -c1-100)
  printf '\033]0;claude: %s\007' "$TITLE" > /dev/tty
fi

exit 0   # No stdout = no extra context injected into Claude
