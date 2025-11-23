#!/usr/bin/env bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================================
# Check if running on macOS
# ============================================================================

if [[ "$OSTYPE" != "darwin"* ]]; then
    echo_error "This script is designed for macOS only"
    exit 1
fi

echo_info "Starting dotfiles setup for macOS..."

# ============================================================================
# Install Homebrew
# ============================================================================

if ! command -v brew &> /dev/null; then
    echo_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for Apple Silicon
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
else
    echo_info "Homebrew already installed"
fi

# ============================================================================
# Install GNU Stow
# ============================================================================

if ! command -v stow &> /dev/null; then
    echo_info "Installing GNU Stow..."
    brew install stow
else
    echo_info "GNU Stow already installed"
fi

# ============================================================================
# Install Oh My Zsh
# ============================================================================

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo_info "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo_info "Oh My Zsh already installed"
fi

# ============================================================================
# Install Oh My Zsh plugins
# ============================================================================

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# zsh-autosuggestions
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
    echo_info "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
    echo_info "zsh-autosuggestions already installed"
fi

# zsh-syntax-highlighting
if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
    echo_info "Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
    echo_info "zsh-syntax-highlighting already installed"
fi

# ============================================================================
# Backup existing configs
# ============================================================================

BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

backup_if_exists() {
    local file="$1"
    if [[ -f "$file" ]] || [[ -L "$file" ]]; then
        if [[ ! -d "$BACKUP_DIR" ]]; then
            mkdir -p "$BACKUP_DIR"
            echo_info "Created backup directory: $BACKUP_DIR"
        fi
        echo_warn "Backing up existing $file"
        mv "$file" "$BACKUP_DIR/"
    fi
}

backup_if_exists "$HOME/.zshrc"
backup_if_exists "$HOME/.gitconfig"

# ============================================================================
# Stow dotfiles
# ============================================================================

DOTFILES_DIR="$HOME/dotfiles"

if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo_error "Dotfiles directory not found at $DOTFILES_DIR"
    exit 1
fi

cd "$DOTFILES_DIR"

echo_info "Stowing dotfiles..."
stow -v zsh
stow -v git

# ============================================================================
# Create .zshrc.local from template
# ============================================================================

if [[ ! -f "$HOME/.zshrc.local" ]]; then
    echo_info "Creating ~/.zshrc.local from template..."
    cp "$DOTFILES_DIR/zsh/.zshrc.local.example" "$HOME/.zshrc.local"
    echo_warn "Please edit ~/.zshrc.local to add your secrets and local settings"
else
    echo_info "~/.zshrc.local already exists, skipping template creation"
fi

# ============================================================================
# Install useful tools (optional)
# ============================================================================

echo_info "Installing recommended tools..."

# Check if tools are already installed before installing
tools=(
    "wget"
    "curl"
    "git"
    "kubectl"
    "docker"
    "go"
    "python3"
    "jq"
    "tree"
)

for tool in "${tools[@]}"; do
    if ! command -v "$tool" &> /dev/null; then
        echo_info "Installing $tool..."
        brew install "$tool" || echo_warn "Failed to install $tool, continuing..."
    else
        echo_info "$tool already installed"
    fi
done

# ============================================================================
# Final instructions
# ============================================================================

echo ""
echo_info "=========================================="
echo_info "Dotfiles setup complete!"
echo_info "=========================================="
echo ""
echo_info "Next steps:"
echo "  1. Edit ~/.zshrc.local to add your secrets and local settings"
echo "  2. Update git/.gitconfig with your actual email address"
echo "  3. Restart your terminal or run: source ~/.zshrc"
echo ""

if [[ -d "$BACKUP_DIR" ]]; then
    echo_warn "Your old configs were backed up to: $BACKUP_DIR"
fi

echo ""
echo_info "Happy coding!"
