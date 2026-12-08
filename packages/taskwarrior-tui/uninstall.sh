#!/usr/bin/env bash
set -euo pipefail

name=taskwarrior-tui
prefix="$HOME/.local/opt/$name"
link="$HOME/.local/bin/$name"
if [[ -L $link && $(readlink -- "$link") == "$prefix/$name" ]]; then
    rm -- "$link"
fi
if [[ -d $prefix ]]; then
    rm -f -- "$prefix/$name"
    rmdir --ignore-fail-on-non-empty -- "$prefix"
fi
