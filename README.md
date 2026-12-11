# dotfiles

Personal dotfiles for an Arch Linux + Hyprland (Wayland) desktop and laptop, a
Windows PC, and (eventually) a Mac. Everything is themed around a GitHub Dark
look, tuned to be **deutan (red–green colour-blind) friendly**.

## Layout

```
common/    every OS     nvim starship git bat glow lazygit mise fastfetch claude
linux/     Arch         hypr waybar rofi foot ghostty zsh tmux zellij ...
                        + bootstrap.sh, packages/ (Arch package lists)
macos/     skeleton     git + install.sh
windows/   Windows PC   powershell gitbash git claude + install.ps1
```

Inside `common/`, `linux/` and `macos/`, every directory is a
[GNU Stow](https://www.gnu.org/software/stow/) package whose contents mirror
`$HOME`:

```
common/nvim/.config/nvim/init.lua   ->  ~/.config/nvim/init.lua
linux/zsh/.zshrc                    ->  ~/.zshrc
```

Windows keeps config in `%APPDATA%`, `%LOCALAPPDATA%` and `Documents` rather
than `~/.config`, so `windows/install.ps1` links each file from an explicit
table instead of using Stow. It links the `common/` packages Windows uses plus
everything in `windows/`.

**Where a config goes:** `common/` if the same file works on every OS, the
OS folder otherwise. When only part of a config is shared, the shared part
lives in `common/` and each OS includes it. Git does this:
`common/git/.config/git/common.gitconfig` holds identity, delta and merge
settings, and `linux/git/.gitconfig`, `macos/git/.gitconfig` and
`windows/git/.gitconfig` include it and add their own pager and credential
helper. OS checks that are small enough stay inline (`has("win32")` in
`common/nvim`).

| OS | Area | Packages |
|---|---|---|
| all | Editor | `nvim` (single `init.lua`, lazy.nvim, pinned via `lazy-lock.json`; keymap cheat sheet in `cheatsheet.html`, also at https://c-ogren.github.io/dotfiles/) |
| all | Shell / dev tools | `starship`, `git` (+ git-delta), `bat`, `glow`, `lazygit`, `mise`, `fastfetch`, `claude` (Claude Code theme) |
| Linux | Desktop | `hypr` (Hyprland Lua config + hyprlock + hypridle; `modules/machine/laptop.lua` or `desktop.lua` loaded depending on whether the firmware reports a laptop chassis (or there's a battery), with eye candy on the desktop only), `waybar`, `rofi`, `udiskie`, `firefox` (`user.js`: Nerd Font everywhere), `wallpaper` (static `~/wallpaper/wallpaper.png`: the laptop's wallpaper, the desktop's fallback) |
| Linux | Terminal / shell | `foot` in server mode (laptop), `ghostty` (desktop), `zsh`, `tmux`, `zellij` |
| Linux | Dev tools | `git` (pager, gh credentials), `claude` (`CLAUDE.md`), `lazydocker`, `posting` |
| Linux | Session env | `environment` (systemd `environment.d`: `EDITOR`, `PATH`) |
| Linux | Scripts | `scripts` (`~/.local/bin`: `grim-video.sh` screen recorder) |
| Linux | TUIs | `yazi`, `bottom`, `btop`, `cava`, `ncspot`, `cliamp`, `peaclock` |
| Windows | Shells | `powershell` (PowerShell 7 profile), `gitbash` (`.bashrc`, `.bash_profile`, colored prompt) |
| Windows | Dev tools | `git` (delta, fsmonitor, Windows OpenSSH, Git Credential Manager), `claude` (`CLAUDE.md`) |

## Install

The repo is expected at `~/dotfiles` on every OS.

### Linux (Arch)

Do the "Every machine" part of [Linux system setup](#linux-system-setup-outside-stow)
first (multilib, `!debug`, the tui-tools repo), then:

```sh
cd ~/dotfiles
linux/bootstrap.sh --dry-run desktop   # preview; changes nothing
linux/bootstrap.sh desktop             # or: laptop
```

It installs `linux/packages/common.txt` plus `linux/packages/<laptop|desktop>.txt`
(official-repo packages with pacman, the rest from the AUR with yay, building
yay first if needed), links every Stow package in `common/` and `linux/`, runs
`bat cache --build`, then checks that every listed package is installed and
every tracked file is linked, and exits non-zero if not. Safe to re-run.

- **Coming from the old one-level layout** (`~/dotfiles/<pkg>/`): links made
  then point at paths that no longer exist. `bootstrap.sh` removes broken
  links into the repo before stowing (`--dry-run` lists them), so just pull
  and re-run it.
- Before stowing it creates `~/.config`, `~/.local/bin`, `~/.local/share`,
  `~/.claude` and `~/wallpaper` as real directories. On a fresh home Stow would otherwise turn
  them into symlinks into this repo, and everything apps write there would
  land in git.
- **Firefox** is not stowed: the profile directory name is different on every
  install. Start Firefox once, then rerun the script. It links `user.js` and
  `chrome/` into the `*.default-release` profile.

**Keeping the lists current:** `linux/bootstrap.sh --dry-run laptop` on an
existing machine lists packages that are explicitly installed but in no list,
and listed packages that aren't installed. Hardware-specific packages go in
`laptop.txt` / `desktop.txt`, everything else in `common.txt`.

#### Individual packages

```sh
cd ~/dotfiles
stow -d common -t ~ nvim starship    # link shared packages
stow -d linux -t ~ zsh hypr waybar   # link Linux packages
stow -d linux -t ~ -D wofi           # unlink a package before deleting it
bat cache --build                    # register the custom bat theme (bat + delta use it)
```

Note: Stow "folds" directories, so e.g. `~/.config/nvim` is a single symlink
into this repo. Anything an app writes into its config dir lands in the repo —
runtime state is kept out of git via `.gitignore` (ncspot `userstate.cbor`,
peaclock history, cava's regenerated shaders, gitk's UI state, cliamp's
history/resume/socket).

### Windows

Needs Developer Mode (Settings › System › For developers) for file symlinks,
and Git. Then, in PowerShell 7:

```powershell
git clone https://github.com/c-ogren/dotfiles.git ~/dotfiles
~/dotfiles/windows/install.ps1 -DryRun   # preview; changes nothing
~/dotfiles/windows/install.ps1
```

It links every entry in its table (folders as junctions, files as symlinks),
moves any real file already in the way to `<name>.pre-dotfiles`, runs
`bat cache --build`, then reads every link back and exits non-zero if one is
wrong. Safe to re-run.

Tools the configs expect (winget unless noted): Git, PowerShell 7, Neovim,
starship, eza, bat, git-delta, ripgrep, fzf, zoxide, fd (scoop), lazygit,
glow, fastfetch, mise (node, pnpm, prettier, typescript via
`common/mise`), LLVM/clang (scoop), rustup, and the PSFzf module
(`Install-Module PSFzf`). Windows Terminal uses JetBrainsMonoNL Nerd Font and
the "GitHub Dark Deutan" scheme.

**Git Bash prompt** (`windows/gitbash/.config/gitbash/prompt.sh`): pure bash
in the GitHub Dark Dimmed palette, no programs started per prompt.

```sh
prompt-style                 # list styles with a live preview of each
prompt-style powerline       # dimmed | powerline | classic | minimal | starship
prompt-toggle time           # also: host, dirty (runs git), newline
prompt-depth 2               # path components shown (0 = whole path)
prompt-reset
```

Choices are saved in `~/.local/state/gitbash/prompt`. To recolor, set
`PROMPT_COLOR_*` (`"r;g;b"`) in `.bashrc` before `prompt.sh` is sourced.

### macOS

Skeleton only; see `macos/README.md`. `macos/install.sh` stows `common/` and
`macos/` (`brew install stow` first).
### Linux system setup (outside Stow)

Changes under `/etc` that Stow doesn't manage; redo them on a fresh install.

**Every machine, before `linux/bootstrap.sh`:**

- `[multilib]` uncommented in `/etc/pacman.conf` (the `lib32-*` NVIDIA packages).
- `!debug` in `OPTIONS` in `/etc/makepkg.conf`, so AUR builds (yay included)
  don't produce `-debug` packages.
- The **tui-tools** repo (for `tui-tools-all`) appended to `/etc/pacman.conf`:
  ```
  [tui-tools]
  Server = https://pkgs.tui.tools/arch/$arch
  ```
  and its signing key trusted. `linux/packages/tui-tools.asc` is the public key
  exported from the laptop's pacman keyring:
  ```sh
  sudo pacman-key --add linux/packages/tui-tools.asc
  sudo pacman-key --lsign-key 767CFB337B01F32FFC073F3F389120B277E4FB44
  ```

**Laptop (XPS 15 9560):**

```sh
sudo envycontrol -s integrated   # NVIDIA dGPU off (Intel iGPU only); reboot after
```

This blacklists the NVIDIA driver and removes the card from the PCI bus, so the
`nvrun` alias in `.zshrc` does nothing until `envycontrol -s hybrid`.

Also on the laptop:

- **Battery charge limit 75–80%** (battery is at ~56% of design capacity and
  mostly on AC). `/etc/udev/rules.d/90-battery-charge-limit.rules`:
  ```
  ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", ATTR{charge_control_end_threshold}="80", ATTR{charge_control_start_threshold}="75", ATTR{charge_types}="Custom"
  ```
  Dell firmware ignores the thresholds unless `charge_types` is `Custom`.
- **Mask NVMe correctable RxErr.** The 970 EVO Plus logs thousands of
  correctable PCIe receiver errors per boot (latest SSD firmware and BIOS
  already installed). `/etc/udev/rules.d/90-nvme-mask-rxerr.rules` masks only
  that bit; other AER reporting stays on:
  ```
  ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:04:00.0", RUN+="/usr/bin/setpci -s 04:00.0 ECAP_AER+0x14.L=0x00000001:0x00000001"
  ```
- **`/boot` root-only:** `fmask=0077,dmask=0077` on its `/etc/fstab` line.
- **systemd-boot** `timeout 0` in `/boot/loader/loader.conf` (hold Space for the menu).
- `powerprofilesctl set balanced`; `systemctl enable --now paccache.timer`.
- Not installed: `tlp` (conflicts with power-profiles-daemon), `dunst` (swaync
  owns notifications).

## Dependencies

Not exhaustive, but what the configs call out to:

- **Shell:** zsh, zsh-autosuggestions, zsh-syntax-highlighting, starship,
  fzf, zoxide, eza, bat, git-delta, ripgrep, jq, keychain, mise, gh, ufw
- **Desktop:** hyprland, hyprlock, hypridle, waybar, rofi, swaybg, swaync, udiskie, pamixer,
  brightnessctl, grim, slurp, wf-recorder, libnotify, wl-clipboard, pavucontrol, Bibata-Modern-Ice
  cursor, Papirus-Dark icons, JetBrainsMono Nerd Font
- **Apps:** ghostty (desktop), foot (laptop), neovim (0.11+), tmux, zellij, yazi, imv, zathura, btm,
  cava, ncspot, cliamp, lazygit, lazydocker, posting, fastfetch, peaclock, glow
- **Neovim tooling:** node/pnpm/prettier/typescript/typescript-language-server
  via `mise`, clangd, clang-format, rustup (rust-analyzer, rustfmt, clippy),
  stylua, eslint (per project), chromium (strudel.nvim)

## Palette

Two closely related GitHub palettes are in use. Both follow the same deutan
rules below.

### Deutan rules

- Never distinguish things by **red vs green alone**. Use blue vs
  yellow/orange, and add a shape or symbol where possible.
- **Blue** = primary / active / added. **Yellow–gold** = warning / changed /
  attention. **Salmon** = error / deleted. **Cyan** = secondary accent.
- Diffs and git signs: add = blue `+`, change = yellow `~`, delete = salmon `_`.
- foot and Ghostty remap ANSI green (`color2`) to blue, so terminal programs follow
  the same rule automatically.

### GitHub Dark

Used by: foot, ghostty, nvim, rofi, cava, ncspot, zellij, fastfetch, peaclock,
Hyprland borders, eza, bat and git-delta (`common/bat/.config/bat/themes/github-dark-deutan.tmTheme`),
posting, glow (`common/glow/.config/glow/github-dark-deutan.json`, selected via `$GLOW_STYLE`),
Claude Code (`common/claude/.claude/themes/github-dark-colorblind.json`, selected via `/theme`),
btop (`linux/btop/.config/btop/themes/github-dark-colorblind.theme`),
cliamp (`linux/cliamp/.config/cliamp/themes/github-dark-colorblind.toml`; its "green" slot is cyan).

| Role | Hex |
|---|---|
| Background | `#0d1117` |
| Surface | `#161b22` |
| Overlay / cursorline | `#21262d` |
| Selection | `#30363d` |
| Muted / bright black | `#484f58` |
| Comment / line numbers | `#6e7681` / `#768390` |
| Foreground | `#c9d1d9` |
| Blue (primary) | `#58a6ff` |
| Blue deep | `#1f6feb` |
| Blue light | `#79c0ff` |
| Cyan | `#39c5cf` |
| Sky | `#56b4e9` |
| Pale cyan (hint, ANSI bright cyan) | `#b7fcfe` |
| Cream (ANSI magenta) | `#f6fec1` |
| Yellow | `#d29922` |
| Yellow bright | `#e3b341` |
| Salmon (error) | `#ff7b72` |
| Red (ANSI red) | `#e5534b` |
| Salmon light | `#ffa198` |
| Purple | `#bc8cff` |
| Purple light | `#d2a8ff` |
| Pink (ANSI bright magenta) | `#db61a2` |

### GitHub Dark Dimmed

Used by: tmux, starship, lazygit, lazydocker, bottom, waybar, zsh syntax
highlighting, PowerShell (PSReadLine colors), Git Bash prompt (`PROMPT_COLOR_*`
in `windows/gitbash/.config/gitbash/prompt.sh`).
(tmux and waybar still use `#0d1117` as their background.)

| Role | Hex |
|---|---|
| Background | `#22272E` |
| Surface | `#2D333B` |
| Selection | `#373E47` |
| Border | `#444C56` |
| Muted | `#545D68` |
| Comment | `#768390` |
| Foreground | `#ADBAC7` |
| Foreground bright | `#CDD9E5` |
| Blue (primary) | `#539BF5` |
| Cyan | `#56D4DD` |
| Gold | `#C69026` |
| Gold bright | `#DAAA3F` |
| Green (success, always paired with a symbol) | `#57AB5A` |
| Red (error) | `#E5534B` |
| Purple | `#986EE2` |

## TODO

**Zellij** — not maintained; tmux is the multiplexer in use. Candidate for removal.
- [ ] Plugins referenced in `config.kdl` don't exist (`~/.config/zellij/plugins/`):
      zellij-autolock, zellij_forgot, monocle, room, zellij-sessionizer.
- [ ] Ctrl-key modes steal keys from nvim and zsh (Ctrl+h/n/p/s/t/o/b).
- [ ] Hardcoded `/home/curt` paths and ~570 lines of commented-out defaults.
- [x] Decide between tmux and zellij → tmux.

**Shell**
- [x] `.zshrc` runs `compinit` (dump cached in `~/.cache/zsh/`), with menu-select
      and case-insensitive completion.
- [x] Plugin `source` lines are guarded; arrow/Home/End/Delete keys bound via
      both raw sequences and `$terminfo`.
- [x] `HIST_IGNORE_SPACE` set; `gnew` commits staged changes, or tracked
      changes only (`git add -u`) — never untracked files.
- [x] GUI-launched apps get `EDITOR` and mise's shims on `PATH` via the
      `environment` package (`~/.config/environment.d/envvars.conf`).

**Hyprland / desktop**
- [x] Screen recorder lives in the `scripts` package as `grim-video.sh`.
- [x] hyprlock re-themed to GitHub Dark; shares `~/wallpaper/wallpaper.png` with swaybg.
- [x] `dbus-update-activation-environment --systemd --all` runs before waybar/swaync.
- [x] Removed unused `fileManager`; wallpaper path is a single variable.
- [x] hypridle: lock at 10 min, DPMS off at 10.5; on battery also dim at 7.5
      and suspend at 30 (skipped on AC so music keeps playing).
- [x] Waybar temperature reads coretemp by stable device path; unused
      `workspaces.format-icons` removed.

**Neovim**
- [x] Gitsigns hunk maps moved from `<leader>h*` to `<leader>g*`, so
      `<leader>h` (window left) no longer waits on a timeout.
- [x] flash.nvim's `S` is normal/operator-pending only; nvim-surround owns visual `S`.
- [x] Removed disabled Copilot / CopilotChat specs and the commented keymaps block.

**Misc**
- [x] tmux status: battery found via `BAT*`; CPU sampled over 0.5 s (`top -bn2`)
      instead of the since-boot average.
- [x] `gitk` state untracked and gitignored.
- [x] Unused cava `themes/` removed.
- [x] lazydocker uses Dimmed palette hex colours.
- [x] Starship prompt: blue `❯` on success, red `✗` on error.
- [ ] Unify on one palette (Dark vs Dimmed).

## Potential adds

Ideas not set up yet. Anything added should follow the deutan rules above.

**Untracked configs for tools already in use**
- [ ] swaync: `config.json` + `style.css` in the GitHub Dark palette.
- [ ] zathura (`recolor` mode) and imv.
- [ ] fzf: `FZF_DEFAULT_OPTS` colours in `.zshrc`.
- [ ] zk: `config.toml` and note templates.

**CLI / dev**
- [ ] atuin: SQLite shell history search (replaces Ctrl-R), optional sync.
- [ ] fd: faster `find`; picked up by yazi, fzf and telescope.
- [ ] direnv: per-project env vars (or mise's env support).
- [ ] gh-dash: TUI dashboard for PRs / issues.
- [ ] k9s: Kubernetes TUI.
- [ ] tealdeer (`tldr`): example-based man pages.

**Desktop (Wayland)**
- [ ] hyprpaper or swww: replace swaybg (swww animates transitions).
- [ ] hyprpicker: colour picker.
- [ ] cliphist: clipboard history with a rofi picker.
- [ ] wlogout: themed power menu to match hyprlock.
- [ ] satty or swappy: annotate screenshots after grim/slurp.
- [ ] hyprsunset: blue-light filter.

**TUI apps**
- [ ] aerc or neomutt: email.
- [ ] newsboat: RSS.
- [ ] calcurse: calendar / todos.
- [ ] bluetui, impala (or `nmtui`): Bluetooth / Wi-Fi, launched from waybar clicks.
- [ ] wiremix: TUI audio mixer (could replace pavucontrol).
- [ ] mpv: `mpv.conf` with Wayland + hardware decoding.
- [x] glow: markdown rendering in the terminal.
- [ ] dust, duf: readable `du` / `df`.

**Repo**
- [x] Bootstrap script: `linux/bootstrap.sh` installs `linux/packages/*.txt` (pacman + yay),
      then stows.
- [ ] Pre-commit check for secrets / runtime state (Stow folding lets apps
      write straight into the repo).
