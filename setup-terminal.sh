#!/bin/bash

# ===> Colors ======================================================================================
GREEN="\033[32m"
WARNING="\033[33m"
NC="\033[0m"
# ==================================================================================================

OS_NAME=""
LINUX="Linux"
MACOS="macOS"

UBUNTU="Ubuntu"
DEBIAN="Debian"
ARCH="Arch"

case $(uname) in
Darwin)
    OS_NAME=$MACOS
    ;;

Linux)
    OS_NAME=$LINUX
    ;;
esac

# ===> Detect Linux Distribution ===================================================================
case $OS_NAME in
"$LINUX")
    if command -v lsb_release &>/dev/null; then
        OS_INFO=$(lsb_release -a 2>/dev/null)

        case $OS_INFO in
        *"$UBUNTU"*)
            DISTRO_NAME=$UBUNTU
            ;;
        *"$DEBIAN"*)
            DISTRO_NAME=$DEBIAN
            ;;
        *"$ARCH"*)
            DISTRO_NAME=$ARCH
            ;;
        esac
    fi
    ;;
esac
# ==================================================================================================

# ===> Arugments ===================================================================================
for i in "$@"; do
    case $i in
    --iterm2)
        SETUP_ITERM2=true
        shift
        ;;
    --kitty)
        SETUP_KITTY=true
        shift
        ;;
    --ghostty)
        SETUP_GHOSTTY=true
        shift
        ;;
    --zmx)
        SETUP_ZMX=true
        shift
        ;;
    *)
        printf '%s\n' "Unknown option $i"
        exit 1
        ;;
    esac
done
# ==================================================================================================

# zmx goes first so kitty's agent status bar finds it when both are set up.
if [ "$SETUP_ZMX" = true ]; then
    printf '%s\n' "Ready to setup zmx"

    if [ -x "$(command -v zmx)" ]; then
        printf '%bzmx is already installed%b\n' "$GREEN" "$NC"
    else
        ZMX_VERSION="1.0.2"
        case $OS_NAME in
        "$MACOS") ZMX_OS="macos" ;;
        *) ZMX_OS="linux" ;;
        esac
        case $(uname -m) in
        x86_64 | amd64) ZMX_ARCH="x86_64" ;;
        arm64 | aarch64) ZMX_ARCH="aarch64" ;;
        esac
        # From the assets of https://github.com/neurosnap/zmx/releases/tag/v1.0.2
        case "$ZMX_OS-$ZMX_ARCH" in
        linux-x86_64) ZMX_SHA256="2b749b04da1f09a60d08b296b0cb530408f45673bd1e26d6c004b7d96d36f4dd" ;;
        linux-aarch64) ZMX_SHA256="630c47a1ff93112df5a323e4cee8bfe9abaec0d16501f7f160c33093b914ee7c" ;;
        macos-x86_64) ZMX_SHA256="9c892d925f02de960ad29e81a8cd1d0ecab68d81178b7179bf8e8648cac12199" ;;
        macos-aarch64) ZMX_SHA256="340732b4c4251162487e7865af05b29c45b5ebb667647452916f37253c5e6565" ;;
        *)
            printf '%b%s%b\n' "$WARNING" "No zmx build for $(uname -m). Please visit https://zmx.sh to install zmx." "$NC"
            exit 1
            ;;
        esac

        printf '%s\n' "Installing zmx $ZMX_VERSION..."
        ZMX_TMP=$(mktemp -d)
        ZMX_TARBALL="$ZMX_TMP/zmx.tar.gz"
        curl -fsSL "https://zmx.sh/a/zmx-$ZMX_VERSION-$ZMX_OS-$ZMX_ARCH.tar.gz" -o "$ZMX_TARBALL" || {
            rm -rf "$ZMX_TMP"
            exit 1
        }
        if [ "$(shasum -a 256 "$ZMX_TARBALL" 2>/dev/null || sha256sum "$ZMX_TARBALL")" != "$ZMX_SHA256  $ZMX_TARBALL" ]; then
            rm -rf "$ZMX_TMP"
            printf '%b%s%b\n' "$WARNING" "The zmx download does not match its expected checksum; nothing was installed." "$NC"
            exit 1
        fi
        mkdir -p "$HOME/.local/bin"
        tar -xzf "$ZMX_TARBALL" -C "$ZMX_TMP" zmx && install -m 755 "$ZMX_TMP/zmx" "$HOME/.local/bin/zmx"
        ZMX_STATUS=$?
        rm -rf "$ZMX_TMP"
        [ "$ZMX_STATUS" -eq 0 ] || exit 1
        printf '%bzmx installed at ~/.local/bin/zmx%b\n' "$GREEN" "$NC"
    fi
fi

if [ "$SETUP_KITTY" = true ]; then
    printf '%s\n' "Ready to setup kitty"

    # Install kitty if it's not installed
    if ! [ -x "$(command -v kitty)" ]; then
        printf '%s\n' "Installing kitty..."
        case $OS_NAME in
        "$MACOS")
            brew install --cask kitty
            ;;
        "$LINUX")
            case $DISTRO_NAME in
            "$ARCH")
                paru -S --noconfirm kitty
                ;;
            *)
                printf '%b%s%b\n' "$WARNING" "Currently we only support install kitty terminal for Arch Linux.\nPlease visit https://github.com/kovidgoyal/kitty to install kitty." "$NC"
                ;;
            esac
            ;;
        *) ;;
        esac
    fi
    printf '%bkitty is already installed%b\n' "$GREEN" "$NC"

    KITTY_LOCAL_CONFIG_PATH="./.config/kitty/local.conf"

    if [ -e "$KITTY_LOCAL_CONFIG_PATH" ]; then
        rm "$KITTY_LOCAL_CONFIG_PATH" 2>/dev/null && printf '%bRemoved original local kitty config%b\n' "$GREEN" "$NC"
    fi

    case $OS_NAME in
    "$MACOS")
        cp ./.config/kitty/local.mac.conf ./.config/kitty/local.conf

        KITTY_SESSION_DIR="$HOME/Library/Application Support/kitty"
        KITTY_SESSION_FILE="$KITTY_SESSION_DIR/session.kitty-session"
        KITTY_SESSION_AGENT_LABEL="kitty-session-autosave"
        KITTY_SESSION_AGENT="$HOME/Library/LaunchAgents/$KITTY_SESSION_AGENT_LABEL.plist"

        mkdir -p "$KITTY_SESSION_DIR" "$HOME/Library/LaunchAgents"
        [ -e "$KITTY_SESSION_FILE" ] || printf 'launch\n' >"$KITTY_SESSION_FILE"
        cp "./.config/kitty/$KITTY_SESSION_AGENT_LABEL.plist" "$KITTY_SESSION_AGENT"
        plutil -replace ProgramArguments.3 -string "$(command -v kitty)" "$KITTY_SESSION_AGENT"
        launchctl bootout "gui/$(id -u)/$KITTY_SESSION_AGENT_LABEL" 2>/dev/null || true
        launchctl bootstrap "gui/$(id -u)" "$KITTY_SESSION_AGENT"
        ;;
    "$LINUX")
        cp ./.config/kitty/local.arch.conf ./.config/kitty/local.conf

        KITTY_SESSION_DIR="$HOME/.local/state/kitty"
        KITTY_SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
        KITTY_SESSION_SERVICE="kitty-session-autosave.service"
        KITTY_SESSION_TIMER="kitty-session-autosave.timer"

        mkdir -p "$KITTY_SESSION_DIR" "$KITTY_SYSTEMD_USER_DIR"
        [ -e "$KITTY_SESSION_DIR/session.kitty-session" ] || printf 'launch\n' >"$KITTY_SESSION_DIR/session.kitty-session"
        cp "./.config/kitty/$KITTY_SESSION_SERVICE" "./.config/kitty/$KITTY_SESSION_TIMER" "$KITTY_SYSTEMD_USER_DIR"

        if command -v systemctl &>/dev/null && systemctl --user daemon-reload; then
            systemctl --user enable "$KITTY_SESSION_TIMER"
            systemctl --user restart "$KITTY_SESSION_TIMER"
        else
            printf '%b%s%b\n' "$WARNING" "systemd user session is unavailable; skipped automatic kitty session saving." "$NC"
        fi
        ;;
    *) ;;
    esac

    ./scripts/setup-config-dir.sh --name=Kitty --config-dir=kitty || exit 1
    # Reuse kitty's bundled Python so standalone setup needs no extra runtime.
    kitty +runpy 'import runpy; runpy.run_path(".config/kitty/agent-status/setup-hooks.py", run_name="__main__")' --apply || exit 1
fi

if [ "$SETUP_GHOSTTY" = true ]; then
    printf '%s\n' "Ready to setup ghostty"
    ./scripts/setup-ghostty.sh
fi

if [ "$SETUP_ITERM2" = true ]; then
    printf '%s\n' "Ready to setup iterm2"
    ./scripts/setup-iterm2.sh
fi

printf '\n'
printf '%bTerminal Setup Completed!%b\n' "$GREEN" "$NC"
