#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/uninstall.sh"

autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/dropbox-tray.desktop"
if [[ -f $autostart && ! -L $autostart ]] &&
    cmp -s -- "$package_dir/dropbox-tray.desktop" "$autostart"; then
    rm -- "$autostart"
fi
if systemctl --user is-active --quiet dropbox-tray.scope; then
    systemctl --user stop dropbox-tray.scope
fi
remove_native_packages snixembed
