#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_SHELL="/usr/share/plasma/shells/org.kde.plasma.desktop"
LOCAL_SHELLS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells"
DESKTOP_OVERRIDE_DIR="$LOCAL_SHELLS_DIR/org.kde.plasma.desktop"
LOGOUT_TARGET_DIR="$DESKTOP_OVERRIDE_DIR/contents/logout"

usage() {
    cat <<EOF
Usage: $(basename "$0") [--install | --test | --uninstall]

Options:
  --install     Install the Military Tactical Logout Confirmation Screen for
                the current user's KDE Plasma 6 desktop session (ksmserver)
                without modifying SDDM, lockscreen, or system files. (default)
  --test        Launch ksmserver-logout-greeter in a safe preview window
                (--windowed) without terminating your session.
  --uninstall   Revert contents/logout back to the system default Plasma 6 logout.
EOF
}

ensure_desktop_override() {
    if [[ ! -d "$DESKTOP_OVERRIDE_DIR/contents" ]]; then
        echo "Creating user plasma shell override at $DESKTOP_OVERRIDE_DIR..."
        mkdir -p "$DESKTOP_OVERRIDE_DIR/contents"
        if [[ -f "$SYSTEM_SHELL/metadata.json" ]]; then
            ln -sf "$SYSTEM_SHELL/metadata.json" "$DESKTOP_OVERRIDE_DIR/metadata.json"
        fi
        for item in "$SYSTEM_SHELL/contents/"*; do
            local name
            name="$(basename "$item")"
            if [[ "$name" != "logout" && "$name" != "lockscreen" ]]; then
                ln -sf "$item" "$DESKTOP_OVERRIDE_DIR/contents/$name"
            fi
        done
    fi
}

do_install() {
    ensure_desktop_override
    rm -rf "$LOGOUT_TARGET_DIR"
    cp -a "$SCRIPT_DIR/contents/logout" "$LOGOUT_TARGET_DIR"

    echo ""
    echo "Installed Military Tactical Logout Screen for KDE Plasma 6."
    echo "  Location: $LOGOUT_TARGET_DIR"
    echo "  Lockscreen & SDDM: completely untouched and isolated."
    echo ""
    echo "Test safely anytime in a window with:"
    echo "  $0 --test"
    echo "  (or: /usr/lib/ksmserver-logout-greeter --windowed)"
    echo ""
    echo "Revert to default Plasma logout screen anytime with:"
    echo "  $0 --uninstall"
}

do_test() {
    if [[ -x /usr/lib/ksmserver-logout-greeter ]]; then
        exec /usr/lib/ksmserver-logout-greeter --windowed
    else
        echo "Error: /usr/lib/ksmserver-logout-greeter not found." >&2
        exit 1
    fi
}

do_uninstall() {
    if [[ -d "$LOGOUT_TARGET_DIR" ]]; then
        rm -rf "$LOGOUT_TARGET_DIR"
        if [[ -d "$SYSTEM_SHELL/contents/logout" ]]; then
            ln -sf "$SYSTEM_SHELL/contents/logout" "$LOGOUT_TARGET_DIR"
        fi
        echo "Reverted logout screen to system default ($SYSTEM_SHELL/contents/logout)."
    else
        echo "Nothing to uninstall at $LOGOUT_TARGET_DIR."
    fi
}

MODE="${1:---install}"
case "$MODE" in
    --install)
        do_install
        ;;
    --test)
        do_test
        ;;
    --uninstall)
        do_uninstall
        ;;
    -h|--help)
        usage
        ;;
    *)
        usage >&2
        exit 1
        ;;
esac
