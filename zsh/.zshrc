# Path to Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Set theme
ZSH_THEME="robbyrussell"

# Plugins
plugins=(
  git
  golang
  kubectl
  docker
  python
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# ============================================================================
# Environment Variables
# ============================================================================

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Go
export GOPATH="$HOME/go"
export PATH="$PATH:$GOPATH/bin"

# Preferred editor
export EDITOR='vim'

# ============================================================================
# Kubernetes Aliases
# ============================================================================

alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes'
alias kctx='kubectl config use-context'
alias kns='kubectl config set-context --current --namespace'
alias kgd='kubectl get deployments'
alias kl='kubectl logs'
alias kd='kubectl describe'
alias kx='kubectl exec -it'
alias ka='kubectl apply -f'
alias kdel='kubectl delete'

# ============================================================================
# Additional Aliases
# ============================================================================

alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias g='git'
alias d='docker'
alias dc='docker-compose'

# ============================================================================
# Functions
# ============================================================================

# Quick kubectl namespace switching
kn() {
  kubectl config set-context --current --namespace="$1"
}

# Get pod logs by partial name
klogs() {
  kubectl logs $(kubectl get pods | grep "$1" | head -n 1 | awk '{print $1}')
}

# Exec into pod by partial name
kexec() {
  kubectl exec -it $(kubectl get pods | grep "$1" | head -n 1 | awk '{print $1}') -- /bin/sh
}

# ============================================================================
# Local Configuration (secrets, machine-specific settings)
# ============================================================================

# Load local settings (not tracked in git)
if [[ -f ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi
