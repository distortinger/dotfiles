# ~/.bashrc.d/aliases.sh - short names and safer defaults for common commands
# shellcheck shell=bash

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

#===========================================================================
# Terminal Only: Aliases
#===========================================================================
# Listing
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh'                        # details
alias la='ls -lhA'                       # also hidden files
alias lt='command ls -lhAt --color=auto' # newest first
alias tree='tree --dirsfirst -I "node_modules|venv|__pycache__"'

# Safety
alias cp='cp -i' # ask before overwriting
alias mv='mv -i' # ask before overwriting
alias rm='rm -I' # ask before deleting more than 3 files or a directory

# Colors
alias diff='diff --color=auto'
alias ip='ip --color=auto'

# Shell
alias reload='exec bash' # load the bash files again
alias sudo='sudo '       # aliases also work after sudo
