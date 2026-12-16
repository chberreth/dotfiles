# README

## Quarto

`chezmoi apply` installs Quarto 1.11.9 on Linux (x86_64 or ARM64) using
`.chezmoiscripts/run_once_10-install-quarto.sh`. The script verifies the official
release's SHA-256 checksum, installs under `~/.local/share/quarto/`, and links
`quarto` into `~/.local/bin`, which is already on the managed Zsh PATH.
Existing installations are left unchanged.

Check the installation with `quarto --version` and `quarto check`.
Commit and push the dotfiles changes so future machines and Codespaces receive
the installer through the normal chezmoi setup.

## GitHub CLI

`chezmoi apply` installs GitHub CLI (`gh`) 2.106.1 on Linux (x86_64 or ARM64)
using `.chezmoiscripts/run_once_11-install-gh.sh`. Like the Quarto installer, it
verifies the official release's SHA-256 checksum, installs under
`~/.local/share/gh-cli/`, and links `gh` into `~/.local/bin`. Existing
installations are left unchanged.

In Codespaces, `gh` uses the preset `GITHUB_TOKEN` automatically. Check with
`gh auth status`.


## Bayer Codespaces: secrets over SSH & Claude Code gateway

Codespace user secrets are not always available (e.g. when not on Bayer
infrastructure). The fallback is a host-only `~/.config/bayer/secrets.env` that
is pushed into the codespace on every SSH connect. Codespace secrets always win.

**Host** (not in this repo, chmod 600), one literal `KEY=value` per line, no
`export`, no quotes:

```
ANTHROPIC_AUTH_TOKEN=...
DATABRICKS_HOST_DEV=...      # + _QAS, _PRD
DATABRICKS_USER_PAT_DEV=...  # + _QAS, _PRD
GH_ID_RSA_B64=...            # base64 -w0 of the GitHub SSH private key
```

| Where | File | Role |
|---|---|---|
| host | `~/.local/bin/cs-hosts` | writes `~/.ssh/config.d/bayer` (included from `~/.ssh/config`): one `Host cs.<name>` per bayer-int codespace + shared `Host cs.*` block. Rerun after creating/deleting codespaces. |
| host | `~/.local/bin/cs-proxy` | `ProxyCommand` of `cs.*`: pushes `secrets.env` into the codespace, then `gh codespace ssh --stdio`. Works for `ssh` and VS Code Remote-SSH. |
| codespace | `~/.zshrc` | loads `secrets.env` (only keys without a Codespace secret), writes `~/.ssh/id_rsa` if missing (`GH_ID_RSA` first, `GH_ID_RSA_B64` fallback), adds Databricks PAT profiles. |
| codespace | `.chezmoiscripts/run_onchange_after_12-claude-bayer-settings.sh` | bayer-int repos only: merges the gateway config into `/workspaces/<repo>/.claude/settings.local.json` (no token in the file). |
| codespace | `~/.claude/bayer-token.sh` | Claude Code `apiKeyHelper`: `$ANTHROPIC_AUTH_TOKEN` → Codespace secrets file → `secrets.env`. |

Host/codespace split is done in `.chezmoiignore` via `$CODESPACES`.

## Initialize project

⚠️ Current state requires to install `unzip`, `pipx` to use the dofiles. Afterwards, just run

```bash

    chezmoi init git@github.com:chberreth/dotfiles.git

    # eventually
    chmod +x ~/bin/chezmoi

    # See differences between local files and chezmoi state. `chezmoi status` for more detailed view
    chezmoi diff

    # Apply all changes from chezmoi to your system
    chezmoi apply
```

## Important commands 

```bash

    # Add or update a specific or multiple files
    chezmoi add ~/.zshrc ~/.bashrc

    # Add a directory recursively
    chezmoi add -r ~/.config/

    # pull latest changes from 
    chezmoi update 


    # Edit a file (modify chezmoi source, not local file) and apply changes after editing
    chezmoi edit ~/.zshrc
    chezmoi apply
    # ⚠️ Not recommended. Rather edit files in dotfiles repo, push it and `chezmoi update`
```
