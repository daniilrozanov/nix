#!/bin/sh

case "$1" in
    play-pause) method=togglePlaying; fallback=play-pause ;;
    next) method=next; fallback=next ;;
    previous) method=previous; fallback=previous ;;
    next-player) method=nextPlayer ;;
    previous-player) method=previousPlayer ;;
    *) exit 2 ;;
esac

# Use the bar's playback history. Select its config explicitly so another
# running Quickshell config (e.g. tests) cannot receive multimedia keys.
config="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/shell.qml"
if qs ipc --path "$config" call media "$method" >/dev/null 2>&1; then
    exit 0
fi

# Player selection belongs to Quickshell; there is nothing to switch when it
# is unavailable. Keep ordinary playback keys usable with playerctl.
if [ -n "$fallback" ]; then
    exec playerctl "$fallback"
fi
exit 1
