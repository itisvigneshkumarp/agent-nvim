#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
target="${XDG_CONFIG_HOME:-$HOME/.config}/agent-nvim"
if [[ "${1:-}" != "" && "${1:-}" != "--link-only" ]]; then
  echo "Usage: ./install.sh [--link-only]" >&2; exit 2
fi
if [[ "${1:-}" != "--link-only" ]]; then
  for cmd in nvim git rg fzf; do
    command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 1; }
  done
  nvim --clean --headless '+lua if vim.fn.has("nvim-0.11.3") ~= 1 then vim.cmd("cquit") end' +qa \
    || { echo "Neovim >= 0.11.3 required" >&2; exit 1; }
fi
mkdir -p "$(dirname "$target")"
if [[ -L "$target" && "$(readlink "$target")" == "$repo/nvim" ]]; then
  echo "Already linked: $target"
elif [[ -e "$target" || -L "$target" ]]; then
  echo "Refusing to overwrite existing $target. Move it manually if desired." >&2
  exit 1
else
  ln -s "$repo/nvim" "$target"
  echo "Linked $target -> $repo/nvim"
fi

if [[ "${1:-}" != "--link-only" ]]; then
  if [[ -f "$repo/nvim/lazy-lock.json" ]]; then
    NVIM_APPNAME=agent-nvim nvim --headless "+Lazy! restore" +qa
  else
    NVIM_APPNAME=agent-nvim nvim --headless "+Lazy! sync" +qa
  fi
  [[ -s "$repo/nvim/lazy-lock.json" ]] || { echo "Plugin lockfile missing; run :Lazy and check errors." >&2; exit 1; }
fi
echo 'Launch: NVIM_APPNAME=agent-nvim nvim'
