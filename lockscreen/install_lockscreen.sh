#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_SHELL="/usr/share/plasma/shells/org.kde.plasma.desktop"
LOCAL_SHELLS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/plasma/shells"
TEST_SHELL_ID="org.kde.military.lockscreen"
TEST_SHELL_DIR="$LOCAL_SHELLS_DIR/$TEST_SHELL_ID"
DESKTOP_OVERRIDE_DIR="$LOCAL_SHELLS_DIR/org.kde.plasma.desktop"
MARKER_NAME=".military-lockscreen-managed"

usage() {
    cat <<EOF
Usage: $(basename "$0") [--install | --test | --uninstall]

Options:
  --install     Install the Military Tactical Lockscreen for the current user's
                Plasma 6 sleep/wakeup screen (kscreenlocker) without modifying
                SDDM or system files. (default)
  --test        Stage the isolated test shell and launch kscreenlocker_greet
                in safe preview mode (--testing).
  --uninstall   Remove the user lockscreen override and test shell, restoring
                the default KDE Plasma 6 lockscreen immediately.
EOF
}

stage_shell_package() {
    local target_dir="$1"
    local metadata_src="$2"

    rm -rf "$target_dir"
    mkdir -p "$target_dir/contents"

    if [[ "$metadata_src" == "$SYSTEM_SHELL/"* ]]; then
        ln -s "$metadata_src" "$target_dir/metadata.json"
    else
        cp -f "$metadata_src" "$target_dir/metadata.json"
    fi

    for item in "$SYSTEM_SHELL/contents/"*; do
        local name
        name="$(basename "$item")"
        if [[ "$name" == "lockscreen" || "$name" == "logout" ]]; then
            continue
        fi
        ln -s "$item" "$target_dir/contents/$name"
    done

    cp -a "$SCRIPT_DIR/contents/lockscreen" "$target_dir/contents/lockscreen"

    local logout_src="$SCRIPT_DIR/../logout/contents/logout"
    if [[ -d "$logout_src" ]]; then
        cp -a "$logout_src" "$target_dir/contents/logout"
    elif [[ -d "$SYSTEM_SHELL/contents/logout" ]]; then
        ln -s "$SYSTEM_SHELL/contents/logout" "$target_dir/contents/logout"
    fi
}

ensure_system_shell() {
    if [[ ! -d "$SYSTEM_SHELL/contents" ]]; then
        echo "Error: System Plasma shell not found at $SYSTEM_SHELL" >&2
        exit 1
    fi
}

do_stage_test() {
    ensure_system_shell
    mkdir -p "$LOCAL_SHELLS_DIR"
    stage_shell_package "$TEST_SHELL_DIR" "$SCRIPT_DIR/metadata.json"
    echo "Staged isolated test shell at: $TEST_SHELL_DIR"
}

do_install() {
    ensure_system_shell
    mkdir -p "$LOCAL_SHELLS_DIR"

    # Preserve any pre-existing user plasma shell override not created by us
    if [[ -e "$DESKTOP_OVERRIDE_DIR" && ! -f "$LOCAL_SHELLS_DIR/$MARKER_NAME" ]]; then
        local backup_dir="${DESKTOP_OVERRIDE_DIR}.bak.$(date +%Y%m%d_%H%M%S)"
        echo "Backing up existing user shell override to: $backup_dir"
        mv "$DESKTOP_OVERRIDE_DIR" "$backup_dir"
    fi

    stage_shell_package "$DESKTOP_OVERRIDE_DIR" "$SYSTEM_SHELL/metadata.json"
    touch "$LOCAL_SHELLS_DIR/$MARKER_NAME"

    # Also keep the standalone test shell up to date
    stage_shell_package "$TEST_SHELL_DIR" "$SCRIPT_DIR/metadata.json"

    echo ""
    echo "Installed Military Tactical Lockscreen for sleep/wakeup (Plasma 6 kscreenlocker)."
    echo "  Active override : $DESKTOP_OVERRIDE_DIR/contents/lockscreen"
    echo "  Test shell      : $TEST_SHELL_DIR"
    echo "  SDDM untouched  : root Main.qml / /etc/sddm.conf.d/ unmodified"
    echo ""
    echo "Test safely anytime with:"
    echo "  /usr/lib/kscreenlocker_greet --testing --shell $TEST_SHELL_ID"
    echo "Revert to default Plasma lockscreen anytime with:"
    echo "  $0 --uninstall"
}

do_uninstall() {
    if [[ -f "$LOCAL_SHELLS_DIR/$MARKER_NAME" ]]; then
        rm -rf "$DESKTOP_OVERRIDE_DIR"
        rm -f "$LOCAL_SHELLS_DIR/$MARKER_NAME"
        echo "Removed override: $DESKTOP_OVERRIDE_DIR"
    elif [[ -e "$DESKTOP_OVERRIDE_DIR" ]]; then
        echo "Skipping $DESKTOP_OVERRIDE_DIR (not created by this installer)."
    fi

    if [[ -e "$TEST_SHELL_DIR" ]]; then
        rm -rf "$TEST_SHELL_DIR"
        echo "Removed test shell: $TEST_SHELL_DIR"
    fi

    echo "Restored default KDE Plasma 6 lockscreen."
}

MODE="${1:---install}"
case "$MODE" in
    --install)
        do_install
        ;;
    --stage-test)
        do_stage_test
        ;;
    --test)
        do_stage_test
        exec /usr/lib/kscreenlocker_greet --testing --shell "$TEST_SHELL_ID"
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
