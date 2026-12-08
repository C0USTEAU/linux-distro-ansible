#!/usr/bin/env bash

export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"
export DISPLAY="${DISPLAY:-:0}"
dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP=wlroots &

dunst &
WALL_DEST="$HOME/.local/share/backgrounds/kandinsky1.png"
WALL_SRC="$HOME/Dropbox/wallpapers/kandinsky1.png"
mkdir -p "$(dirname "$WALL_DEST")"
[ ! -f "$WALL_DEST" ] && [ -f "$WALL_SRC" ] && cp "$WALL_SRC" "$WALL_DEST"
[ -f "$WALL_DEST" ] && swaybg -i "$WALL_DEST" -m fill &

(sleep 0.5 && waybar > /tmp/waybar.log 2>&1) &
(
    pkill -x tuxedo-control-center 2>/dev/null || true
    sleep 1.5
    command -v blueman-applet >/dev/null 2>&1 && blueman-applet > /tmp/blueman.log 2>&1 &
    sleep 0.5
    command -v dropbox >/dev/null 2>&1 && DISPLAY=:0 XDG_CURRENT_DESKTOP=Unity dropbox > /tmp/dropbox.log 2>&1 &
    sleep 0.7
    command -v tuxedo-control-center >/dev/null 2>&1 && DISPLAY=:0 XDG_CURRENT_DESKTOP=Unity tuxedo-control-center --tray > /tmp/tcc.log 2>&1 &
) &

STATUS_DIR="/tmp/dwl-status-$WAYLAND_DISPLAY"
[ -f "$STATUS_DIR" ] && rm -f "$STATUS_DIR"
mkdir -p "$STATUS_DIR"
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

while IFS= read -r line; do
    rest="${line#* }"
    key="${rest%% *}"
    val="${rest#* }"

    case "$key" in
        tags)
            read -r occ sel _ <<< "$val"
            for i in {0..4}; do
                num=$((i + 1))
                mask=$((1 << i))
                if (( sel & mask )); then
                    # Active tag: solid cyan block with bright white bold text
                    tag_str="<span background='#005577' foreground='#eeeeee' weight='bold'> $num </span>"
                elif (( occ & mask )); then
                    # Occupied tag: subtle grey highlight + dot indicator
                    tag_str="<span background='#333333' foreground='#eeeeee'> $num•</span>"
                else
                    # Empty tag: muted grey text
                    tag_str="<span foreground='#777777'> $num </span>"
                fi
                printf "%s\n" "$tag_str" > "$STATUS_DIR/tag-$num"
            done
            ;;
        layout)
            layout=$(escape_pango "$val")
            printf "<span foreground='#bbbbbb'> %s </span>\n" "$layout" > "$STATUS_DIR/layout"
            ;;
        title)
            title=$(escape_pango "$val")
            ;;
    esac

    pkill -RTMIN+1 waybar 2>/dev/null
done
