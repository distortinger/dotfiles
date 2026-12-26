# ~/.bashrc.d/60-tmux.sh - start Ptyxis terminals in tmux, and open and close sessions
# shellcheck shell=bash

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

# Skip without tmux
if ! command -v tmux >/dev/null; then
    return 0
fi

#===========================================================================
# Terminal Only: Commands
#===========================================================================
# Open a session by name: t work
# Pick a project from a list: t
function t() {
    local name=$1
    local directory=$PWD

    if [[ -z $name ]]; then
        directory=$(_tmux_pick_project) || return 1
        name=$(basename "$directory")
    fi

    name=${name//[.:]/_} # tmux does not allow . and : in names

    if [[ -z $TMUX ]]; then
        # Normal bash: open the session, or create it
        tmux new-session -A -s "$name" -c "$directory"
    else
        # Inside tmux: create the session if it is new, then switch to it
        if ! tmux has-session -t "=$name" 2>/dev/null; then
            tmux new-session -d -s "$name" -c "$directory"
        fi
        tmux switch-client -t "=$name"
    fi
}

# Close a session: tk work
function tk() {
    local name=$1

    if [[ -z $name ]]; then
        echo "tk: needs the name of a session" >&2
        return 1
    fi

    tmux kill-session -t "=$name"
}

# Close all sessions except the current one
function tka() {
    if [[ -z $TMUX ]]; then
        echo "tka: only works inside tmux" >&2
        return 1
    fi

    tmux kill-session -a
}

#===========================================================================
# Terminal Only: Tab Completion
#===========================================================================
# Names of sessions, after t and tk
function _tmux_complete() {
    local typed=$2
    local names

    names=$(tmux list-sessions -F '#{session_name}' 2>/dev/null)
    mapfile -t COMPREPLY < <(compgen -W "$names" -- "$typed")
}

#===========================================================================
# Terminal Only: Helpers
#===========================================================================
# Pick a git project from a list, and print its directory
function _tmux_pick_project() {
    if ! command -v fzf >/dev/null; then
        echo "t: needs fzf to pick a project" >&2
        return 1
    fi

    find ~/projects -maxdepth 4 -name .git -printf '%h\n' |
        fzf \
            --delimiter / \
            --with-nth -2.. \
            --header 'Enter: open as a session' \
            --preview '
                git -C {} -c color.status=always status --short --branch
                git -C {} log --oneline --graph --color=always
            '
}

# Find the first session that is not open in any terminal
# -f: only sessions with 0 terminals, -F: print only the name
function _tmux_free_session() {
    tmux list-sessions \
        -f '#{==:#{session_attached},0}' \
        -F '#{session_name}' \
        2>/dev/null |
        head --lines=1
}

# Find the first number that is not yet the name of a session
function _tmux_new_name() {
    local number=1

    # The = means exactly this name, otherwise 1 also finds 10
    while tmux has-session -t "=$number" 2>/dev/null; do
        number=$((number + 1))
    done
    echo "$number"
}

# Open a session, or make it if it does not exist
function _tmux_open_session() {
    local session=$1

    # If another terminal opened this session at the same moment, make a new one
    tmux \
        new-session -A -s "$session" \; \
        if-shell -F '#{!=:#{session_attached},1}' new-session
}

#===========================================================================
# Terminal Only: Main
#===========================================================================
# Go to the first free session, or to a new one if all are in use
function _tmux_main() {
    local parent
    local session

    # Turn on tab completion for t and tk
    complete -F _tmux_complete t tk

    # Skip if an editor or tmux started this bash, and not Ptyxis
    parent=$(ps --pid "$PPID" --format comm= 2>/dev/null) # program that started this bash
    if [[ $parent != ptyxis-agent ]]; then
        return 0
    fi

    session=$(_tmux_free_session)
    if [[ -z $session ]]; then
        session=$(_tmux_new_name)
    fi

    # Close the terminal when tmux ends, but stay in bash if tmux fails
    if _tmux_open_session "$session"; then
        exit 0
    fi
}

#===========================================================================
# Terminal Only: Start
#===========================================================================
_tmux_main
