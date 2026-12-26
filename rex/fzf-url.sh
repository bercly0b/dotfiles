#!/bin/sh
# Pick URLs from a Rex block's screen and scrollback with fzf and open them.
# Usage: fzf-url.sh BLOCK

urls=$(rex capture -b "$1" --unwrap |
    grep -oE "(https?|ftp)://[[:alnum:]][^[:space:]\"'<>]*" |
    sed -E 's/[].,;:!?)}]+$//' |
    awk '{ line[NR] = $0 } END { for (i = NR; i > 0; i--) if (!seen[line[i]]++) print line[i] }')

[ -z "$urls" ] && exit 0

printf '%s\n' "$urls" |
    fzf --multi --height=100% --prompt='open> ' |
    while IFS= read -r url; do
        # needs Remote Control turned on in the Rex app's settings
        rex open "$url"
    done
