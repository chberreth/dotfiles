#!/bin/sh

set -eux

if [ -d "`eval echo ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/you-should-use`" ]; then
    git -C ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/you-should-use pull
else
    git clone https://github.com/MichaelAquilina/zsh-you-should-use.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/you-should-use
fi

if [ -d "`eval echo ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting`" ]; then
    git -C ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting pull
else
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
fi

[ -f /etc/apt/trusted.gpg.d/shells_zsh-users_zsh-autosuggestions.gpg ] && sudo rm /etc/apt/trusted.gpg.d/shells_zsh-users_zsh-autosuggestions.gpg

# Try to download and install the GPG key, but don't fail if it doesn't work
if wget -qO- https://build.opensuse.org/projects/shells:zsh-users:zsh-autosuggestions/signing_keys/download\?kind\=gpg 2>/dev/null | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/shells_zsh-users_zsh-autosuggestions.gpg 2>/dev/null; then
    echo "✓ GPG key installed successfully"
else
    echo "⚠ Warning: Failed to download GPG key for zsh-autosuggestions. Continuing without it."
    # Ensure the file doesn't exist if the import failed
    sudo rm -f /etc/apt/trusted.gpg.d/shells_zsh-users_zsh-autosuggestions.gpg
fi

if [ -d "`eval echo ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions`" ]; then
    git -C ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions pull
else
    git clone https://github.com/zsh-users/zsh-autosuggestions.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
fi
