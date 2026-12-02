#!/bin/bash
#
# active-window.sh — the focused window's app name for waybar's custom/window,
# one line per change, an empty line when nothing is focused.
#
# Stands in for hyprland/window, which reads each workspace's last-focused
# window. Hyprland leaves that unset for a moment when a dragged window lands
# on another monitor, and a floating window gets no later event to fix it, so
# the module kept an empty pill. This asks for the focused window itself.

socket="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

# A class is the app ID, often reverse-DNS; show the app's name instead.
app_name() {
    case "${1,,}" in
        com.mitchellh.ghostty) echo "Ghostty" ;;
        zen | zen-alpha | zen-beta | zen-browser) echo "Zen Browser" ;;
        org.pulseaudio.pavucontrol) echo "Volume Control" ;;
        blueman-manager) echo "Bluetooth Manager" ;;
        nm-connection-editor) echo "Network Connections" ;;
        com.moonlight_stream.moonlight) echo "Moonlight" ;;
        keymapp) echo "Keymapp" ;;
        steam) echo "Steam" ;;
        *) echo "$1" ;;
    esac
}

emit() {
    local name
    name=$(app_name "$(hyprctl activewindow -j | jq -r '.class // empty')")
    # A title change fires activewindow too; only a new app name is news.
    if [[ "$name" != "$last" ]]; then
        printf '%s\n' "$name"
        last="$name"
    fi
}

# No app name is a newline, so the first emit always prints, even an empty one.
last=$'\n'
emit
socat -U - "UNIX-CONNECT:$socket" | while read -r event; do
    case "${event%%>>*}" in
        activewindow | closewindow | focusedmon | workspace | movewindow) emit ;;
    esac
done
