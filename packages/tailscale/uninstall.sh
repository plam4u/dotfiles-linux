#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/uninstall.sh"
. /etc/os-release

if systemctl --user cat taildrop.service >/dev/null 2>&1; then
    systemctl --user disable --now taildrop.service
fi
if systemctl cat tailscaled.service >/dev/null 2>&1; then
    sudo systemctl disable --now tailscaled.service
fi
if [[ $ID == debian ]]; then
    remove_native_packages tailscale tailscale-archive-keyring
    remove_matching_file "$package_dir/tailscale.list" /etc/apt/sources.list.d/tailscale.list
fi
