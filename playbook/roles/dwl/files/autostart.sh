#!/usr/bin/env bash

export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"
dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=wlroots &

dunst &
(sleep 0.5 && waybar > /tmp/waybar.log 2>&1) &
(sleep 1.5 && DISPLAY=:0 XDG_CURRENT_DESKTOP=Unity dropbox > /tmp/dropbox.log 2>&1) &

STATUS_FILE="/tmp/dwl-status-$WAYLAND_DISPLAY"
tags=""
layout="[]="
title=""

# Escape special XML characters in window titles so Pango markup never breaks
escape_pango() {
    local s="$1"
    s="${s//&/&amp;}"
    s="${s//</&lt;}"
    s="${s//>/&gt;}"
    printf '%s' "$s"
}

command -v tuxedo-control-center >/dev/null 2>&1 && tuxedo-control-center --tray &

while IFS= read -r line; do
    rest="${line#* }"
    key="${rest%% *}"
    val="${rest#* }"

    case "$key" in
        tags)
            read -r occ sel _ <<< "$val"
            out=""
            for i in {0..8}; do
                num=$((i + 1))
                mask=$((1 << i))
                if (( sel & mask )); then
                    # Active tag: solid cyan block with bright white bold text
                    out+="<span background='#005577' foreground='#eeeeee' weight='bold'> $num </span>"
                elif (( occ & mask )); then
                    # Occupied tag: subtle grey highlight + dot indicator
                    out+="<span background='#333333' foreground='#eeeeee'> $num•</span>"
                else
                    # Empty tag: muted grey text
                    out+="<span foreground='#777777'> $num </span>"
                fi
            done
            tags="$out"
            ;;
        layout)
            layout=$(escape_pango "$val")
            ;;
        title)
            title=$(escape_pango "$val")
            ;;
    esac

    printf "%s  <span foreground='#bbbbbb'>%s</span>  <span foreground='#eeeeee'>%s</span>\n" \
        "$tags" "$layout" > "$STATUS_FILE"
    pkill -RTMIN+1 waybar 2>/dev/null
done
