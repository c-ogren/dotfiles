#!/usr/bin/env bash
# Link common/ and macos/ into $HOME with GNU Stow (brew install stow).
#
#   macos/install.sh            # link
#   macos/install.sh --dry-run  # show what stow would do
#
# Skeleton: macos/ only has git/.gitconfig so far. Add Mac-only packages as
# directories here, mirroring $HOME (e.g. macos/zsh/.zshrc).
# Not yet run on a Mac.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)   # <repo>/macos
dotfiles=$(dirname -- "$here")
command -v stow >/dev/null || { echo "install.sh: needs stow (brew install stow)" >&2; exit 1; }

sim=()
[[ ${1:-} == -n || ${1:-} == --dry-run ]] && sim=(--simulate --verbose=1)

pkgs_in() { local d; for d in "$1"/*/; do basename "$d"; done; }
mapfile -t common_pkgs < <(pkgs_in "$dotfiles/common")
mapfile -t mac_pkgs < <(pkgs_in "$here")

# Real directories, so stow links files into them instead of turning the
# whole directory into one link into the repo (see README, "folding").
((${#sim[@]})) || mkdir -p ~/.config ~/.claude

stow --dir="$dotfiles/common" --target="$HOME" --restow "${sim[@]}" "${common_pkgs[@]}"
stow --dir="$here" --target="$HOME" --restow "${sim[@]}" "${mac_pkgs[@]}"
((${#sim[@]})) || bat cache --build >/dev/null 2>&1 || true
echo "linked: ${common_pkgs[*]} ${mac_pkgs[*]}"
