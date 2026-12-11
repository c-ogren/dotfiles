# dotfiles

Dotfiles for an Arch + Hyprland desktop/laptop, a Windows PC, and a Mac (see
`README.md`).

## Layout

- `common/`: configs used on every OS. `linux/`, `macos/`, `windows/`: one OS
  each. Inside `common/`, `linux/`, `macos/`, every directory is a GNU Stow
  package mirroring `$HOME`; `windows/install.ps1` links from an explicit table.
- A config goes in `common/` only if the same file works on every OS. Keep
  OS-specific parts in the OS folder (git: `common.gitconfig` is included by
  each OS's `.gitconfig`), or inline behind a check (`has("win32")` in nvim).
- Moving or adding a package: update `windows/install.ps1`'s table if Windows
  uses it; `linux/bootstrap.sh` and `macos/install.sh` pick up new folders.
- Shell files must stay LF (`.gitattributes`); Git Bash fails on CRLF.

## Hyprland

- Hyprland 0.57 with the Lua config: `linux/hypr/.config/hypr/hyprland.lua`
  plus `modules/`. `hyprctl keyword` may not work with it, so edit the Lua
  files, run `hyprctl reload`, then check `hyprctl configerrors`.
- Use the documented Lua field names (e.g. `border_color` in window rules,
  `active_border` in appearance). Check how the existing module files name
  things before adding keys.
- After visual changes (waybar, colors, fonts, lock screen), take a screenshot
  with `grim` and look at it, or say plainly that it wasn't visually checked.

## Neovim

- `common/nvim/.config/nvim/cheatsheet.html` lists every keymap, with the
  user's IntelliJ habits at the top. When a keymap is added, changed or
  removed (in `init.lua`, a plugin's `keys`, or a new plugin's defaults),
  update the `HABITS` / `SECTIONS` data in that file in the same change.
  Its colours follow the README's deutan rules.
- Pushing a change to it to `main` publishes it at
  https://c-ogren.github.io/dotfiles/ (`.github/workflows/cheatsheet.yml`).
  It's public: keep personal details out of it.
