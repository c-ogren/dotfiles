# Git Bash (Windows). Linked to ~/.bashrc by windows/install.ps1.
# The prompt lives in ~/.config/gitbash/prompt.sh (run `prompt-style`).

[[ $- == *i* ]] || return # interactive shells only

# Readline needs a UTF-8 locale to measure the prompt's glyphs.
export LANG=${LANG:-en_US.UTF-8}
export EDITOR=nvim VISUAL=nvim
export GLOW_STYLE="$HOME/.config/glow/github-dark-deutan.json"

# eza colors, deutan-friendly (same as .zshrc and the PowerShell profile).
export EZA_COLORS='di=38;2;88;166;255:ln=38;2;57;197;207:ex=38;2;87;171;90:'\
'ur=38;2;201;209;217:uw=38;2;210;153;34:ux=38;2;88;166;255:'\
'gr=38;2;118;131;144:gw=38;2;210;153;34:gx=38;2;88;166;255:'\
'tr=38;2;118;131;144:tw=38;2;210;153;34:tx=38;2;88;166;255:'\
'uu=38;2;201;209;217:gu=38;2;118;131;144:da=38;2;118;131;144:'\
'sn=38;2;210;153;34:sb=38;2;201;209;217:xx=38;2;255;123;114'

# ------------------------------------------------------------------ history
HISTCONTROL=ignoreboth:erasedups # leading space = not saved, like zsh
HISTSIZE=10000
HISTFILESIZE=10000
shopt -s histappend

# --------------------------------------------------------------------- ssh
# Windows OpenSSH instead of Git's bundled ssh: only it can talk to the
# Windows ssh-agent service, which starts at boot and keeps added keys
# across reboots (add them once with ssh-add).
_winssh=/c/Windows/System32/OpenSSH
if [[ -x $_winssh/ssh.exe ]]; then
	alias ssh="$_winssh/ssh.exe"
	alias ssh-add="$_winssh/ssh-add.exe"
	alias scp="$_winssh/scp.exe"
	alias sftp="$_winssh/sftp.exe"
fi
unset _winssh

# ------------------------------------------------------------------ aliases
# Same names as .zshrc and the PowerShell profile.
if command -v eza >/dev/null; then
	alias ls='eza --icons=auto'
	alias ll='eza -la --icons=auto'
	alias la='eza -a --icons=auto'
	alias lt='eza --tree --level=2 --icons=auto'
fi
alias c='bat'
alias rgrep='rg --smart-case --hyperlink-format=default'
alias md='mkdir -p'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'

# ------------------------------------------------------------------- prompt
# To recolor, set PROMPT_COLOR_* ("r;g;b") here, before the source line.
[[ -r ~/.config/gitbash/prompt.sh ]] && . ~/.config/gitbash/prompt.sh
