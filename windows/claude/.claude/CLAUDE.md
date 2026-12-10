# Windows PC

## Shell environment

- Shells: PowerShell 7 (Windows Terminal) and Git Bash. In Git Bash,
  `ssh`/`ssh-add`/`scp` are aliased to Windows OpenSSH (shared ssh-agent).
- Projects live in `D:\dev` (`~/dev` links there). Dotfiles: `~/dotfiles`
  (`common/` shared, `windows/` for this PC; `windows/install.ps1` links them).
  Git Bash prompt: `windows/gitbash/.config/gitbash/prompt.sh`.
- Node, pnpm, prettier and TypeScript come from mise shims
  (`%LOCALAPPDATA%\mise\shims`), not nvm.

## Python

- I develop in Rust and JS/TS only. Python is installed but deliberately
  NOT on PATH; only Claude uses it.
- Run Python with the launcher: `py -3.13 script.py` (`C:\Windows\py.exe`).
  Bare `python` is the Microsoft Store stub and won't work.
- Never add Python to PATH, mise, or shell profiles, and don't suggest
  Python tooling for my projects.
