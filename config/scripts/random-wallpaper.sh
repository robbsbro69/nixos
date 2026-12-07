#!/usr/bin/env bash
# Usage: random-wallpaper.sh [category]
#   no argument      -> shuffle every image in ~/wallpapers (and its folders)
#   <category>       -> shuffle only ~/wallpapers/<category>
pkill "^.?mpvpaper" 2>/dev/null  # a video wallpaper would cover the new one
WALL_DIR="$HOME/wallpapers"
CATEGORY="$1"

if [ -n "$CATEGORY" ]; then
    if [ ! -d "$WALL_DIR/$CATEGORY" ]; then
        echo "random-wallpaper: no such category '$CATEGORY'" >&2
        exit 1
    fi
    SEARCH_DIR="$WALL_DIR/$CATEGORY"
    CACHE_KEY=$(printf '%s' "$CATEGORY" | md5sum | cut -d' ' -f1)
else
    SEARCH_DIR="$WALL_DIR"
    CACHE_KEY="all"
fi

CACHE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper-shuffle"
CACHE_FILE="$CACHE_DIR/queue-$CACHE_KEY"
LAST_FILE="$CACHE_DIR/last-$CACHE_KEY"
mkdir -p "$CACHE_DIR"

find_images() {
    find "$SEARCH_DIR" -mindepth 1 -maxdepth 2 -type f \
        -not -path '*/.*' -not -path '*/videos/*' \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' \
           -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null
}

build_fresh_queue() {
    local last=""
    [ -f "$LAST_FILE" ] && last=$(cat "$LAST_FILE")
    if [ -n "$last" ] && [ -f "$last" ]; then
        { find_images | grep -vxF "$last" | shuf --random-source=/dev/urandom
          echo "$last"
        }
    else
        find_images | shuf --random-source=/dev/urandom
    fi > "$CACHE_FILE"
}

if [ ! -s "$CACHE_FILE" ]; then
    build_fresh_queue
else
    TMP=$(mktemp)
    while IFS= read -r line; do
        [ -f "$line" ] && echo "$line"
    done < "$CACHE_FILE" > "$TMP"
    if [ ! -s "$TMP" ]; then
        rm -f "$TMP"
        build_fresh_queue
    else
        mv "$TMP" "$CACHE_FILE"
    fi
fi

selected_path=$(head -n1 "$CACHE_FILE")
if [ -n "$selected_path" ] && [ -f "$selected_path" ]; then
    TMP=$(mktemp)
    tail -n +2 "$CACHE_FILE" > "$TMP"
    mv "$TMP" "$CACHE_FILE"
    echo "$selected_path" > "$LAST_FILE"
    qs ipc call randomwallpaper apply "$selected_path"
fi
