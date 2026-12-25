# dotfiles
Configuration for my development environment and everyday tools

## Bash

The files in `bash/bashrc.d` load in the order of their numbers. The number is the group:

| Number | Group |
|---|---|
| 10 | Environment: first, because it sets the path where the other files look for programs |
| 20 | Prompt |
| 30 | Directories |
| 50 | Files and text |
| 60 | Getting around: find and jump to files, directories and sessions |
| 70 | Network |
| 90 | Aliases: last, because bash builds them into functions that load after them |

10 to 40 are bash itself. 50 to 80 are for programs, and are skipped if the program is missing.
