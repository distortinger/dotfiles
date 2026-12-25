# ~/.bashrc.d/70-web.sh - weather, moon and my IP address
# shellcheck shell=bash

#===========================================================================
# All Sessions: Checks
#===========================================================================
# Skip in scripts
if [[ $- != *i* ]]; then
    return 0
fi

# Skip without curl
if ! command -v curl >/dev/null; then
    return 0
fi

#===========================================================================
# Terminal Only: Aliases
#===========================================================================
# IP Address
alias myip='curl -fsS https://icanhazip.com'

# Moon
alias moon='curl -fsS "https://wttr.in/Moon?F"'

#===========================================================================
# Terminal Only: Functions
#===========================================================================
# Weather here or in a city: weather new york
function weather() {
    local city=$*
    curl -fsS "https://wttr.in/${city// /+}?nF"
}
