#!/usr/bin/env bash
# Source this file from the repository root:  source env.sh
#
# PDK_ROOT is where open_pdks / volare installed sky130A. The Xschem project
# config (./xschemrc) also falls back to these common locations, but exporting
# it here makes batch netlisting work in any child shell.

export PDK_ROOT="${PDK_ROOT:-$HOME/.volare}"
export PDK="${PDK:-sky130A}"

# Add user-local tool installs if they exist
if [ -d "$HOME/.local/bin" ]; then
    case ":$PATH:" in
        *":$HOME/.local/bin:"*) ;;
        *) export PATH="$PATH:$HOME/.local/bin" ;;
    esac
fi

if [ ! -d "$PDK_ROOT/$PDK" ]; then
    echo "warning: $PDK_ROOT/$PDK not found; set PDK_ROOT to your sky130A install" >&2
fi
