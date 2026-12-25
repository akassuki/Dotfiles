#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SOURCE_DIR

export PATH="$HOME/.local/bin:$PATH"

if (( EUID == 0 )); then
    echo "[ERROR] Run this script without sudo." >&2
    exit 1
fi

if [[ ! -d "$SOURCE_DIR/.chezmoidata" ]]; then
    echo "[ERROR] Run this script from the Dotfiles repository." >&2
    exit 1
fi


# ========================================
# 1. Install chezmoi
# ========================================

install_chezmoi() (

    if command -v chezmoi >/dev/null 2>&1; then
        echo "[INFO] chezmoi is already installed."
        exit 0
    fi

    echo "[INFO] Installing chezmoi..."

    installer="$(mktemp)"
    trap 'rm -f -- "$installer"' EXIT

    if command -v curl >/dev/null 2>&1; then

        curl -fsSL https://get.chezmoi.io/lb -o "$installer"

    elif command -v wget >/dev/null 2>&1; then

        wget -O "$installer" https://get.chezmoi.io/lb

    else

        echo "[ERROR] Install curl or wget first." >&2
        exit 1

    fi

    sh "$installer"
)

install_chezmoi

command -v chezmoi >/dev/null 2>&1 || {
    echo "[ERROR] chezmoi installation failed." >&2
    exit 1
}


# ========================================
# 2. Apply Dotfiles
# ========================================

echo "[INFO] Applying Dotfiles..."

chezmoi --source="$SOURCE_DIR" apply

echo "[INFO] Dotfiles installation complete."
