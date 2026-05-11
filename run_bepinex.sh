#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

export MONO_IOMAP=all
export LD_LIBRARY_PATH="$PWD/lib64:$PWD${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

LAUNCHER="BepInEx.NET.Framework.Launcher.exe"
LAUNCHER_CONFIG="$LAUNCHER.config"
HOST="BepInExLauncher"
HOST_EXE="$HOST.exe"
HOST_CONFIG="$HOST.exe.config"

mono_missing() {
    cat >&2 <<'EOF'
BepInEx could not start because no Mono runtime is available.

Salt and Sanctuary normally runs BepInEx through the Mono runtime embedded in
the game's Salt executable. That host could not be prepared, and no system Mono
was found. Install Mono for your distro and run this script again:

  Debian/Ubuntu: sudo apt install mono-runtime
  Fedora:        sudo dnf install mono-core
  Arch:          sudo pacman -S mono
  openSUSE:      sudo zypper install mono-core

Official packages: https://www.mono-project.com/download/stable/
EOF
    exit 1
}

run_with_system_mono() {
    if ! command -v mono >/dev/null 2>&1; then
        mono_missing
    fi
    exec mono "$LAUNCHER" "$@"
}

prepare_embedded_host() {
    if [ ! -f "$LAUNCHER" ] || [ ! -f "Salt" ] || [ ! -x "Salt" ]; then
        return 1
    fi

    if [ ! -f "$HOST" ] || ! cmp -s "Salt" "$HOST"; then
        cp -f "Salt" "$HOST" || return 1
        chmod +x "$HOST" || return 1
    fi

    if [ ! -f "$HOST_EXE" ] || ! cmp -s "$LAUNCHER" "$HOST_EXE"; then
        cp -f "$LAUNCHER" "$HOST_EXE" || return 1
    fi

    if [ -f "$LAUNCHER_CONFIG" ]; then
        if [ ! -f "$HOST_CONFIG" ] || ! cmp -s "$LAUNCHER_CONFIG" "$HOST_CONFIG"; then
            cp -f "$LAUNCHER_CONFIG" "$HOST_CONFIG" || return 1
        fi
    fi

    return 0
}

# Set BEPINEX_FORCE_MONO=1 to use system Mono instead of the game's runtime.
if [ "${BEPINEX_FORCE_MONO:-0}" != "1" ] && prepare_embedded_host; then
    exec "./$HOST" "$@"
fi

run_with_system_mono "$@"
