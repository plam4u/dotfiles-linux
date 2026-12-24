#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/install.sh"
. /etc/os-release

if [[ $ID == debian ]] && ! command -v tailscale >/dev/null; then
    installer=$(mktemp)
    trap 'rm -f -- "$installer"' EXIT
    download_verified https://tailscale.com/install.sh \
        361bef21cb4bd5d6a5d09d00863231dec9da07a0d17a8cd9f39bc55e62628558 "$installer"
    sh "$installer"
fi

sudo systemctl enable --now tailscaled.service

# Taildrop requires write access to the local Tailscale API.
user=$(id -un)
operator=$(sudo tailscale debug prefs | jq -r '.OperatorUser // empty')
if [[ -z $operator ]]; then
    printf 'Setting %s as the local Tailscale operator for Taildrop.\n' "$user"
    sudo tailscale set --operator="$user"
elif [[ $operator != "$user" ]]; then
    printf 'Taildrop needs operator access. Keeping existing Tailscale operator %s.\n' "$operator" >&2
    exit 1
fi

systemctl --user daemon-reload
systemctl --user enable "$package_dir/taildrop.service"
systemctl --user restart taildrop.service

if ! tailscale status --json | jq -e '.BackendState == "Running"' >/dev/null; then
    printf 'Connect this device with sudo tailscale up and complete sign-in if prompted.\n'
fi
