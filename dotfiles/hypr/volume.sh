#!/bin/sh
vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{ print int($2 * 100 + 0.5) }')
case "$1" in
    up)
        if [ "$vol" -lt 16 ]; then
            new=$((vol + 1))
        elif [ "$vol" -lt 30 ]; then
            new=$(((vol / 2 + 1) * 2))
        else
            new=$(((vol / 5 + 1) * 5))
        fi
        ;;
    down)
        if [ "$vol" -gt 30 ]; then
            new=$(((vol - 1) / 5 * 5))
        elif [ "$vol" -gt 16 ]; then
            new=$(((vol - 1) / 2 * 2))
        else
            new=$((vol - 1))
        fi
        ;;
    *) exit 1 ;;
esac
[ "$new" -lt 0 ] && new=0
[ "$new" -gt 100 ] && new=100
wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ "${new}%"
