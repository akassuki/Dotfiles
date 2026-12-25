#!/usr/bin/env bash

set -euo pipefail

readonly REPO_URL="https://github.com/akassuki/Dotfiles.git"
readonly SOURCE_DIR="$HOME/Dotfiles"

info() {
    printf '[INFO] %s\n' "$*"
}

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

# Do not run as root.

if (( EUID == 0 )); then
    fail "Run this script as a regular user, without sudo."
fi

export PATH="$HOME/.local/bin:$PATH"


# ========================================
# 1. Install dependencies
# ========================================

install_dependencies() {

    local -a packages=()

    command -v git >/dev/null 2>&1 || packages+=(git)

    if ! command -v chezmoi >/dev/null 2>&1; then
        command -v curl >/dev/null 2>&1 || packages+=(curl)
    fi

    if (( ${#packages[@]} == 0 )); then
        info "Bootstrap dependencies already installed."
        return
    fi

    command -v sudo >/dev/null 2>&1 ||
        fail "sudo is required to install: ${packages[*]}"

    info "Installing: ${packages[*]}"

    if command -v apt-get >/dev/null 2>&1; then

        sudo apt-get update
        sudo apt-get install -y "${packages[@]}"

    elif command -v pacman >/dev/null 2>&1; then

        sudo pacman -S --needed --noconfirm "${packages[@]}"

    elif command -v dnf >/dev/null 2>&1; then

        sudo dnf install -y "${packages[@]}"

    elif command -v zypper >/dev/null 2>&1; then

        sudo zypper --non-interactive install "${packages[@]}"

    else

        fail "Unsupported package manager. Install ${packages[*]} manually and retry."

    fi
}


# ========================================
# 2. Install chezmoi
# ========================================

install_chezmoi() (

    if command -v chezmoi >/dev/null 2>&1; then

        info "chezmoi already installed."

        exit 0
    fi

    info "Installing chezmoi..."

    local installer

    installer="$(mktemp)"

    trap 'rm -f -- "$installer"' EXIT

    curl -fsSL --proto '=https' \
        https://get.chezmoi.io/lb -o "$installer"

    sh "$installer"
)


# ========================================
# 3. Prepare Dotfiles
# ========================================

prepare_dotfiles() {

    if [[ -e "$SOURCE_DIR" || -L "$SOURCE_DIR" ]]; then

        if [[ ! -e "$SOURCE_DIR/.git" ]]; then

            fail "$SOURCE_DIR exists but is not a Git repository."
        fi

        local origin

        origin="$(git -C "$SOURCE_DIR" remote get-url origin)" ||
            fail "Cannot identify the repository at $SOURCE_DIR."

        case "$origin" in

            "$REPO_URL"|\
            https://github.com/akassuki/Dotfiles|\
            git@github.com:akassuki/Dotfiles.git|\
            ssh://git@github.com/akassuki/Dotfiles.git)

                info "Reusing the existing repository at $SOURCE_DIR."
                ;;

            *)

                fail "Unexpected Git origin: $origin"
                ;;

        esac

    else

        info "Cloning Dotfiles..."

        git clone "$REPO_URL" "$SOURCE_DIR"

    fi
}


# ========================================
# 4. Main
# ========================================

main() {

    install_dependencies

    install_chezmoi

    command -v git >/dev/null 2>&1 ||
        fail "Git installation failed."

    command -v chezmoi >/dev/null 2>&1 ||
        fail "chezmoi installation failed."

    chezmoi --version

    prepare_dotfiles

    info "Applying Dotfiles..."

    chezmoi --source="$SOURCE_DIR" apply

    info "Dotfiles installation complete."
}

main "$@"
