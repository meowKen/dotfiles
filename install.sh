#!/usr/bin/env bash
# Installe les dotfiles de meowKen/dotfiles sur cette machine (Linux, WSL, macOS).
#
#   curl -fsSL https://raw.githubusercontent.com/meowKen/dotfiles/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/meowKen/dotfiles/main/install.sh | bash -s -- --packages nvim
#
# Le repo est cloné dans ~/.dotfiles (ou mis à jour s'il y est déjà), puis chaque
# fichier est relié par un lien symbolique à sa place dans $HOME : un `git pull`
# dans ~/.dotfiles suffit ensuite à mettre la config à jour.
# Un fichier existant est déplacé dans ~/.dotfiles-backup/<date>/ avant d'être remplacé.
#
# Options :
#   --packages     installe aussi les paquets manquants (apt, dnf, pacman ou brew ; demande sudo)
#   <composant>…   n'installe que ces composants : tmux, nvim (défaut : tous)
# Variables : DOTFILES_DIR (défaut ~/.dotfiles), DOTFILES_REPO, DOTFILES_REF (défaut main)
#
# Tout est dans main(), appelé à la dernière ligne : un téléchargement coupé n'exécute rien.

main() {
  set -euo pipefail

  local repo="${DOTFILES_REPO:-https://github.com/meowKen/dotfiles.git}"
  local ref="${DOTFILES_REF:-main}"
  local dir="${DOTFILES_DIR:-$HOME/.dotfiles}"
  local backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
  local packages=0 components=()

  while [ $# -gt 0 ]; do
    case "$1" in
      --packages) packages=1 ;;
      tmux|nvim) components+=("$1") ;;
      -h|--help) sed -n '2,17p' "${BASH_SOURCE[0]:-/dev/null}" 2>/dev/null || true; return 0 ;;
      *) echo "Option inconnue : $1" >&2; return 1 ;;
    esac
    shift
  done
  [ ${#components[@]} -gt 0 ] || components=(tmux nvim)

  say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
  warn() { printf '\033[1;33m  !\033[0m %s\n' "$*" >&2; }
  has() { command -v "$1" >/dev/null 2>&1; }

  install_pkg() { # install_pkg <paquet>…
    if has apt-get; then sudo apt-get update -qq && sudo apt-get install -y "$@"
    elif has dnf; then sudo dnf install -y "$@"
    elif has pacman; then sudo pacman -S --needed --noconfirm "$@"
    elif has brew; then brew install "$@"
    else warn "aucun gestionnaire de paquets connu : installer $* à la main"; return 1
    fi
  }

  need() { # need <commande> : vrai si présente, l'installe avec --packages
    has "$1" && return 0
    if [ "$packages" = 1 ]; then say "Installation de $1"; install_pkg "$1" && return 0; fi
    warn "$1 absent (relancer avec --packages, ou l'installer à la main)"
    return 1
  }

  link() { # link <chemin dans le repo> <cible>
    local src="$dir/$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then echo "  ok      $dst"; return; fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      mkdir -p "$backup/$(dirname "${dst#"$HOME"/}")"
      mv "$dst" "$backup/${dst#"$HOME"/}"
      echo "  sauvé   $dst -> $backup/"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  lien    $dst -> $src"
  }

  say "Dépôt dans $dir"
  need git || return 1
  if [ -d "$dir/.git" ]; then
    git -C "$dir" fetch -q origin "$ref"
    git -C "$dir" checkout -q "$ref"
    git -C "$dir" merge -q --ff-only "origin/$ref" || warn "$dir a divergé de origin/$ref : non mis à jour"
  else
    git clone -q --branch "$ref" "$repo" "$dir"
  fi

  for c in "${components[@]}"; do
    case "$c" in
      tmux)
        say "tmux"
        link .tmux.conf "$HOME/.tmux.conf"
        local tpm="$HOME/.tmux/plugins/tpm"
        [ -d "$tpm" ] || git clone -q --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
        if need tmux; then
          # installe les plugins listés dans .tmux.conf (resurrect, continuum)
          # serveur tmux jetable (socket à part) pour ne jamais toucher une session ouverte
          local sock; sock="$(mktemp -d)"
          TMUX_TMPDIR="$sock" tmux new-session -d -s dotfiles-install
          TMUX_TMPDIR="$sock" "$tpm/bin/install_plugins" >/dev/null && echo "  plugins tmux installés" \
            || warn "échec de l'installation des plugins tmux : prefix + I dans tmux"
          TMUX_TMPDIR="$sock" tmux kill-server 2>/dev/null || true
          rm -rf "$sock"
        fi
        ;;
      nvim)
        say "Neovim"
        link .config/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
        if need nvim; then
          # lazy.nvim s'installe au premier lancement ; restore pose les versions de lazy-lock.json
          nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1 && echo "  plugins nvim installés" \
            || warn "échec de l'installation des plugins : lancer nvim puis :Lazy restore"
        fi
        ;;
    esac
  done

  [ -d "$backup" ] && say "Anciens fichiers sauvegardés dans $backup"
  say "Terminé."
}

main "$@"
