#!/usr/bin/env bash
set -euo pipefail

destination="$HOME/.local/lib/godot/godot"
launcher="$HOME/.local/bin/godot"
if [[ -L $launcher && $(readlink -- "$launcher") == "$destination" ]]; then
    rm -fv -- "$launcher"
fi
rm -fv -- "$destination"
