# ~/.bashrc.d/50-vim.sh - find files and text, and open them in vim
# shellcheck shell=bash

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

# Skip without vim
if ! command -v vim >/dev/null; then
    return 0
fi

#===========================================================================
# Terminal Only: Functions
#===========================================================================
# Open files in vim, without names pick them from a list
function vim() {
    if [[ $# -gt 0 ]] || ! command -v fzf >/dev/null; then
        command vim "$@"
        return
    fi

    fzf \
        --multi \
        --header 'Tab: mark, Enter: open' \
        --preview '
            bat \
                --color=always \
                --style=numbers \
                --line-range=:500 \
                {} 2>/dev/null || cat {}
        ' \
        --bind 'enter:become(vim {+})'
}

# Search text in files, and open the match in vim
function search() {
    if ! command -v fzf >/dev/null || ! command -v rg >/dev/null; then
        echo "search: needs fzf and rg (ripgrep)" >&2
        return 1
    fi

    fzf \
        --ansi \
        --disabled \
        --query "$*" \
        --delimiter : \
        --header 'Type to search, Enter: open' \
        --bind 'start,change:reload:
            sleep 0.1
            [ -z {q} ] || rg \
                --line-number \
                --color=always \
                --smart-case \
                --hidden \
                --glob "!.git" \
                -- {q} || true
        ' \
        --preview '
            bat \
                --color=always \
                --style=numbers \
                --highlight-line {2} \
                {1} 2>/dev/null || cat {1}
        ' \
        --preview-window '+{2}/2' \
        --bind 'enter:become(vim {1} +{2})'
}
