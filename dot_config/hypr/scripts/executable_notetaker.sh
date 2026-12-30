#!/bin/bash
#
# notetaker.sh — atomic capture into the Obsidian Vault
#
# Usage:
#   notetaker.sh [kind]    kind is one of Note|Idea|Observation|Memory (default: Note)
#
# Every capture is its own markdown file. The kind selects the destination
# folder; the folder IS the type, so no `type` property is written. Output
# matches the vault's "Capture" template so Bases treat scripted and in-app
# captures the same. Obsidian does not need to be running.
#
# Headless sync uploads anything in the vault within a second, so the capture is
# drafted outside it and moved in on close, and only if something was written.

VAULT="$HOME/Vault"
DRAFTS="${XDG_STATE_HOME:-$HOME/.local/state}/notetaker"
kind="${1:-Note}"

# Plain notes land in an inbox, apart from the titled notes they get sorted into.
case "$kind" in
    Note)        dir="$VAULT/Notes/Quick Notes" ;;
    Idea)        dir="$VAULT/Ideas" ;;
    Observation) dir="$VAULT/Observations" ;;
    Memory)      dir="$VAULT/Memories" ;;
    *) notify-send "Notetaker" "Unknown kind: $kind"; exit 1 ;;
esac

# Notes and observations are timestamped; ideas and memories are named by hand.
case "$kind" in
    Idea|Memory)
        name=$(rofi -dmenu -l 0 -theme-str 'listview { enabled: false; }' -p " ${kind^} name" </dev/null)
        [[ -z "$name" ]] && exit 0
        # Characters that break the path, Obsidian links, or filenames on other devices
        name=${name//[][\\\/:*?\"<>|#^]/-}
        ;;
    *)
        name=$(date +"%Y-%m-%dT%H%M%S")
        ;;
esac

# Single `created` property (second precision; the colon is safe inside
# frontmatter), then a blank line and empty body for the cursor to land in.
stub="---
created: $(date +"%Y-%m-%dT%H:%M:%S")
---"

# Each draft gets its own directory so the file can carry its final name.
mkdir -p "$DRAFTS"
draft_dir=$(mktemp -d "$DRAFTS/XXXXXX") || exit 1
draft="$draft_dir/$name.md"
printf '%s\n\n' "$stub" > "$draft"

# Save on every keystroke so closing the window mid-insert keeps the text.
ghostty --title=Notetaker -e nvim \
    -c "normal! G" \
    -c "autocmd TextChangedI,TextChangedP <buffer> silent noautocmd update" \
    -c "startinsert" \
    "$draft"

if [[ "$(tr -d '[:space:]' < "$draft")" == "${stub//[[:space:]]/}" ]]; then
    rm -r "$draft_dir"
    notify-send "Notetaker" "Nothing written, not saved: $name"
    exit 0
fi

mkdir -p "$dir"

# Never clobber an existing capture (e.g. two stamps in the same second);
# append an incrementing suffix instead.
file="$dir/$name.md"
n=1
while [[ -e "$file" ]]; do
    file="$dir/$name $n.md"
    ((n++))
done

if mv -n "$draft" "$file"; then
    rmdir "$draft_dir"
else
    notify-send -u critical "Notetaker" "Could not save to the vault. Draft kept at $draft"
    exit 1
fi
