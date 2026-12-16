#!/usr/bin/env bash

case "$1" in
    toggle)
        if mullvad status | grep -q "Connected"; then
            mullvad disconnect
        else
            mullvad connect
        fi
        # Signal waybar to update the module immediately
        pkill -RTMIN+8 waybar
        ;;
    status)
        full_status=$(mullvad status)
        status=$(echo "$full_status" | head -n 1)
        
        if echo "$status" | grep -q "Connected"; then
            server=$(echo "$full_status" | awk '/Relay:/ {print $2}')
            if [ -z "$server" ]; then server="Connected"; fi
            text="$server <span font='16' rise='-2pt'>󰖂</span>"
            class="connected"
        elif echo "$status" | grep -q "Connecting"; then
            text="Connecting... <span font='16' rise='-2pt'>󰖂</span>"
            class="connecting"
        else
            text="Disconnected <span font='16' rise='-2pt'>󰖂</span>"
            class="disconnected"
        fi
        
        echo "$full_status" | jq -Rsc --unbuffered --arg text "$text" --arg class "$class" '{text: $text, class: $class, tooltip: (.|rtrimstr("\n"))}'
        ;;
esac
