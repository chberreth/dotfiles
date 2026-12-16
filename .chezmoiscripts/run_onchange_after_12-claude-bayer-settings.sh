#!/bin/sh
# In bayer-int Codespaces, write the Bayer gateway config into the repo's
# .claude/settings.local.json. Existing keys (e.g. permissions) are kept; a
# hard-coded ANTHROPIC_AUTH_TOKEN is removed in favour of apiKeyHelper.
set -eu

case "${GITHUB_REPOSITORY:-}" in
  bayer-int/*) ;;
  *) echo "claude-bayer-settings: not a bayer-int repo, skipping"; exit 0 ;;
esac

repo_dir="/workspaces/${GITHUB_REPOSITORY#*/}"
[ -d "$repo_dir" ] || { echo "claude-bayer-settings: $repo_dir missing, skipping"; exit 0; }
command -v jq >/dev/null 2>&1 || { echo "claude-bayer-settings: jq not found, skipping" >&2; exit 0; }

target="$repo_dir/.claude/settings.local.json"
mkdir -p "$repo_dir/.claude"
[ -s "$target" ] || echo '{}' > "$target"

tmp=$(mktemp)
jq --arg helper "$HOME/.claude/bayer-token.sh" '
  .apiKeyHelper = $helper
  | .env = ((.env // {}) | del(.ANTHROPIC_AUTH_TOKEN)) + {
      "ANTHROPIC_BASE_URL": "https://chat.int.bayer.com/anthropic",
      "CLAUDE_CODE_USE_GATEWAY": "1",
      "CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY": "1",
      "ANTHROPIC_DEFAULT_OPUS_MODEL": "claude-opus-5.5",
      "ANTHROPIC_DEFAULT_SONNET_MODEL": "claude-sonnet-5",
      "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-mga-glm-5",
      "ANTHROPIC_CUSTOM_MODEL_OPTION": "claude-mga-gpt-5.4-ptu",
      "ANTHROPIC_CUSTOM_MODEL_OPTION_NAME": "GPT-5.4 PTU (myGenAssist)",
      "ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION": "Azure GPT-5.4 Provisioned via myGenAssist",
      "DISABLE_TELEMETRY": "1",
      "CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY": "1",
      "DISABLE_ERROR_REPORTING": "1",
      "DISABLE_AUTOUPDATER": "1"
    }
' "$target" > "$tmp"
mv "$tmp" "$target"
chmod 600 "$target"
echo "claude-bayer-settings: wrote $target"
