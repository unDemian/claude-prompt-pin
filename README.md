# claude-prompt-pin

Tired of scrolling back to remember what you asked Claude to do? This pins your last prompt as a persistent line above the statusline, always visible, no matter how deep the rabbit hole goes.

Open five sessions, lose track of none!

![claude-prompt-pin in action](screenshot.png)

## Requirements

- [Claude Code CLI](https://claude.ai/code)
- `bash`
- `jq` — `brew install jq` (macOS) or `apt install jq` (Linux)

**Optional:** [claude-hud](https://github.com/jarrodwatts/claude-hud) — if installed, the statusline delegates to it after showing the prompt pin. Degrades gracefully without it.

## Installation (Plugin)

Register the marketplace and install:

```bash
claude /plugin install claude-prompt-pin --marketplace github:unDemian/claude-prompt-pin
```

Then inside Claude Code, run:

```
/prompt-pin-setup
```

This configures the statusline. The prompt-saving hook is registered automatically by the plugin.

## Installation (Manual)

If you prefer not to use the plugin system:

```bash
bash install.sh
```

Then start a new Claude Code session.

### Manual steps

1. Copy `hooks/prompt-title.sh` to `~/.claude/hooks/prompt-title.sh` and `chmod +x` it.
2. Copy `statusline.sh` to `~/.claude/statusline.sh` and `chmod +x` it.
3. Add to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  },
  "hooks": {
    "UserPromptSubmit": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/prompt-title.sh"
          }
        ]
      }
    ]
  }
}
```

## Uninstallation

**Plugin:** run `claude /plugin uninstall claude-prompt-pin` and remove the `statusLine` entry from `~/.claude/settings.json`.

**Manual:** run `bash uninstall.sh`.

## Customization

Edit `statusline.sh` (in the plugin cache or `~/.claude/` for manual installs):

- **Change the icon:** Replace `↳` with any character or emoji.
- **Change colors:** Modify the ANSI escape codes in the `printf` line.
  - `\033[1;33m` = bold yellow (arrow)
  - `\033[1m` = bold white (prompt text)
- **Change truncation length:** Adjust `MAX=120` to whatever character count you prefer.

## How It Works

1. You submit a prompt → the `UserPromptSubmit` hook fires, saving it alongside the session transcript, then writing the terminal title escape to `/dev/tty`.
2. Claude Code refreshes its statusLine → `statusline.sh` reads the session's prompt file, prints the styled prompt line, then delegates to claude-hud (if present).

### Prompt storage

Each session's last prompt is stored as a sidecar file next to its transcript:

```
~/.claude/projects/<project>/<id>.last-prompt
```

Claude Code passes `transcript_path` in the JSON payload to both the hook and the statusline — the same stable per-session identifier used by claude-hud. The hook writes `<transcript_path minus .jsonl>.last-prompt`; the statusline reads it. A new session has no sidecar file yet, so it shows nothing until the first prompt is submitted.

`uninstall.sh` removes these files automatically. To remove them manually:

```bash
find ~/.claude/projects -name "*.last-prompt" -delete
```

The hook writes to `/dev/tty` directly to avoid injecting escape sequences into Claude's context. The plugin hook uses `${CLAUDE_PLUGIN_ROOT}` for portable path resolution. The statusline auto-discovers the latest plugin version at runtime, so it survives plugin updates without needing to re-run `/prompt-pin-setup`.
