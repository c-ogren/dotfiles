# Git Bash prompt: colored styles in the GitHub Dark Dimmed palette (the
# same colors as common/starship). Sourced by ~/.bashrc.
#
# Customize:
#   prompt-style             list the styles, with a live preview of each
#   prompt-style <name>      switch style (saved across sessions)
#   prompt-toggle <option>   flip an option: time host dirty newline
#   prompt-depth <n>         path components to show (0 = whole path)
#   prompt-reset             back to the defaults
#   PROMPT_COLOR_* below     recolor every native style; set them in
#                            ~/.bashrc before this file is sourced
#   ~/.config/starship.toml  the "starship" style
#
# Speed: Git Bash pays ~20-50 ms for every program it starts, so the native
# styles start none. The branch is read straight from .git/HEAD. Only the
# "dirty" option (runs git diff) and the starship style cost per prompt.

# ------------------------------------------------------------------ palette
# Truecolor "r;g;b". Deutan rules (README): never red vs green alone; blue =
# ok/primary, gold = changed, red only with the ✗ symbol.
: "${PROMPT_COLOR_FG:=173;186;199}"      # #ADBAC7 foreground
: "${PROMPT_COLOR_BRIGHT:=205;217;229}"  # #CDD9E5 bright foreground
: "${PROMPT_COLOR_MUTED:=118;131;144}"   # #768390 comments, frame
: "${PROMPT_COLOR_BG:=34;39;46}"         # #22272E background
: "${PROMPT_COLOR_BLUE:=83;155;245}"     # #539BF5 primary, success
: "${PROMPT_COLOR_CYAN:=86;212;221}"     # #56D4DD secondary
: "${PROMPT_COLOR_GOLD:=198;144;38}"     # #C69026 directory, changed
: "${PROMPT_COLOR_PURPLE:=210;168;255}"  # #D2A8FF time
: "${PROMPT_COLOR_RED:=229;83;75}"       # #E5534B error

# Glyphs as UTF-8 bytes, so they work whatever the locale. The powerline
# ones need a Nerd Font (Windows Terminal uses JetBrainsMonoNL Nerd Font).
printf -v _pg_arrow '\xe2\x9d\xaf'   # ❯
printf -v _pg_cross '\xe2\x9c\x97'   # ✗
printf -v _pg_top   '\xe2\x95\xad\xe2\x94\x80'   # ╭─
printf -v _pg_bot   '\xe2\x95\xb0\xe2\x94\x80'   # ╰─
printf -v _pg_dots  '\xe2\x80\xa6'   # …
printf -v _pg_sep   '\xee\x82\xb0'   # powerline separator
printf -v _pg_git   '\xee\x82\xa0'   # branch
printf -v _pg_user  '\xef\x80\x87'   # user
printf -v _pg_clock '\xef\x80\x97'   # clock

_prompt_styles=(dimmed powerline classic minimal starship)
_prompt_keys='PROMPT_STYLE PROMPT_TIME PROMPT_HOST PROMPT_DIRTY PROMPT_NEWLINE PROMPT_DEPTH'
_prompt_state=${XDG_STATE_HOME:-$HOME/.local/state}/gitbash/prompt

__prompt_colors() {
	local k v
	for k in FG BRIGHT MUTED BG BLUE CYAN GOLD PURPLE RED; do
		v=PROMPT_COLOR_$k
		printf -v "_pf_$k" '\\[\\e[38;2;%sm\\]' "${!v}"
		printf -v "_pb_$k" '\\[\\e[48;2;%sm\\]' "${!v}"
	done
	_p_bold='\[\e[1m\]'
	_p_reset='\[\e[0m\]'
}

# ------------------------------------------------------------ saved options
__prompt_defaults() {
	PROMPT_STYLE=dimmed PROMPT_TIME=off PROMPT_HOST=on
	PROMPT_DIRTY=off PROMPT_NEWLINE=on PROMPT_DEPTH=3
}

__prompt_load() {
	__prompt_defaults
	[[ -r $_prompt_state ]] || return 0
	local k v
	while IFS='=' read -r k v; do
		v=${v%$'\r'}
		[[ " $_prompt_keys " == *" $k "* && -n $v ]] && printf -v "$k" '%s' "$v"
	done <"$_prompt_state"
	[[ " ${_prompt_styles[*]} " == *" $PROMPT_STYLE "* ]] || PROMPT_STYLE=dimmed
	[[ $PROMPT_DEPTH =~ ^[0-9]+$ ]] || PROMPT_DEPTH=3
}

__prompt_save() {
	[[ -d ${_prompt_state%/*} ]] || mkdir -p "${_prompt_state%/*}"
	local k
	for k in $_prompt_keys; do printf '%s=%s\n' "$k" "${!k}"; done >"$_prompt_state"
}

# --------------------------------------------------------------- segments
# Sets _pp: $PWD with ~ for $HOME, cut to the last PROMPT_DEPTH components.
__prompt_path() {
	local p=$PWD cut n=0
	[[ $p == "$HOME" || $p == "$HOME"/* ]] && p="~${p#"$HOME"}"
	_pp=$p
	((PROMPT_DEPTH > 0)) || return 0
	cut=$p
	while ((n < PROMPT_DEPTH)) && [[ $cut == */* ]]; do
		cut=${cut%/*}
		((n++))
	done
	if ((n == PROMPT_DEPTH)) && [[ -n $cut && $cut != "~" ]]; then
		_pp=$_pg_dots${p#"$cut"}
	fi
}

# Sets _pg_branch (branch, or short commit when detached) and _pg_dirty,
# reading .git/HEAD directly instead of running git.
__prompt_git() {
	_pg_branch= _pg_dirty=
	local dir=$PWD gitdir= head
	while :; do
		if [[ -d $dir/.git ]]; then
			gitdir=$dir/.git
			break
		elif [[ -f $dir/.git ]]; then # worktree or submodule: "gitdir: <path>"
			read -r head <"$dir/.git"
			gitdir=${head#gitdir: }
			gitdir=${gitdir%$'\r'}
			[[ $gitdir == /* || $gitdir == [A-Za-z]:* ]] || gitdir=$dir/$gitdir
			break
		fi
		[[ -n $dir ]] || return 0
		dir=${dir%/*}
	done
	[[ -r $gitdir/HEAD ]] || return 0
	read -r head <"$gitdir/HEAD"
	head=${head%$'\r'}
	if [[ $head == 'ref: refs/heads/'* ]]; then
		_pg_branch=${head#ref: refs/heads/}
	else
		_pg_branch=${head:0:7}
	fi
	if [[ $PROMPT_DIRTY == on ]] &&
		! git -C "${dir:-/}" diff --quiet --ignore-submodules HEAD -- 2>/dev/null; then
		_pg_dirty=1
	fi
}

# ------------------------------------------------------------------ styles
# Each builds PS1. Values that change ($PWD, branch) go in as ${...}
# references, never pasted in, so a folder or branch name can't run code.

# ╭─ ceogr@Maven-Curt ~/dev/chronaris  main
# ╰─❯
__prompt_style_dimmed() {
	local s=$_pf_MUTED$_pg_top' '
	[[ $PROMPT_HOST == on ]] && s+=$_pf_CYAN'\u@\h '
	s+=$_p_bold$_pf_GOLD'${_pp}'$_p_reset
	[[ -n $_pg_branch ]] && s+=' '$_pf_BLUE$_pg_git' ${_pg_branch}'
	[[ -n $_pg_dirty ]] && s+=$_pf_GOLD' ~'
	[[ $PROMPT_TIME == on ]] && s+=' '$_pf_MUTED'\A'
	s+='\n'$_pf_MUTED$_pg_bot
	if ((_p_status)); then s+=$_pf_RED$_pg_cross; else s+=$_pf_BLUE$_pg_arrow; fi
	PS1=$s$_p_reset' '
}

# Same segments as the starship prompt, without starship.
__prompt_style_powerline() {
	local -a bg=() txt=()
	if [[ $PROMPT_HOST == on ]]; then
		bg+=(BG) txt+=("$_p_bold$_pf_BRIGHT $_pg_user "'\u'"$_pf_CYAN"'@\h ')
	fi
	bg+=(GOLD) txt+=("$_p_bold$_pf_BG"' ${_pp} ')
	if [[ -n $_pg_branch ]]; then
		bg+=(CYAN) txt+=("$_p_bold$_pf_BG $_pg_git"' ${_pg_branch}'"${_pg_dirty:+ ~} ")
	fi
	if [[ $PROMPT_TIME == on ]]; then
		bg+=(PURPLE) txt+=("$_p_bold$_pf_BG $_pg_clock "'\A ')
	fi
	local s= i b f prev=
	for i in "${!bg[@]}"; do
		b=_pb_${bg[i]}
		if [[ -n $prev ]]; then
			f=_pf_$prev
			s+=$_p_reset${!b}${!f}$_pg_sep
		fi
		s+=${!b}${txt[i]}
		prev=${bg[i]}
	done
	f=_pf_$prev
	s+=$_p_reset${!f}$_pg_sep'\n'
	if ((_p_status)); then s+=$_p_bold$_pf_RED$_pg_cross; else s+=$_p_bold$_pf_BLUE$_pg_arrow; fi
	PS1=$s$_p_reset' '
}

# Git Bash's own layout, recolored: user@host MINGW64 path (branch)
__prompt_style_classic() {
	local s=
	[[ $PROMPT_HOST == on ]] && s+=$_pf_BLUE'\u@\h '
	s+=$_pf_PURPLE'${MSYSTEM} '$_pf_GOLD'${_pp}'
	[[ -n $_pg_branch ]] && s+=$_pf_CYAN' (${_pg_branch}'"${_pg_dirty:+ *}"')'
	[[ $PROMPT_TIME == on ]] && s+=$_pf_MUTED' \A'
	s+='\n'
	if ((_p_status)); then s+=$_pf_RED'$'; else s+=$_pf_FG'$'; fi
	PS1=$s$_p_reset' '
}

# ~/dev/chronaris main ❯
__prompt_style_minimal() {
	local s=$_pf_GOLD'${_pp}'
	[[ -n $_pg_branch ]] && s+=' '$_pf_CYAN'${_pg_branch}'"${_pg_dirty:+$_pf_GOLD*}"
	[[ $PROMPT_TIME == on ]] && s+=' '$_pf_MUTED'\A'
	if ((_p_status)); then s+=' '$_pf_RED$_pg_cross; else s+=' '$_pf_BLUE$_pg_arrow; fi
	PS1=$s$_p_reset' '
}

# ------------------------------------------------------------------- hooks
__prompt_precmd() {
	_p_status=$? # first, before anything overwrites it
	__prompt_path
	__prompt_git
	"__prompt_style_$PROMPT_STYLE"
	PS1='\[\e]0;${_pp}\a\]'$PS1 # window/tab title
	[[ $PROMPT_NEWLINE == on && -n $_p_drawn ]] && PS1='\n'$PS1
	_p_drawn=1
}

__prompt_starship() {
	local exe cache=${XDG_CACHE_HOME:-$HOME/.cache}/gitbash/starship.bash
	exe=$(type -P starship) || {
		echo "prompt: starship isn't on PATH; using dimmed" >&2
		return 1
	}
	# Cached like the PowerShell profile: regenerated when starship updates.
	if [[ ! -s $cache || $exe -nt $cache ]]; then
		mkdir -p "${cache%/*}"
		"$exe" init bash --print-full-init >"$cache"
	fi
	source "$cache"
}

__prompt_apply() {
	if [[ $PROMPT_STYLE == starship ]]; then
		__prompt_starship && { _p_active=starship; return; }
		PROMPT_STYLE=dimmed
	fi
	_p_active=native
	[[ ";$PROMPT_COMMAND;" == *';__prompt_precmd;'* ]] ||
		PROMPT_COMMAND="__prompt_precmd${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
}

# ---------------------------------------------------------------- commands
__prompt_describe() {
	case $1 in
	dimmed) echo "two lines, framed; the default" ;;
	powerline) echo "colored segments like starship, but instant" ;;
	classic) echo "Git Bash's own layout, recolored" ;;
	minimal) echo "one line: path, branch, arrow" ;;
	starship) echo "your starship.toml, same as PowerShell/zsh (~100-200 ms per prompt)" ;;
	esac
}

__prompt_options() {
	printf 'options: time=%s host=%s dirty=%s newline=%s depth=%s\n' \
		"$PROMPT_TIME" "$PROMPT_HOST" "$PROMPT_DIRTY" "$PROMPT_NEWLINE" "$PROMPT_DEPTH"
}

prompt-style() {
	local name=$1 s saved mark
	if [[ -z $name ]]; then
		saved=$PROMPT_STYLE _p_status=0
		__prompt_path
		__prompt_git
		for s in "${_prompt_styles[@]}"; do
			mark=' '
			[[ $s == "$saved" ]] && mark='*'
			printf '%s %-10s %s\n' "$mark" "$s" "$(__prompt_describe "$s")"
			if [[ $s != starship ]]; then
				PROMPT_STYLE=$s
				"__prompt_style_$s"
				printf '%s\n\n' "${PS1@P}"
			fi
		done
		PROMPT_STYLE=$saved
		__prompt_options
		echo "switch: prompt-style <name>   options: prompt-toggle time|host|dirty|newline"
		return 0
	fi
	if [[ " ${_prompt_styles[*]} " != *" $name "* ]]; then
		echo "prompt-style: unknown style '$name' (${_prompt_styles[*]})" >&2
		return 1
	fi
	PROMPT_STYLE=$name
	__prompt_save
	if [[ $_p_active == starship && $name != starship ]]; then
		# starship installs its own hooks; a fresh shell is the clean way out.
		exec bash --login
	fi
	__prompt_apply
}

prompt-toggle() {
	local var
	case $1 in
	time) var=PROMPT_TIME ;;
	host) var=PROMPT_HOST ;;
	dirty) var=PROMPT_DIRTY ;;
	newline) var=PROMPT_NEWLINE ;;
	*)
		echo "usage: prompt-toggle time|host|dirty|newline" >&2
		return 1
		;;
	esac
	if [[ ${!var} == on ]]; then printf -v "$var" off; else printf -v "$var" on; fi
	__prompt_save
	echo "$1: ${!var}"
	[[ $_p_active == starship ]] && echo "(the starship style ignores this; edit ~/.config/starship.toml)"
	return 0
}

prompt-depth() {
	if [[ ! $1 =~ ^[0-9]+$ ]]; then
		echo "usage: prompt-depth <n>   (0 = whole path; now $PROMPT_DEPTH)" >&2
		return 1
	fi
	PROMPT_DEPTH=$1
	__prompt_save
}

prompt-reset() {
	local was=$_p_active
	rm -f "$_prompt_state"
	__prompt_defaults
	[[ $was == starship ]] && exec bash --login
	__prompt_apply
	__prompt_options
}

complete -W "${_prompt_styles[*]}" prompt-style
complete -W "time host dirty newline" prompt-toggle

__prompt_colors
__prompt_load
__prompt_apply
