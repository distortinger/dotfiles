# ~/.bashrc.d/60-tmux.sh - start Ptyxis terminals in tmux, each in its own session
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
# Terminal Only: Helpers
#===========================================================================
# Find the first session that is not open in any terminal
# -f: only sessions with 0 terminals, -F: print only the name
function _tmux_free_session() {
    tmux list-sessions \
        -f '#{==:#{session_attached},0}' \
        -F '#{session_name}' \
        2>/dev/null |
        head --lines=1
}

# First free number, as the name for a new session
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

    # Two terminals that open at the same moment can pick the same session
    # The if-shell line then gives the second one a new session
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

    # Only if Ptyxis started this bash, not an editor or tmux itself
    parent=$(ps --pid "$PPID" --format comm= 2>/dev/null) # name of the program
    if [[ $parent != ptyxis-agent ]]; then
        return 0
    fi

    session=$(_tmux_free_session)
    if [[ -z $session ]]; then
        session=$(_tmux_new_name)
    fi

    # Close the terminal after tmux, but stay in bash if tmux does not work
    if _tmux_open_session "$session"; then
        exit 0
    fi
}

#===========================================================================
# Terminal Only: Start
#===========================================================================
_tmux_main


