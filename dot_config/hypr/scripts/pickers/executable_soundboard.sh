#!/bin/bash
# ICON: 󰐹
#
# soundboard picker — play any sound by name.
#
# Lists every sound in the soundboard folder, on a key or not, so one with no key
# left is still a search away. Cartwall plays it, which keeps the sound's own
# volume and the overlap setting.

source "$(dirname "$0")/_common.sh"

mapfile -t sounds < <(cartwall list 2>/dev/null)

if [[ ${#sounds[@]} -eq 0 ]]; then
    notify-send "Soundboard" "No sounds found"
    exit 1
fi

names=("${sounds[@]##*/}")
selection=$(printf '%s\n' "${names[@]%.*}" | "${ROFI_DMENU[@]}" -no-custom -format i -p "󰐹 Sound")
[[ -z "$selection" ]] && exit 0

err=$(cartwall play "${sounds[selection]}" 2>&1) || notify-send -u critical "Soundboard" "$err"
