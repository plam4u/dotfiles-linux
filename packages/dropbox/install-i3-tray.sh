#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/install.sh"

autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/dropbox-tray.desktop"
if [[ -L $autostart || ( -e $autostart && ! -f $autostart ) ]] ||
    { [[ -f $autostart ]] && ! cmp -s -- "$package_dir/dropbox-tray.desktop" "$autostart"; }; then
    printf 'Review the existing autostart entry at %s before retrying.\n' "$autostart" >&2
    exit 1
fi

if [[ $(dpkg-query -W -f='${db:Status-Status}' -- snixembed 2>/dev/null) != installed ]]; then
    sudo apt-get update
    if ! command -v curl >/dev/null || [[ ! -s /etc/ssl/certs/ca-certificates.crt ]]; then
        sudo apt-get install -y --no-remove -- curl ca-certificates
    fi

    work_dir=$(mktemp -d)
    trap 'rm -r -- "$work_dir"' EXIT
    name=snixembed_0.3.3-2_amd64.deb
    download_verified "https://deb.debian.org/debian/pool/main/s/snixembed/$name" \
        5698690bbd6b4e623db02a2899ccb970235bd8a71749791df866fb16ec1c3add "$work_dir/$name"
    chmod 0755 "$work_dir"
    sudo apt-get install -y --no-remove -- "$work_dir/$name"
fi

install -D -m 0644 -- "$package_dir/dropbox-tray.desktop" "$autostart"
if [[ :${XDG_CURRENT_DESKTOP:-}: == *:i3:* && -n ${DISPLAY:-} ]]; then
    if ! systemctl --user is-active --quiet dropbox-tray.scope; then
        systemd-run --user --scope --quiet --unit=dropbox-tray /usr/bin/snixembed --fork
    fi
    printf '  Dropbox tray bridge is ready. If Dropbox is open, quit and reopen it.\n'
fi
