# macOS

Skeleton. Nothing here has been run on a Mac yet.

- `install.sh` links every package in `../common/` and in this folder into
  `$HOME` with GNU Stow (`brew install stow`).
- `git/.gitconfig` is the one package so far: it includes the shared
  `common/git/.config/git/common.gitconfig` (identity, delta, zdiff3). Add Mac
  settings (pager, `credential.helper = osxkeychain`) below the include.

To add a Mac-only config, make a folder that mirrors `$HOME`, e.g.
`macos/zsh/.zshrc` or `macos/ghostty/.config/ghostty/config`, then re-run
`install.sh`. Configs that turn out to be the same on Linux and Mac can move
to `common/` instead (`git mv linux/<pkg> common/<pkg>`).
