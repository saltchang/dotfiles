#!/bin/bash
# Installs gitleaks and makes git copy git-template/ into every new clone. Run from the repo root.

GREEN="\033[32m"
ERROR="\033[31m"
NC="\033[0m"

GITLEAKS_VERSION="8.30.1"
TEMPLATE_SOURCE="$(pwd)/git-template"
TEMPLATE_LINK="$HOME/.local/dotfiles/git-template"

if [ ! -x "$TEMPLATE_SOURCE/hooks/pre-push" ]; then
    printf '%b%s%b\n' "$ERROR" "File not found: \"$TEMPLATE_SOURCE/hooks/pre-push\". Run this script from the repo root." "$NC"
    exit 1
fi

if [ -x "$(command -v gitleaks)" ]; then
    printf '%bgitleaks is already installed%b\n' "$GREEN" "$NC"
else
    # From gitleaks_8.30.1_checksums.txt in https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1
    case "$(uname)-$(uname -m)" in
    Linux-x86_64) PLATFORM="linux_x64" SHA256="551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb" ;;
    Linux-aarch64) PLATFORM="linux_arm64" SHA256="e4a487ee7ccd7d3a7f7ec08657610aa3606637dab924210b3aee62570fb4b080" ;;
    Darwin-x86_64) PLATFORM="darwin_x64" SHA256="dfe101a4db2255fc85120ac7f3d25e4342c3c20cf749f2c20a18081af1952709" ;;
    Darwin-arm64) PLATFORM="darwin_arm64" SHA256="b40ab0ae55c505963e365f271a8d3846efbc170aa17f2607f13df610a9aeb6a5" ;;
    *)
        printf '%b%s%b\n' "$ERROR" "No gitleaks build for $(uname) $(uname -m). Install gitleaks yourself, then run this script again." "$NC"
        exit 1
        ;;
    esac

    TMP_DIR=$(mktemp -d)
    trap 'rm -rf "$TMP_DIR"' EXIT
    TARBALL="$TMP_DIR/gitleaks.tar.gz"
    curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/v$GITLEAKS_VERSION/gitleaks_${GITLEAKS_VERSION}_$PLATFORM.tar.gz" -o "$TARBALL" || exit 1
    if [ "$(shasum -a 256 "$TARBALL" 2>/dev/null || sha256sum "$TARBALL")" != "$SHA256  $TARBALL" ]; then
        printf '%b%s%b\n' "$ERROR" "The gitleaks download does not match its expected checksum; nothing was installed." "$NC"
        exit 1
    fi
    mkdir -p "$HOME/.local/bin"
    tar -xzf "$TARBALL" -C "$TMP_DIR" gitleaks && install -m 755 "$TMP_DIR/gitleaks" "$HOME/.local/bin/gitleaks" || exit 1
    printf '%bgitleaks installed at ~/.local/bin/gitleaks%b\n' "$GREEN" "$NC"
fi

mkdir -p "$(dirname "$TEMPLATE_LINK")"
ln -sfn "$TEMPLATE_SOURCE" "$TEMPLATE_LINK" &&
    git config --global init.templateDir "$TEMPLATE_LINK" &&
    printf '%b%s%b\n' "$GREEN" "New clones get the pre-push secret scan. For a clone you already have, run \`git init\` in it once." "$NC"
