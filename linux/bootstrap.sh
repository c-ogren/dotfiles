#!/usr/bin/env bash
# Set up a machine from this repo: install its packages, then link the configs.
#
#   linux/bootstrap.sh laptop            # packages/common.txt + packages/laptop.txt
#   linux/bootstrap.sh desktop           # packages/common.txt + packages/desktop.txt
#   linux/bootstrap.sh --dry-run laptop  # change nothing; show what's missing,
#                                      # what's installed but unlisted, and
#                                      # what stow would do
#
# Safe to re-run: installs use --needed and stow restows. Changes under /etc
# (README › System setup) are not done here.
set -euo pipefail

die()  { printf 'bootstrap: %s\n' "$*" >&2; exit 1; }
warn() { printf 'bootstrap: warning: %s\n' "$*" >&2; }
step() { printf '\n==> %s\n' "$*"; }

dry_run=0
if [[ ${1:-} == -n || ${1:-} == --dry-run ]]; then dry_run=1; shift; fi
role=${1:-}
[[ $role == laptop || $role == desktop ]] || die "usage: $0 [--dry-run] laptop|desktop"
[[ $EUID -ne 0 ]] || die "run as your user; it calls sudo itself"

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)   # <repo>/linux
dotfiles=$(dirname -- "$here")                                # <repo>
lists=("$here/packages/common.txt" "$here/packages/$role.txt")

# --------------------------------------------------------------- packages

# One name per line, '#' starts a comment, "repo/name" = third-party repo.
mapfile -t wanted < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "${lists[@]}" | LC_ALL=C sort -u)
names=("${wanted[@]##*/}")   # without any repo/ prefix

# Repos have to be set up by hand before anything is installed.
repos=$(pacman-conf --repo-list)
for entry in "${wanted[@]}"; do
	[[ $entry == */* ]] || continue
	grep -qx -- "${entry%%/*}" <<<"$repos" ||
		die "$entry needs the [${entry%%/*}] repo in /etc/pacman.conf (README › System setup)"
done
if printf '%s\n' "${names[@]}" | grep -q '^lib32-' && ! grep -qx multilib <<<"$repos"; then
	die "lib32-* packages need [multilib]: uncomment it in /etc/pacman.conf"
fi

if ((!dry_run)); then
	step "Updating the system"
	sudo pacman -Syu
fi

# Anything not in an official/configured repo is built from the AUR.
declare -A in_repo=()
while read -r pkg; do in_repo[$pkg]=1; done < <(pacman -Slq)
repo_pkgs=() aur_pkgs=()
for entry in "${wanted[@]}"; do
	if [[ $entry == */* || -n ${in_repo[$entry]:-} ]]; then
		repo_pkgs+=("$entry")
	else
		aur_pkgs+=("$entry")
	fi
done

if ((dry_run)); then
	step "${#repo_pkgs[@]} repo + ${#aur_pkgs[@]} AUR packages listed for $role"
	printf 'AUR: %s\n' "${aur_pkgs[*]}"
	step "Listed but not installed"
	pacman -T "${names[@]}" || true
	step "Installed explicitly but not in common.txt or $role.txt"
	comm -23 <(pacman -Qqe | LC_ALL=C sort) <(printf '%s\n' "${names[@]}" | LC_ALL=C sort)
else
	step "Installing ${#repo_pkgs[@]} repo packages"
	sudo pacman -S --needed "${repo_pkgs[@]}"

	if ((${#aur_pkgs[@]})); then
		if ! command -v yay >/dev/null; then
			step "Building yay from the AUR"
			build=$(mktemp -d)
			trap 'rm -rf "$build"' EXIT
			git clone --depth 1 https://aur.archlinux.org/yay.git "$build/yay"
			(cd "$build/yay" && makepkg -si --needed)
		fi
		step "Installing ${#aur_pkgs[@]} AUR packages"
		# One broken AUR build shouldn't stop the configs from being linked;
		# the check at the end lists whatever is still missing.
		yay -S --needed "${aur_pkgs[@]}" || warn "some AUR packages failed (see above); continuing"
	fi
fi

# ---------------------------------------------------------------- configs

# Stow packages come from two directories: common/ (shared with macOS and
# Windows) and linux/. Every directory in them is a package except, in linux/:
#   packages  the lists above
#   firefox   its profile directory is named per install; linked further down
common_pkgs=() linux_pkgs=()
for dir in "$dotfiles"/common/*/; do common_pkgs+=("$(basename "$dir")"); done
for dir in "$here"/*/; do
	pkg=$(basename "$dir")
	[[ $pkg == packages || $pkg == firefox ]] || linux_pkgs+=("$pkg")
done
stow_count=$((${#common_pkgs[@]} + ${#linux_pkgs[@]}))

# Files the move to common/ + linux/ left behind: git only moves tracked
# files, so ignored app state (logins, history, generated shaders) stays in
# the old <repo>/<pkg>/ folders, and the old links into them keep working.
# Move it into the package's new folder (never overwriting), into whichever
# of common/<pkg> and linux/<pkg> already has its directory, and drop the
# emptied old folders, so the link cleanup below sees those links as broken.
find_leftovers() {
	leftovers=()
	local dir pkg
	for dir in "$dotfiles"/*/; do
		pkg=$(basename "$dir")
		case $pkg in common | linux | macos | windows) continue ;; esac
		[[ -d $dotfiles/common/$pkg || -d $here/$pkg ]] || continue
		[[ -z $(git -C "$dotfiles" ls-files -- "$pkg") ]] || continue
		leftovers+=("$pkg")
	done
}
migrate_leftovers() {
	local pkg file rel dest cand
	for pkg in "${leftovers[@]}"; do
		while IFS= read -r -d '' file; do
			rel=${file#"$dotfiles/$pkg/"}
			dest=
			for cand in "$dotfiles/common/$pkg" "$here/$pkg"; do
				[[ -d $cand ]] || continue
				[[ -n $dest ]] || dest=$cand
				if [[ -d $cand/$(dirname -- "$rel") ]]; then dest=$cand; break; fi
			done
			if [[ -e $dest/$rel || -L $dest/$rel ]]; then
				warn "not moved, $dest/$rel already exists: $file"
				continue
			fi
			mkdir -p -- "$dest/$(dirname -- "$rel")"
			mv -- "$file" "$dest/$rel"
		done < <(find "$dotfiles/$pkg" \( -type f -o -type l \) -print0)
		find "$dotfiles/$pkg" -depth -type d -empty -delete
		if [[ -e $dotfiles/$pkg ]]; then warn "$dotfiles/$pkg isn't empty (see above, or a socket); check it by hand"; fi
	done
}
find_leftovers
if ((${#leftovers[@]} && !dry_run)); then
	step "Moving files left in the old layout: ${leftovers[*]}"
	migrate_leftovers
fi

# Links made before the move to common/ + linux/ point at <repo>/<pkg>/...,
# which no longer exists. Stow won't replace links it doesn't own, so clear
# those first. Only broken links that point into this repo are touched.
# Depth 5 reaches Firefox's links in ~/.config/mozilla/firefox/<profile>/.
mapfile -t stale < <(find "$HOME" -maxdepth 5 -xtype l -lname "*${dotfiles##*/}/*" 2>/dev/null)

if ((dry_run)); then
	if ((${#leftovers[@]})); then
		step "Files left in the old layout (moved on a real run; links into them are then replaced)"
		for pkg in "${leftovers[@]}"; do
			printf '%s: %s files\n' "$pkg" "$(find "$dotfiles/$pkg" \( -type f -o -type l \) | wc -l)"
		done
	fi
	step "Broken links into the repo (removed on a real run)"
	((${#stale[@]})) && printf '%s\n' "${stale[@]}"
	step "Links stow would add (simulated; nothing listed = all in place)"
	{
		stow --dir="$dotfiles/common" --target="$HOME" --simulate --verbose=1 "${common_pkgs[@]}"
		stow --dir="$here" --target="$HOME" --simulate --verbose=1 "${linux_pkgs[@]}"
	} 2>&1 | grep -v '^WARNING: in simulation mode' || true
	exit 0
fi

if ((${#stale[@]})); then
	step "Removing ${#stale[@]} broken links into the repo"
	printf '%s\n' "${stale[@]}"
	rm -- "${stale[@]}"
fi

step "Linking $stow_count packages with stow"
# Directories other programs also write into. Stow replaces a directory that
# doesn't exist yet with one symlink into the repo ("folding"), so without
# these every app's files under e.g. ~/.local/share would end up in git.
# ~/wallpaper: downloaded (animated) wallpapers stay out of git; only the
# static wallpaper.png is linked in from the wallpaper package.
mkdir -p ~/.config ~/.local/bin ~/.local/share ~/.claude ~/wallpaper
stow --dir="$dotfiles/common" --target="$HOME" --restow "${common_pkgs[@]}"
stow --dir="$here" --target="$HOME" --restow "${linux_pkgs[@]}"

# Firefox: link user.js and chrome/ into the existing default-release profile.
# Firefox has to have run once so that the profile exists.
shopt -s nullglob
ff_src=("$here"/firefox/.config/mozilla/firefox/*/)
ff_profiles=(~/.config/mozilla/firefox/*.default-release ~/.mozilla/firefox/*.default-release)
shopt -u nullglob
ff_status="not linked"
if ((${#ff_src[@]} != 1)); then
	warn "firefox: expected one profile directory in the repo, found ${#ff_src[@]}"
elif ((${#ff_profiles[@]} != 1)); then
	warn "firefox: found ${#ff_profiles[@]} *.default-release profiles; start Firefox once, then rerun"
else
	ff_status="linked into ${ff_profiles[0]}"
	for name in user.js chrome; do
		src=${ff_src[0]%/}/$name target=${ff_profiles[0]}/$name
		[[ $(readlink -f "$target") == "$(readlink -f "$src")" ]] && continue
		if [[ -e $target || -L $target ]]; then
			warn "firefox: $target already exists, leaving it alone"
			ff_status="not linked"
			continue
		fi
		ln -sr "$src" "$target"
	done
fi

bat cache --build >/dev/null   # registers the custom bat/delta theme

# ----------------------------------------------------------------- verify

step "Checking"
failed=0

if missing=$(pacman -T "${names[@]}"); then
	echo "✓ all ${#names[@]} listed packages installed"
else
	printf '✗ not installed:\n%s\n' "$missing"
	failed=1
fi

# Every tracked file in a stowed package must resolve to the repo copy.
bad=0
while read -r file; do       # e.g. common/nvim/.config/nvim/init.lua
	rel=${file#*/}             # nvim/.config/nvim/init.lua
	rel=${rel#*/}              # .config/nvim/init.lua
	[[ $(readlink -f "$HOME/$rel") == "$(readlink -f "$dotfiles/$file")" ]] && continue
	printf '✗ not linked: ~/%s\n' "$rel"
	bad=1
done < <(git -C "$dotfiles" ls-files -- "${common_pkgs[@]/#/common/}" "${linux_pkgs[@]/#/linux/}")
if ((bad)); then failed=1; else echo "✓ all $stow_count stow packages linked"; fi

for name in user.js chrome; do
	[[ $ff_status == linked* && $(readlink -f "${ff_profiles[0]}/$name") == "$(readlink -f "${ff_src[0]%/}/$name")" ]] ||
		ff_status="not linked"
done
if [[ $ff_status == linked* ]]; then echo "✓ firefox $ff_status"; else echo "– firefox $ff_status"; fi

echo
echo "Not done here: README › System setup (/etc changes, services)."
exit "$failed"
