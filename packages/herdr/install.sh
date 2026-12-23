#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/install.sh"

destination="$HOME/.local/bin/herdr"
if [[ -L $destination || ( -e $destination && ! ( -f $destination && -x $destination ) ) ]]; then
    printf 'Review the existing file at %s before installing Herdr.\n' "$destination" >&2
    exit 1
fi

asset="herdr-linux-$(uname -m)"
release=$(curl --fail --silent --show-error --location --proto '=https' \
    https://api.github.com/repos/herdrdev/herdr/releases/latest)
tag=$(jq -er '.tag_name | select(test("^v[0-9]+([.][0-9]+)+$"))' <<< "$release")
digest=$(jq -er --arg asset "$asset" \
    '.assets[] | select(.name == $asset) | .digest | select(type == "string" and test("^sha256:[a-f0-9]{64}$"))' \
    <<< "$release")
digest=${digest#sha256:}

if [[ -f $destination ]] && printf '%s  %s\n' "$digest" "$destination" | sha256sum --check --status; then
    printf '  Already installed: Herdr %s\n' "$tag"
    exit 0
fi

mkdir -p -- "${destination%/*}"
work_dir=$(mktemp -d -- "${destination%/*}/.herdr.XXXXXXXX")
trap 'rm -r -- "$work_dir"' EXIT
download_verified "https://github.com/herdrdev/herdr/releases/download/$tag/$asset" \
    "$digest" "$work_dir/herdr"
chmod 0755 -- "$work_dir/herdr"
mv -fT -- "$work_dir/herdr" "$destination"
printf '  Installed Herdr %s at %s\n' "$tag" "$destination"
