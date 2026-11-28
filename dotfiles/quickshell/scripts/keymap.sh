#!/bin/sh
keymap=$(hyprctl -j devices | jq -r '.keyboards[] | select(.main == true) | .active_keymap' | head -n1)
case "$keymap" in
    *Russian*) echo RU ;;
    *) echo EN ;;
esac
