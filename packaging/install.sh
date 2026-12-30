#!/usr/bin/env bash
# Ubuntu 24.04 amd64. Download and verify before requesting elevation for APT.
set -euo pipefail

install_bloodmux() {
    local version=0.6.0
    local expected=3c956b82650100b6451c28f8a1570fdc5e4ccf92e2ff0a7e7383f38fe8bd82ce
    local file="bloodmux_${version}_amd64.deb"
    local url="https://github.com/MadMadOctopus/bloodmux/releases/download/v$version/$file"
    local package='' verify=no
    local -a opts=()
    while (($#)); do
        case "$1" in
            --verify-only) verify=yes ;;
            --package) shift; package=${1:?Expected path to local .deb} ;;
            -y|--yes) opts+=(-y) ;;
            -h|--help) echo 'Usage: bash install.sh [--verify-only] [--package FILE] [--yes]'; return 0 ;;
            *) echo "Unknown option: $1" >&2; return 2 ;;
        esac
        shift
    done
    if ! command -v dpkg >/dev/null || [[ $(dpkg --print-architecture) != amd64 ]]; then
        echo 'This installer requires an amd64 Debian-based system. Ubuntu 24.04 is the tested target.' >&2
        return 1
    fi
    temp=$(mktemp -d)
    trap 'rm -f -- "$temp"/*.deb; rmdir -- "$temp"' EXIT
    local target="$temp/$file"
    if [[ -n $package ]]; then
        cp -- "$package" "$target"
    else
        curl --fail --show-error --location --proto '=https' --proto-redir '=https' --output "$target" "$url"
    fi
    printf '%s  %s\n' "$expected" "$target" | sha256sum --check --status || {
        echo 'SHA-256 mismatch. Installation cancelled.' >&2
        return 1
    }
    echo "Verified $file"
    if [[ $verify == yes ]]; then return 0; fi
    # Allow APT's unprivileged download helper to read this public package.
    chmod 711 "$temp"
    chmod 644 "$target"
    if ((EUID == 0)); then
        apt-get install "${opts[@]}" "$target"
    else
        sudo apt-get install "${opts[@]}" "$target"
    fi
    /usr/bin/bloodmux --version
}
install_bloodmux "$@"
