# dotfiles

Mes fichiers de config personnels : tmux, psmux (tmux pour Windows) et Neovim, avec un script d'installation pour Linux/WSL/macOS (`install.sh`) et un pour Windows (`install.ps1`).

## Installation (Linux, WSL, macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/meowKen/dotfiles/main/install.sh | bash
```

Le script clone ce repo dans `~/.dotfiles`, puis relie chaque fichier à sa place dans `$HOME` par un lien symbolique. Un fichier déjà présent est d'abord déplacé dans `~/.dotfiles-backup/<date>/`. On peut relancer le script sans risque : il met le clone à jour et laisse en place les liens déjà posés.

Pour mettre la config à jour plus tard : `git -C ~/.dotfiles pull`.

Options, à passer après `bash -s --` :

```sh
# installe aussi git, tmux et nvim s'ils manquent (apt, dnf, pacman ou brew ; demande sudo)
curl -fsSL https://raw.githubusercontent.com/meowKen/dotfiles/main/install.sh | bash -s -- --packages
# n'installe que certains composants
curl -fsSL https://raw.githubusercontent.com/meowKen/dotfiles/main/install.sh | bash -s -- nvim
```

Variables : `DOTFILES_DIR` (défaut `~/.dotfiles`), `DOTFILES_REF` (branche, défaut `main`).

## Contenu

| Fichier | Cible | Notes |
|---|---|---|
| `.tmux.conf` | `~/.tmux.conf` | plugins tpm (resurrect, continuum) installés par le script |
| `.config/nvim/` | `~/.config/nvim` | lazy.nvim, thème tokyonight-moon, lualine, bufferline ; versions figées par `lazy-lock.json` |
| `.psmux.conf` | `~\.psmux.conf` (Windows) | variante psmux de `.tmux.conf`, installée par `install.ps1` |

## Installation (Windows, PowerShell)

```powershell
irm https://raw.githubusercontent.com/meowKen/dotfiles/main/install.ps1 | iex
```

Même principe que sous Linux : clone dans `~\.dotfiles`, anciens fichiers déplacés dans `~\.dotfiles-backup\<date>\`, relançable sans risque, mise à jour par `git -C ~\.dotfiles pull`.

- **Neovim :** `%LOCALAPPDATA%\nvim` devient une jonction vers `.config\nvim` du clone (pas besoin de droits admin) ; plugins installés aux versions de `lazy-lock.json`.
- **psmux :** `~\.psmux.conf`, que psmux lit avant `~\.tmux.conf`, devient un lien vers `.psmux.conf` du clone. Sans Mode développeur ni droits admin, Windows refuse le lien symbolique : le script écrit alors une ligne `source-file` qui charge le fichier du clone. Les plugins ppm, psmux-resurrect et psmux-continuum sont installés.

Avec des paramètres :

```powershell
# installe aussi git, psmux et nvim s'ils manquent (winget)
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/meowKen/dotfiles/main/install.ps1))) -Packages
# n'installe que certains composants
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/meowKen/dotfiles/main/install.ps1))) nvim
```
