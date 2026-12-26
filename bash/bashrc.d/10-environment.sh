# ~/.bashrc.d/10-environment.sh - default programs, history and other variables
# shellcheck shell=bash

#===========================================================================
# All Sessions: Path
#===========================================================================
# Go Programs
if [[ -d ~/go/bin && :$PATH: != *":$HOME/go/bin:"* ]]; then
    export PATH="$PATH:$HOME/go/bin"
fi

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip the rest in scripts
if [[ $- != *i* ]]; then
    return 0
fi

#===========================================================================
# Terminal Only: Programs
#===========================================================================
# Editor
if command -v vim >/dev/null; then
    export EDITOR=vim
    export VISUAL=vim
fi

# Command Line
set -o vi # vim keys

# Pager
export PAGER=less
export LESS='-R -F -i' # keep colors, quit if it fits on one screen, ignore case in searches

# Man Pages
export MANPAGER='less -R --use-color -Dd+y -Du+c' # yellow headings, cyan options
export MANROFFOPT=-c

#===========================================================================
# Terminal Only: History
#===========================================================================
# Size
export HISTSIZE=100000
export HISTFILESIZE=200000

# Content
export HISTCONTROL=ignoreboth:erasedups # no repeats in a terminal, nothing that starts with a space
export HISTIGNORE='ls:cd:exit:clear:history'
export HISTTIMEFORMAT='%F %T  '

# Save every command right away
if [[ ${PROMPT_COMMAND[*]} != *'history -a'* ]]; then
    PROMPT_COMMAND+=('history -a')
fi

#===========================================================================
# Terminal Only: Appearance
#===========================================================================
# Dates
export TIME_STYLE=long-iso # 2026-12-25 07:15 in ls -l
