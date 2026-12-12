# dotfiles

Mes fichiers de config personnels : tmux, psmux (tmux pour Windows) et Neovim.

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
| `.psmux.conf` | `~/.psmux.conf` (Windows) | non installé par le script : à copier à la main |

## Windows (sans WSL)

Le script ne tourne pas sous Windows. Neovim y lit sa config dans `%LOCALAPPDATA%\nvim` :

```powershell
git clone https://github.com/meowKen/dotfiles.git $HOME\.dotfiles
Copy-Item -Recurse $HOME\.dotfiles\.config\nvim $env:LOCALAPPDATA\nvim
Copy-Item $HOME\.dotfiles\.psmux.conf $HOME\.psmux.conf
nvim --headless "+Lazy! restore" +qa
```
