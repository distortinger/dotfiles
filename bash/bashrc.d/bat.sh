# ~/.bashrc.d/bat.sh - cat with colors, using bat
# shellcheck shell=bash

# Skip in scripts
if [[ $- != *i* ]]; then
	return 0
fi

# Find bat or batcat
if command -v batcat >/dev/null; then
	alias bat=batcat
elif ! command -v bat >/dev/null; then
	return 0
fi

# Show files with bat, otherwise use cat
function cat() {
	if [[ -t 1 && -f $1 ]]; then
		bat --style=plain --paging=never "$@"
	else
		command cat "$@"
	fi
}
