#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
export XDG_CONFIG_HOME="$temp/config with spaces"
target="$XDG_CONFIG_HOME/agent-nvim"
bash "$repo/install.sh" --link-only
[[ -L "$target" && "$(readlink "$target")" == "$repo/nvim" ]]
bash "$repo/install.sh" --link-only
rm "$target"
mkdir "$target"
printf 'preserve' > "$target/existing"
if bash "$repo/install.sh" --link-only; then echo "Overwrite guard failed" >&2; exit 1; fi
[[ "$(cat "$target/existing")" == preserve ]]
rm -r "$target"
ln -s "$temp/nonexistent" "$target"
if bash "$repo/install.sh" --link-only; then echo "Dangling link guard failed" >&2; exit 1; fi
echo "Installer tests passed"
