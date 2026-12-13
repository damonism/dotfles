#!/bin/bash

# Heavily inspired by https://github.com/millipz/chezmoi/blob/main/boomstrap.sh

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Emoji helpers
print_step() {
    echo -e "${BLUE}🚀 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Detect if script is being piped
if [ -t 0 ]; then
    INTERACTIVE=true
else
    INTERACTIVE=false
fi

# Ask for admin password upfront
print_step "Requesting administrator privileges..."
sudo -v

# Keep sudo alive in background
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Install Xcode Command Line Tools if not present
install_xcode_tools() {
    print_step "Checking for Xcode Command Line Tools..."
    if ! xcode-select -p &>/dev/null; then
        print_step "Installing Xcode Command Line Tools..."
        xcode-select --install
        
        # Wait for installation to complete
        print_warning "Please complete the Xcode Command Line Tools installation in the dialog, then press any key to continue..."
        if [ "$INTERACTIVE" = true ]; then
            read -n 1 -s
        else
            read -n 1 -s < /dev/tty
        fi
        
        # Verify installation
        if ! xcode-select -p &>/dev/null; then
            print_error "Xcode Command Line Tools installation failed or incomplete"
            exit 1
        fi
    fi
    print_success "Xcode Command Line Tools are installed"
}

# Install Homebrew
install_homebrew() {
    print_step "Checking for Homebrew..."
    if ! command -v brew &>/dev/null; then
        print_step "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        
        # Add Homebrew to PATH for current session
        if [[ $(uname -m) == 'arm64' ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        else
            eval "$(/usr/local/bin/brew shellenv)"
        fi
    else
        print_success "Homebrew is already installed"
    fi
    
    # Verify brew is working
    if ! command -v brew &>/dev/null; then
        print_error "Homebrew installation failed or not in PATH"
        exit 1
    fi
    
    print_step "Updating Homebrew..."
    brew update
    print_success "Homebrew is ready"
}

# Install chezmoi
install_chezmoi() {
    print_step "Installing chezmoi..."
    if ! command -v chezmoi &>/dev/null; then
        brew install chezmoi
    else
        print_success "chezmoi is already installed"
    fi
}
# Initialize chezmoi with your dotfiles
init_chezmoi() {
    print_step "Initializing chezmoi with your dotfiles..."
    
    if [ ! -d "$HOME/.local/share/chezmoi" ]; then
        chezmoi init --apply git@github.com:damonism/dotfles.git < /dev/tty
        chezmoi apply < /dev/tty
    else
        print_warning "chezmoi already initialized, updating..."
        chezmoi update --apply < /dev/tty
    fi
    
    print_success "chezmoi initialization complete"
}

# Final steps
finish_setup() {
    print_success "Bootstrap complete! 🎉"
    echo
    print_step "Next steps:"
    echo "1. Restart your terminal to load new shell configuration"
    echo "2. Run 'chezmoi edit-config' to customize chezmoi settings"
    echo "3. Use 'chezmoi add <file>' to track new dotfiles"
    echo "4. Use 'chezmoi apply' to apply changes"
    echo "5. Use 'chezmoi cd' to edit your dotfiles repository"
    echo
    print_warning "Some applications may require manual configuration or login"
}

# Main execution
main() {
    echo "🚀 macOS Bootstrap Script"
    echo "========================="
    echo
    
    install_xcode_tools
    install_homebrew
    install_chezmoi
    init_chezmoi
    finish_setup
}

# Run main function
main "$@"
