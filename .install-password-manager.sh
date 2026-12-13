#!/bin/sh
# See https://www.chezmoi.io/user-guide/advanced/install-your-password-manager-on-init/
set -e

BITWARDEN_EMAIL="$1"

# exit immediately if password-manager-binary is already in $PATH
type bw >/dev/null 2>&1 && exit

case "$(uname -s)" in
Darwin)
    case "$(uname -m)" in
    arm64)
        # I'm not sure there is a generic link for the arm64 version.
        curl -L -o /tmp/bitwarden-cli.zip 'https://github.com/bitwarden/clients/releases/download/cli-v2026.11.2/bw-bit-macos-arm64-2026.11.2.zip'
        ;;
    *)
        curl -L -o /tmp/bitwarden-cli.zip 'https://vault.bitwarden.com/download/?app=cli&platform=macos'
        ;;
    esac
    sudo unzip -j /tmp/bitwarden-cli.zip -d /usr/local/bin/
    sudo chmod +x /usr/local/bin/bw 
    ;;
Linux)
    # commands to install password-manager-binary on Linux
    wget -O /tmp/bitwarden-cli.zip 'https://vault.bitwarden.com/download/?app=cli&platform=linux'
    unzip -j /tmp/bitwarden-cli.zip -d /usr/local/bin/
    ;;
*)
    echo "unsupported OS"
    exit 1
    ;;
esac

# Exit early if already logged in or unlocked
if bw login --check >/dev/null 2>&1; then
    exit 0
fi

export BW_SESSION=$(bw login $BITWARDEN_EMAIL --raw)
