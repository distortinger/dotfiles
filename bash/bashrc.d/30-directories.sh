# ~/.bashrc.d/30-directories.sh - directory shortcuts and navigation
# shellcheck shell=bash disable=SC2034,SC2125

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

#===========================================================================
# Terminal Only: Places
#===========================================================================
# Not exported, only for this shell
H=~
P=~/projects
R=$P/github.com/distortinger
T=~/playground
D=~/Downloads

# Google Drive
G=~/Insync/*/Google?Drive
O=$G/1_obsidian_vaults/1_personal
S=$G/2_sublime_vaults/1_personal

#===========================================================================
# Terminal Only: Navigation
#===========================================================================
shopt -s autocd   # enter a directory without cd
shopt -s cdspell  # fix small typos
shopt -s globstar # search all subdirectories
