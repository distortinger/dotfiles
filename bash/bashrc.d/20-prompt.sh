# ~/.bashrc.d/20-prompt.sh - two-line prompt: directory, git, exit code, duration and clock
# shellcheck shell=bash disable=SC2016

# ╭─ user@host  ~/projects/dsa  via venv             took 12s  03:28:41
# ╰─(main ⇡1 +2 ~1 ?3)─(✘ 1)─❯
#
# Git: ⇡ ahead  ⇣ behind  ! conflicts  + staged  ~ modified  ? untracked  ✔ clean

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

#===========================================================================
# Terminal Only: Settings
#===========================================================================
# Colors and limits
function _prompt_settings() {
    # Colors (same as in tmux and vim)
    c_frame=240 # gray: lines and brackets
    c_ok=114    # green: ❯, staged files, clean repository
    c_path=75   # blue: directory, commits ahead and behind
    c_git=176   # purple: branch
    c_warn=215  # orange: duration, modified files
    c_err=203   # red: ❯ after an error, exit code, conflicts
    c_time=222  # yellow: clock
    c_host=114  # green: user@host
    c_dim=246   # light gray: virtual environment, untracked files (#969896 in tmux)

    # Limits
    min_seconds=3     # show the duration of commands that take at least this long
    max_directories=3 # keep this many when the path is too long
    max_branch=30     # cut longer branch names

    # Root is red
    if [[ $EUID -eq 0 ]]; then
        c_host=$c_err
    fi
}

#===========================================================================
# Terminal Only: Helpers
#===========================================================================
# Print text in a color, bold is optional: _prompt_print "$c_ok" 'text' bold
function _prompt_print() {
    local color=$1
    local text=$2
    local style=$3
    local code

    code="38;5;$color"
    if [[ $style == bold ]]; then
        code="1;$code"
    fi

    # \001 and \002 tell bash that the code between them takes no space
    printf '\001\e[%sm\002' "$code"
    printf '%s' "$text"
    printf '\001\e[0m\002'
}

# Print a symbol with its number, like +2, or nothing if the number is 0
function _prompt_count() {
    local color=$1
    local symbol=$2
    local number=$3

    if [[ $number -gt 0 ]]; then
        _prompt_print "$color" " $symbol$number"
    fi
}

#===========================================================================
# Terminal Only: Last Command
#===========================================================================
# Save its exit code and how many seconds it took
# The start time comes from PS0, in _prompt_main
function _prompt_after_command() {
    _prompt_exit_code=$? # must be first, every command changes it
    _prompt_seconds=0

    if [[ -n $_prompt_started ]]; then
        _prompt_seconds=$((EPOCHSECONDS - _prompt_started))
    fi

    _prompt_started='' # so that Enter on an empty line shows no duration
}

# Duration as text: 12s, 5m 3s or 2h 10m
function _prompt_duration() {
    local hours=$((_prompt_seconds / 3600))
    local minutes=$((_prompt_seconds % 3600 / 60))
    local seconds=$((_prompt_seconds % 60))

    if [[ $hours -gt 0 ]]; then
        echo "${hours}h ${minutes}m"
    elif [[ $minutes -gt 0 ]]; then
        echo "${minutes}m ${seconds}s"
    else
        echo "${seconds}s"
    fi
}

#===========================================================================
# Terminal Only: First Line
#===========================================================================
# Current directory, only the last part of it if there is not enough space
function _prompt_directory() {
    local space=$1
    local directory='\w' # @P turns this into the directory, with ~ for home
    local full=${directory@P}

    if [[ ${#full} -gt $space ]]; then
        PROMPT_DIRTRIM=$max_directories # makes bash shorten it: ~/.../a/b/c
    fi
    echo "${directory@P}"
}

# User, directory and virtual environment on the left, duration and clock on the right
function _prompt_first_line() {
    local host='\u@\h'
    local clock='\t'
    local venv=''
    local duration=''
    local others
    local space
    local directory
    local gap

    # User and clock: @P turns \u@\h into user@host, and \t into 03:28:41
    host=${host@P}
    clock=${clock@P}

    # Virtual environment
    if [[ -n $VIRTUAL_ENV ]]; then
        venv="  via ${VIRTUAL_ENV##*/}"
    fi

    # Duration
    if [[ $_prompt_seconds -ge $min_seconds ]]; then
        duration="took $(_prompt_duration)  "
    fi

    # Directory: gets the space that the other parts leave free
    others="╭─ $host  $venv  $duration$clock"
    space=$((COLUMNS - ${#others} - 1)) # the last column stays empty
    directory=$(_prompt_directory "$space")

    # Left side
    _prompt_print "$c_frame" '╭─ '
    _prompt_print "$c_host" "$host"
    _prompt_print "$c_path" "  $directory"
    _prompt_print "$c_dim" "$venv"

    # Right side, only if it fits
    gap=$((space - ${#directory}))
    if [[ $gap -ge 0 ]]; then
        printf '%*s' "$gap" '' # as many spaces as the gap is wide
        _prompt_print "$c_warn" "  $duration"
        _prompt_print "$c_time" "$clock"
    fi
}

#===========================================================================
# Terminal Only: Second Line
#===========================================================================
# Ask git for the branch, and count the changed files
function _prompt_read_git() {
    local status
    local type
    local name
    local value
    local other

    # Without locks, so it never gets in the way of other git commands
    status=$(
        git --no-optional-locks status \
            --porcelain=v2 \
            --branch \
            2>/dev/null
    ) || return

    branch=''
    commit=''
    ahead=0
    behind=0
    conflicts=0
    staged=0
    modified=0
    untracked=0

    # Each line from git starts with its type, like: 1 M. (more) staged.txt
    while read -r type name value other; do
        case "$type $name" in
            '# branch.oid')
                # Full commit hash
                commit=$value
                ;;
            '# branch.head')
                # Branch name, or (detached) without a branch
                branch=$value
                ;;
            '# branch.ab')
                # Ahead and behind, like: +1 -2
                ahead=${value#+}  # without the +
                behind=${other#-} # without the -
                ;;
            'u '*)
                # File with a conflict, u means unmerged
                ((conflicts++))
                ;;
            '? '*)
                # New file that git does not know yet
                ((untracked++))
                ;;
            '1 '* | '2 '*)
                # 1 is a changed file, 2 is a renamed file
                # M. is staged, .M is modified, MM is both
                if [[ $name != .* ]]; then
                    ((staged++))
                fi
                if [[ $name != *. ]]; then
                    ((modified++))
                fi
                ;;
        esac
    done <<<"$status"

    # Without a branch, show the commit: @951359a
    if [[ $branch == '(detached)' ]]; then
        branch="@${commit:0:7}"
    fi

    # Cut long names
    if [[ ${#branch} -gt $max_branch ]]; then
        branch="${branch:0:max_branch-1}…"
    fi
}

# Branch and changes: (main ⇡1 +2)─
function _prompt_git() {
    _prompt_read_git || return

    _prompt_print "$c_frame" '('
    _prompt_print "$c_git" "$branch"
    _prompt_count "$c_path" '⇡' "$ahead"
    _prompt_count "$c_path" '⇣' "$behind"
    _prompt_count "$c_err" '!' "$conflicts"
    _prompt_count "$c_ok" '+' "$staged"
    _prompt_count "$c_warn" '~' "$modified"
    _prompt_count "$c_dim" '?' "$untracked"
    if [[ $((conflicts + staged + modified + untracked)) -eq 0 ]]; then
        _prompt_print "$c_ok" ' ✔'
    fi
    _prompt_print "$c_frame" ')─'
}

# Git and exit code, then ❯
function _prompt_second_line() {
    local arrow=$c_ok

    _prompt_print "$c_frame" '╰─'
    _prompt_git
    if [[ $_prompt_exit_code -ne 0 ]]; then
        arrow=$c_err
        _prompt_print "$c_frame" '('
        _prompt_print "$c_err" "✘ $_prompt_exit_code"
        _prompt_print "$c_frame" ')─'
    fi
    _prompt_print "$arrow" '❯' bold
}

#===========================================================================
# Terminal Only: Prompt
#===========================================================================
# Both lines
function _prompt() {
    _prompt_settings

    # The marks let Ptyxis jump between prompts: Ctrl+Shift+Left and Ctrl+Shift+Right
    # Only around the first line, or Ptyxis would stop at both lines
    printf '\001\e]133;A\a\002'
    _prompt_first_line
    printf '\001\e]133;B\a\002\n'

    _prompt_second_line
}

# Next lines of a long command
function _prompt_next_line() {
    _prompt_settings
    _prompt_print "$c_frame" '  ┆'
}

#===========================================================================
# Terminal Only: Main
#===========================================================================
# Turn the prompt on
function _prompt_main() {
    # Before a command: save the start time
    # Bash runs the part in [ ], but shows nothing
    if [[ $PS0 != *_prompt_started* ]]; then
        PS0+='${_prompt_empty_list[_prompt_started = EPOCHSECONDS]}'
    fi

    # After a command: save the exit code and duration
    if [[ ${PROMPT_COMMAND[*]} != *_prompt_after_command* ]]; then
        PROMPT_COMMAND+=(_prompt_after_command)
    fi

    # Virtual environment: the prompt already shows it
    export VIRTUAL_ENV_DISABLE_PROMPT=1

    # Show the prompt
    # Variables set inside $( ) are gone afterwards
    PS1='\n$(_prompt) '         # new command
    PS2='$(_prompt_next_line) ' # next lines of a long command
}

#===========================================================================
# Terminal Only: Start
#===========================================================================
_prompt_main
