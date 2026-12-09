#!/bin/sh
set -eu

if command -v gh >/dev/null 2>&1 || [ -x "$HOME/.local/bin/gh" ]; then
    echo "gh already installed"
    exit 0
fi

version=2.106.1
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)
        arch=amd64
        checksum=1bbab1a7006c882dcfb729ea48dd592958b0a681b38da26692018f941955266d
        ;;
    Linux-aarch64|Linux-arm64)
        arch=arm64
        checksum=b661012cb007e5bb27ddc95946c1a4280d266f93af0c99cae7623b7480b72024
        ;;
    *)
        echo "gh installer supports Linux x86_64 and ARM64 only." >&2
        exit 1
        ;;
esac

archive="$(mktemp)"
trap 'rm -f "$archive"' EXIT
install_dir="$HOME/.local/share/gh-cli/$version"

curl -fL --retry 3 \
    "https://github.com/cli/cli/releases/download/v${version}/gh_${version}_linux_${arch}.tar.gz" \
    -o "$archive"
printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check -
mkdir -p "$install_dir" "$HOME/.local/bin"
tar -xzf "$archive" -C "$install_dir" --strip-components=1
"$install_dir/bin/gh" --version
ln -s "$install_dir/bin/gh" "$HOME/.local/bin/gh"
