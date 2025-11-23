# Dotfiles

Personal dotfiles managed with GNU Stow for macOS.

## Quick Start

```bash
git clone git@github.com:yourusername/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/bootstrap.sh
```

## What's Included

- **zsh**: Oh My Zsh configuration with plugins and aliases
- **git**: Git configuration with useful aliases
- **scripts**: Automated setup and utilities

## Structure

```
dotfiles/
├── zsh/
│   ├── .zshrc                    # Main zsh config with Oh My Zsh
│   └── .zshrc.local.example      # Template for secrets
├── git/
│   └── .gitconfig                # Git configuration
├── scripts/
│   └── bootstrap.sh              # Automated setup script
├── .gitignore                    # Exclude secrets
└── README.md
```

## Features

### Zsh Configuration

- **Oh My Zsh** framework with `robbyrussell` theme
- **Plugins**:
  - git
  - golang
  - kubectl
  - docker
  - python
  - zsh-autosuggestions
  - zsh-syntax-highlighting

### Kubernetes Aliases

| Alias | Command |
|-------|---------|
| `k` | `kubectl` |
| `kgp` | `kubectl get pods` |
| `kgs` | `kubectl get svc` |
| `kgn` | `kubectl get nodes` |
| `kgd` | `kubectl get deployments` |
| `kctx` | `kubectl config use-context` |
| `kns` | `kubectl config set-context --current --namespace` |
| `kl` | `kubectl logs` |
| `kd` | `kubectl describe` |
| `kx` | `kubectl exec -it` |
| `ka` | `kubectl apply -f` |
| `kdel` | `kubectl delete` |

### Useful Functions

- `kn <namespace>`: Quick namespace switching
- `klogs <pod-name>`: Get logs from pod by partial name
- `kexec <pod-name>`: Exec into pod by partial name

### Git Aliases

| Alias | Command |
|-------|---------|
| `st` | `status` |
| `co` | `checkout` |
| `br` | `branch` |
| `ci` | `commit` |
| `df` | `diff` |
| `lg` | Pretty log graph |
| `last` | Last commit |
| `unstage` | Unstage files |
| `amend` | Amend last commit |
| `wip` | Quick WIP commit |

## Setup Instructions

### Prerequisites

- macOS (M5 MacBook Pro recommended)
- Internet connection
- GitHub SSH configured

### Automatic Setup

Run the bootstrap script to set everything up automatically:

```bash
cd ~/dotfiles
./scripts/bootstrap.sh
```

The script will:
1. Install Homebrew (if not present)
2. Install GNU Stow
3. Install Oh My Zsh
4. Install zsh plugins (autosuggestions, syntax-highlighting)
5. Backup existing configs
6. Stow dotfiles to create symlinks
7. Create `~/.zshrc.local` from template
8. Install recommended tools (kubectl, docker, go, python3, etc.)

### Manual Setup

If you prefer manual setup:

```bash
# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install GNU Stow
brew install stow

# Install Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Install zsh plugins
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

# Stow dotfiles
cd ~/dotfiles
stow zsh
stow git

# Create local config
cp zsh/.zshrc.local.example ~/.zshrc.local
```

### Post-Setup

1. **Edit `~/.zshrc.local`** to add your secrets and local settings:
   ```bash
   vim ~/.zshrc.local
   ```

2. **Update Git configuration** with your actual email:
   ```bash
   vim ~/dotfiles/git/.gitconfig
   # Change: email = your_email@example.com
   ```

3. **Reload your shell**:
   ```bash
   source ~/.zshrc
   ```

## Managing Secrets

This repository uses a secure pattern for handling secrets:

- **Tracked**: `.zshrc.local.example` (template)
- **NOT tracked**: `~/.zshrc.local` (actual secrets)
- **Gitignored**: All sensitive files

Add your secrets to `~/.zshrc.local`:

```bash
# Example secrets
export GITHUB_TOKEN="ghp_xxxxxxxxxxxxx"
export KUBECONFIG="$HOME/.kube/config"
export AWS_ACCESS_KEY_ID="AKIAXXXXXXXX"
```

## Adding New Configurations

1. Create a new directory in `~/dotfiles/` (e.g., `vim/`)
2. Add your config files (e.g., `vim/.vimrc`)
3. Stow the new package:
   ```bash
   cd ~/dotfiles
   stow vim
   ```

## Removing Configurations

To unstow (remove symlinks):

```bash
cd ~/dotfiles
stow -D zsh  # Remove zsh symlinks
```

## Updating

```bash
cd ~/dotfiles
git pull
stow -R zsh  # Restow to update symlinks
```

## Troubleshooting

### Stow conflicts

If Stow reports conflicts:

```bash
# Backup the conflicting file
mv ~/.zshrc ~/.zshrc.backup

# Try stowing again
stow zsh
```

### Oh My Zsh not loading

Check if Oh My Zsh is installed:

```bash
ls -la ~/.oh-my-zsh
```

If missing, reinstall:

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

### Plugins not working

Ensure plugins are installed:

```bash
ls ~/.oh-my-zsh/custom/plugins/
```

Reinstall if needed:

```bash
./scripts/bootstrap.sh
```

## License

MIT

## Author

Rajeev Singh - Senior Software Engineer, Satellite Networking & K8s Engineer, IFE Systems
