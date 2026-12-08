#!/usr/bin/env bash
set -euo pipefail

if ! command -v task >/dev/null; then
    printf 'Taskwarrior TUI needs Taskwarrior. Run ./bin/pm install taskwarrior and make sure task is on PATH.\n' >&2
    exit 1
fi

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/install.sh"

name=taskwarrior-tui
prefix="$HOME/.local/opt/$name"
link="$HOME/.local/bin/$name"
if [[ -e $link || -L $link ]] && [[ $(readlink -- "$link") != "$prefix/$name" ]]; then
    printf 'Review the existing path at %s before retrying.\n' "$link" >&2
    exit 1
fi

asset="$name-x86_64-unknown-linux-musl"
url="https://github.com/kdheepak/taskwarrior-tui/releases/latest/download/$asset"
if ! command -v curl >/dev/null || [[ ! -s /etc/ssl/certs/ca-certificates.crt ]]; then
    sudo apt-get update
    sudo apt-get install -y --no-remove -- curl ca-certificates
fi
checksum=$(curl --fail --silent --show-error --location --proto '=https' "$url.sha256")
read -r digest _ <<< "$checksum"
if [[ ! $digest =~ ^[[:xdigit:]]{64}$ ]]; then
    printf 'Invalid checksum for the latest Taskwarrior TUI release.\n' >&2
    exit 1
fi

mkdir -p -- "$prefix" "${link%/*}"
work_dir=$(mktemp -d "$prefix/.install.XXXXXX")
trap 'rm -r -- "$work_dir"' EXIT
download_verified "$url.tar.gz" "$digest" "$work_dir/release.tar.gz"
tar -xzf "$work_dir/release.tar.gz" -C "$work_dir" "$name"
"$work_dir/$name" --version
mv -fT -- "$work_dir/$name" "$prefix/$name"
if [[ ! -L $link ]]; then
    ln -s -- "$prefix/$name" "$link"
fi
