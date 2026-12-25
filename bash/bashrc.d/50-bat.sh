# ~/.bashrc.d/50-bat.sh - cat with colors, using bat
# shellcheck shell=bash

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

#===========================================================================
# Terminal Only: Program
#===========================================================================
# Find bat or batcat
if command -v batcat >/dev/null; then
    alias bat=batcat
elif ! command -v bat >/dev/null; then
    return 0
fi

#===========================================================================
# Terminal Only: Functions
#===========================================================================
# Show files with bat, otherwise use cat
function cat() {
    if [[ -t 1 && -f $1 ]]; then
        bat --style=plain --paging=never "$@"
    else
        command cat "$@"
    fi
}
