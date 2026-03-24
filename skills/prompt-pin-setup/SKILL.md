---
name: prompt-pin-setup
description: Configure the statusline for claude-prompt-pin (with optional claude-hud delegation)
allowed-tools: [Read, Edit, Write, Bash, Glob, Grep]
---

# claude-prompt-pin setup

Configure the statusline so the last prompt is always visible above the input area.

## Steps

### 1. Detect plugin installation path

Run this bash command to find the installed plugin:

```bash
ls -td "${CLAUDE_CONFIG_DIR:-$HOME/.claude}"/plugins/cache/*/claude-prompt-pin/*/ 2>/dev/null | head -1
```

If no output, the plugin is not installed via the plugin system. Tell the user to install it first:
```
claude /plugin install claude-prompt-pin
```
Then re-run `/prompt-pin-setup`.

Save the detected path as `PLUGIN_DIR`.

### 2. Test the statusline script

Run this to verify the statusline script works:

```bash
echo '{}' | bash "${PLUGIN_DIR}statusline.sh"
```

This should exit cleanly (may produce no output if no prompt has been pinned yet — that's fine).

### 3. Read current settings

Read `~/.claude/settings.json` (or `${CLAUDE_CONFIG_DIR}/settings.json` if CLAUDE_CONFIG_DIR is set).

### 4. Patch the statusline

Set the `statusLine` field in settings.json to:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash -c 'PP=$(ls -td \"${CLAUDE_CONFIG_DIR:-$HOME/.claude}\"/plugins/cache/*/claude-prompt-pin/*/ 2>/dev/null | head -1); [ -n \"$PP\" ] && exec bash \"${PP}statusline.sh\"'"
  }
}
```

This auto-discovers the latest installed version at runtime, so it survives plugin updates.

**Important:** Preserve all other settings. Only replace the `statusLine` key.

### 5. Clean up legacy installation (if present)

Check if there's a legacy prompt-pin hook in `settings.json` under `hooks.UserPromptSubmit` — look for any entry whose hook command contains `~/.claude/hooks/prompt-title.sh`. If found, **remove that specific entry** from the `UserPromptSubmit` array (the plugin's `hooks/hooks.json` now handles this automatically). Do NOT remove other hooks in the array.

Also check for and remove legacy files if they exist:
- `~/.claude/hooks/prompt-title.sh`
- `~/.claude/statusline.sh`

### 6. Report success

Tell the user:
- The statusline is configured. Start a new Claude Code session to see it.
- If claude-hud is installed, it will appear below the pinned prompt automatically.
- The pinned prompt hook is registered by the plugin automatically — no manual hook config needed.
- To customize the prompt pin appearance (icon, color, max length), edit the `statusline.sh` inside the plugin cache directory, or fork the repo.
