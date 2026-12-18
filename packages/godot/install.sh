#!/usr/bin/env bash
set -euo pipefail

case $(uname -m) in
    x86_64) asset_arch=x86_64 ;;
    aarch64) asset_arch=arm64 ;;
    *) printf 'No Godot build for %s.\n' "$(uname -m)" >&2; exit 1 ;;
esac

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
. "$package_dir/../../share/install.sh"

destination="$HOME/.local/lib/godot/godot"
launcher="$HOME/.local/bin/godot"
if [[ -e $launcher || -L $launcher ]] && [[ $(readlink -- "$launcher") != "$destination" ]]; then
    printf 'Review the existing file at %s before installing Godot.\n' "$launcher" >&2
    exit 1
fi

release_url=https://github.com/godotengine/godot-builds/releases
release=$(curl --fail --silent --show-error --location --proto '=https' \
    https://api.github.com/repos/godotengine/godot-builds/releases/latest)
tag=$(jq -er '.tag_name | select(test("^[0-9]+(\\.[0-9]+)+-stable$"))' <<< "$release")
binary="Godot_v${tag}_linux.$asset_arch"
digest=$(jq -er --arg asset "$binary.zip" \
    '.assets[] | select(.name == $asset) | .digest | select(type == "string" and test("^sha256:[a-f0-9]{64}$"))' \
    <<< "$release")

mkdir -p -- "${destination%/*}" "${launcher%/*}"
work_dir=$(mktemp -d -- "${destination%/*}/.install.XXXXXXXX")
trap 'rm -r -- "$work_dir"' EXIT
download_verified "$release_url/download/$tag/$binary.zip" "${digest#sha256:}" "$work_dir/godot.zip"
unzip -p "$work_dir/godot.zip" "$binary" > "$work_dir/godot"
chmod 0755 -- "$work_dir/godot"
mv -fT -- "$work_dir/godot" "$destination"
if [[ ! -L $launcher ]]; then
    ln -s -- "$destination" "$launcher"
fi
printf '  Installed Godot %s at %s\n' "$tag" "$launcher"
