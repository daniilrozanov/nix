#!/bin/sh
wifi=$(nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi | awk -F: '$1 == "yes" { print $2 " (" $3 "%)"; exit }')
[ -n "$wifi" ] && { echo "$wifi"; exit 0; }
eth=$(nmcli -t -f TYPE,STATE,CONNECTION dev | awk -F: '$1 == "ethernet" && $2 == "connected" { print $3; exit }')
[ -n "$eth" ] && { echo "$eth"; exit 0; }
echo "Disconnected"
