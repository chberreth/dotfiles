#!/bin/sh
# apiKeyHelper for the Bayer Anthropic gateway (referenced from
# .claude/settings.local.json in bayer-int repos). Prints the token from the
# first source that has it:
#   1. $ANTHROPIC_AUTH_TOKEN (Codespace user secret, exported in login shells)
#   2. the Codespaces secrets file (base64-encoded values)
#   3. ~/.config/bayer/secrets.env (pushed from the host by cs-proxy on SSH connect)
name=ANTHROPIC_AUTH_TOKEN

if [ -n "${ANTHROPIC_AUTH_TOKEN:-}" ]; then
  printf '%s' "$ANTHROPIC_AUTH_TOKEN"
  exit 0
fi

f=${CODESPACES_SECRETS_FILE:-/workspaces/.codespaces/shared/.env-secrets}
if [ -r "$f" ] && line=$(grep -m1 "^${name}=" "$f") \
    && token=$(printf '%s' "${line#*=}" | base64 -d 2>/dev/null) && [ -n "$token" ]; then
  printf '%s' "$token"
  exit 0
fi

f="$HOME/.config/bayer/secrets.env"
if [ -r "$f" ] && line=$(grep -m1 "^${name}=" "$f") && [ -n "${line#*=}" ]; then
  printf '%s' "${line#*=}"
  exit 0
fi

echo "bayer-token: ${name} not found (env, Codespaces secrets, ~/.config/bayer/secrets.env)" >&2
exit 1
