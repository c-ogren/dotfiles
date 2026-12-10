# Git Bash login shell (Windows Terminal starts `bash --login`).
# Linked to ~/.bash_profile by windows/install.ps1. Everything lives in
# ~/.bashrc; don't set PS1 here, it would override the prompt.
[[ -f ~/.profile ]] && . ~/.profile
[[ -f ~/.bashrc ]] && . ~/.bashrc
