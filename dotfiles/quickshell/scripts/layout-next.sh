#!/bin/sh
main=$(hyprctl -j devices | jq -r '.keyboards[] | select(.main == true) | .name' | head -n1)
hyprctl switchxkblayout "$main" next
