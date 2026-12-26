#!/usr/bin/env bash
# install.sh - put all settings where the programs look for them
# Can run again at any time: what is already right stays as it is

#===========================================================================
# Checks
#===========================================================================
# Stop at the first error, also at unknown variables
set -eu

#===========================================================================
# Directories
#===========================================================================
# This repository, wherever it is
REPO_DIR=$(dirname "$(realpath "$0")")

# Obsidian vault
OBSIDIAN_VAULT_DIR=$(echo ~/Insync/*/Google?Drive/1_obsidian_vaults/1_personal)

# Files that get replaced: ~/.dotfiles_backup/2026-12-25_20-30-00
BACKUP_DIR=~/.dotfiles_backup/$(date +%F_%H-%M-%S)

#===========================================================================
# Settings
#===========================================================================
# What goes where
function settings() {
    # Bash
    BASH_FILES=("$REPO_DIR"/bash/bashrc.d/*.sh)
    BASH_DIR=~/.bashrc.d

    # Bat
    BAT_FILE=$REPO_DIR/bat/config
    BAT_DIR=~/.config/bat

    # Readline
    READLINE_FILE=$REPO_DIR/readline/.inputrc
    READLINE_DIR=~

    # Tmux
    TMUX_FILE=$REPO_DIR/tmux/.tmux.conf
    TMUX_DIR=~

    # Vim
    VIM_FILE=$REPO_DIR/vim/.vimrc
    VIM_DIR=~

    # VS Code
    VSCODE_FILES=(
        "$REPO_DIR/vscode/settings.json"
        "$REPO_DIR/vscode/keybindings.json"
    )
    VSCODE_DIR=~/.config/Code/User
    VSCODE_EXTENSIONS_FILE=$REPO_DIR/vscode/extensions.txt

    # Sublime Text
    SUBLIME_FILES=(
        "$REPO_DIR/sublime/Default.sublime-keymap"
        "$REPO_DIR/sublime/Preferences.sublime-settings"
    )
    SUBLIME_DIR=~/.config/sublime-text/Packages/User

    # Obsidian
    OBSIDIAN_FILE=$REPO_DIR/obsidian/.obsidian.vimrc
    OBSIDIAN_DIR=$OBSIDIAN_VAULT_DIR
    OBSIDIAN_SNIPPETS_FILES=(
        "$REPO_DIR/obsidian/snippets/markdown.css"
        "$REPO_DIR/obsidian/snippets/theme.css"
    )
    OBSIDIAN_SNIPPETS_DIR=$OBSIDIAN_VAULT_DIR/.obsidian/snippets

    # Ptyxis
    PTYXIS_FILE=$REPO_DIR/ptyxis/ptyxis.dconf
    PTYXIS_DIR=/org/gnome/Ptyxis/ # in the GNOME database, not a real directory
}

#===========================================================================
# Logging
#===========================================================================
# Print a message with the time and the level: logger INFO 'Done'
function logger() {
    local level=$1
    local message=$2
    local time

    time=$(date '+%F %T') # 2026-12-25 21:54:38
    echo "[$time] [$level] $message"
}

# Print an error and stop: error "File not found: $file"
function error() {
    local message=$1

    logger ERROR "$message" >&2
    exit 1
}

#===========================================================================
# Helpers
#===========================================================================
# Keep the old file if the new one is different: backup_file NEW OLD
function backup_file() {
    local new=$1
    local old=$2
    local path
    local saved

    path=${old#"$HOME"/}
    saved=$BACKUP_DIR/$path

    # Nothing there
    if [[ ! -e $old ]]; then
        return 0
    fi

    # Same content
    if cmp --silent "$new" "$old"; then
        return 0
    fi

    # Move the old file to the backup directory, with the same path
    mkdir --parents "$(dirname "$saved")"
    mv "$old" "$saved"
    logger INFO "Backed up the old file to $saved"
}

#===========================================================================
# Files
#===========================================================================
# Link a file into a directory: link_file "$VIM_FILE" "$VIM_DIR"
function link_file() {
    local file=$1
    local directory=$2
    local target

    # Stop if there is no such file
    if [[ ! -f $file ]]; then
        error "File not found: $file"
    fi

    target=$directory/$(basename "$file")

    # Already linked
    if [[ -L $target && $target -ef $file ]]; then
        return 0
    fi

    mkdir --parents "$directory"
    backup_file "$file" "$target"
    ln --symbolic --force "$file" "$target"
    logger INFO "Linked $target"
}

# Copy a file into the vault: copy_file "$OBSIDIAN_FILE" "$OBSIDIAN_DIR"
function copy_file() {
    local file=$1
    local directory=$2
    local target

    # Skip without the vault
    if [[ ! -d $OBSIDIAN_VAULT_DIR ]]; then
        logger WARNING "Skipped $file, because the Obsidian vault was not found"
        return 0
    fi

    # Stop if there is no such file
    if [[ ! -f $file ]]; then
        error "File not found: $file"
    fi

    target=$directory/$(basename "$file")

    # Already copied
    if [[ ! -L $target ]] && cmp --silent "$file" "$target"; then
        return 0
    fi

    mkdir --parents "$directory"
    backup_file "$file" "$target"
    cp --remove-destination "$file" "$target"
    logger INFO "Copied $target"
}

#===========================================================================
# Programs
#===========================================================================
# Load settings into the GNOME database: load_dconf "$PTYXIS_FILE" "$PTYXIS_DIR"
function load_dconf() {
    local file=$1
    local directory=$2
    local before
    local after
    local saved

    # Skip without dconf
    if ! command -v dconf >/dev/null; then
        logger WARNING "Skipped $file, because dconf is not installed"
        return 0
    fi

    before=$(dconf dump "$directory")
    dconf load "$directory" <"$file"
    after=$(dconf dump "$directory")

    # Already loaded
    if [[ $after == "$before" ]]; then
        return 0
    fi

    # Keep the old settings
    saved=$BACKUP_DIR/$(basename "$file")
    mkdir --parents "$BACKUP_DIR"
    echo "$before" >"$saved"
    logger INFO "Backed up the old settings to $saved"
    logger INFO "Loaded the settings from $file"
}

# Install the missing VS Code extensions: vscode_extensions "$VSCODE_EXTENSIONS_FILE"
function vscode_extensions() {
    local file=$1
    local names
    local name
    local installed

    # Skip without VS Code
    if ! command -v code >/dev/null; then
        logger WARNING "Skipped $file, because VS Code is not installed"
        return 0
    fi

    names=$(grep --invert-match '^\s*#' "$file") # without comments
    installed=$(code --list-extensions)

    for name in $names; do
        # Already installed
        if grep --quiet --ignore-case --line-regexp --fixed-strings "$name" <<<"$installed"; then
            continue
        fi

        # Go on with the others if one does not work
        logger INFO "Installing the VS Code extension $name"
        if ! code --install-extension "$name"; then
            logger WARNING "Could not install the VS Code extension $name"
        fi
    done
}

#===========================================================================
# Main
#===========================================================================
# Install everything
function main() {
    local file

    settings
    logger INFO "Installing the settings from $REPO_DIR"

    # Bash
    for file in "${BASH_FILES[@]}"; do
        link_file "$file" "$BASH_DIR"
    done

    # Bat, Readline, Tmux and Vim
    link_file "$BAT_FILE" "$BAT_DIR"
    link_file "$READLINE_FILE" "$READLINE_DIR"
    link_file "$TMUX_FILE" "$TMUX_DIR"
    link_file "$VIM_FILE" "$VIM_DIR"

    # VS Code
    for file in "${VSCODE_FILES[@]}"; do
        link_file "$file" "$VSCODE_DIR"
    done

    # Sublime Text
    for file in "${SUBLIME_FILES[@]}"; do
        link_file "$file" "$SUBLIME_DIR"
    done

    # Obsidian: copies, because Insync does not support links
    copy_file "$OBSIDIAN_FILE" "$OBSIDIAN_DIR"
    for file in "${OBSIDIAN_SNIPPETS_FILES[@]}"; do
        copy_file "$file" "$OBSIDIAN_SNIPPETS_DIR"
    done

    # Not files: last, because these need other programs
    load_dconf "$PTYXIS_FILE" "$PTYXIS_DIR"
    vscode_extensions "$VSCODE_EXTENSIONS_FILE"

    logger INFO 'Done'
}

#===========================================================================
# Start
#===========================================================================
main "$@"
