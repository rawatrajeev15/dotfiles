# CLAUDE.md

This file provides AI assistants with the context needed to work effectively in this repository.

## Repository Overview

Personal dotfiles for **Rajeev Singh** (Senior Software Engineer – Satellite Networking, K8s & IFE Systems).
Manages shell, git, and tooling configuration for a macOS environment using **GNU Stow** for symlink management.

## Repository Structure

```
dotfiles/
├── git/
│   └── .gitconfig            # Git aliases, editor, merge/diff tools, credential helper
├── zsh/
│   ├── .zshrc                # Main Zsh config: Oh My Zsh, env vars, aliases, functions
│   └── .zshrc.local.example  # Template for machine-specific secrets (not committed)
├── scripts/
│   └── bootstrap.sh          # One-shot macOS setup script (Homebrew, Stow, OMZ, tools)
├── .gitignore                # Excludes secrets, macOS noise, SSH keys, cloud credentials
├── README.md                 # Human-facing setup and usage documentation
└── CLAUDE.md                 # This file
```

## Key Concepts

### GNU Stow

All configuration is managed with **GNU Stow**. Each top-level directory is a "package". Stowing a package creates symlinks from `~/<files>` → `~/dotfiles/<package>/<files>`.

```bash
stow zsh    # Creates ~/.zshrc → ~/dotfiles/zsh/.zshrc
stow git    # Creates ~/.gitconfig → ~/dotfiles/git/.gitconfig
stow -D zsh # Remove (unstow) symlinks
stow -R zsh # Restow (remove + re-create symlinks)
```

### Secrets Pattern

- `~/.zshrc.local` holds secrets and is **never committed** (gitignored).
- `zsh/.zshrc.local.example` is the committed template.
- `.zshrc` sources `~/.zshrc.local` at the end if it exists.

## Adding a New Config Package

1. Create a directory: `mkdir ~/dotfiles/<tool>/`
2. Add config files mirroring their `$HOME` paths (e.g., `~/dotfiles/vim/.vimrc`)
3. Stow it: `stow <tool>`
4. Commit the new directory

## Development Conventions

### Shell Scripts

- Shebang: `#!/usr/bin/env bash`
- `set -e` at the top (fail fast)
- Colour-coded output helpers: `echo_info`, `echo_warn`, `echo_error`
- Guard all installs with `command -v` or directory existence checks to be idempotent

### Git

- Default branch: `main`
- Merge strategy: merge (not rebase) — `pull.rebase = false`
- `push.autoSetupRemote = true` — no need for `-u origin` on first push
- Diff/merge tool: `vimdiff`
- Useful aliases defined in `git/.gitconfig` (see Reference section below)

### Zsh / Oh My Zsh

- Theme: `robbyrussell`
- Custom plugins cloned into `~/.oh-my-zsh/custom/plugins/` (not tracked here)
- Plugin list lives in `zsh/.zshrc` — add plugins there, not elsewhere
- Machine-specific aliases/env go in `~/.zshrc.local` (gitignored)

## What NOT to Commit

The `.gitignore` explicitly excludes:

| Pattern | Reason |
|---------|--------|
| `.zshrc.local` | Contains secrets/tokens |
| `*.pem`, `*.key`, `id_rsa`, `id_ed25519` | SSH private keys |
| `.aws/`, `.gcp/`, `credentials.json` | Cloud provider credentials |
| `kubeconfig`, `*.kubeconfig` | Kubernetes config with cluster credentials |
| `.env`, `.env.local`, `.env.*.local` | Environment files |
| `.DS_Store`, `._*` | macOS filesystem artefacts |
| `*.swp`, `*.swo`, `*~` | Vim swap/backup files |

## Common Workflows

### Bootstrap a fresh macOS machine

```bash
git clone git@github.com:rawatrajeev15/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/bootstrap.sh
# Then edit ~/.zshrc.local and git/.gitconfig (email)
source ~/.zshrc
```

### Apply changes after editing a config file

```bash
# Symlinks are live — changes are reflected immediately.
source ~/.zshrc   # Only needed for zsh changes in the current session
```

### Update symlinks after adding files to a package

```bash
cd ~/dotfiles
stow -R zsh   # or git, etc.
```

### Resolve a Stow conflict

```bash
mv ~/.zshrc ~/.zshrc.backup
stow zsh
```

## Reference: Aliases

### Kubernetes (`zsh/.zshrc`)

| Alias | Expands to |
|-------|-----------|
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

### Kubectl functions

| Function | Behaviour |
|----------|-----------|
| `kn <ns>` | Switch current context namespace |
| `klogs <partial-name>` | Tail logs of first matching pod |
| `kexec <partial-name>` | Shell into first matching pod |

### General shell (`zsh/.zshrc`)

| Alias | Expands to |
|-------|-----------|
| `ll` | `ls -lah` |
| `la` | `ls -A` |
| `..` | `cd ..` |
| `...` | `cd ../..` |
| `g` | `git` |
| `d` | `docker` |
| `dc` | `docker-compose` |

### Git (`git/.gitconfig`)

| Alias | Expands to |
|-------|-----------|
| `st` | `status` |
| `co` | `checkout` |
| `br` | `branch` |
| `ci` | `commit` |
| `df` | `diff` |
| `lg` | Pretty graph log |
| `last` | `log -1 HEAD` |
| `unstage` | `reset HEAD --` |
| `amend` | `commit --amend` |
| `wip` | `commit -am "WIP"` |

## Tools Installed by bootstrap.sh

`wget`, `curl`, `git`, `kubectl`, `docker`, `go`, `python3`, `jq`, `tree`

All installed via Homebrew with idempotency checks.

## Platform Notes

- **macOS only** — `bootstrap.sh` exits immediately on non-Darwin systems.
- Apple Silicon path (`/opt/homebrew`) is handled automatically.
- Credential helper: `osxkeychain` (macOS Keychain).
- `autocrlf = input` normalises line endings on commit.
