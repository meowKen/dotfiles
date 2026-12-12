# Installe les dotfiles de meowKen/dotfiles sous Windows (PowerShell 5.1 ou 7).
#
#   irm https://raw.githubusercontent.com/meowKen/dotfiles/main/install.ps1 | iex
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/meowKen/dotfiles/main/install.ps1))) -Packages nvim
#
# Le repo est cloné dans ~\.dotfiles (ou mis à jour s'il y est déjà), puis :
#   psmux : ~\.psmux.conf pointe vers .psmux.conf du repo (lien symbolique, ou à défaut
#           une ligne source-file), plugins ppm, resurrect et continuum installés ;
#   nvim  : %LOCALAPPDATA%\nvim est une jonction vers .config\nvim du repo,
#           plugins installés aux versions de lazy-lock.json.
# Un `git -C ~\.dotfiles pull` suffit ensuite à mettre la config à jour.
# Un fichier existant est déplacé dans ~\.dotfiles-backup\<date>\ avant d'être remplacé.
#
# Paramètres :
#   -Packages      installe aussi les outils manquants avec winget (git, psmux, nvim)
#   <composant>…   n'installe que ces composants : psmux, nvim (défaut : tous)
# Variables : DOTFILES_DIR (défaut ~\.dotfiles), DOTFILES_REPO, DOTFILES_REF (défaut main)

function Install-Dotfiles {
  [CmdletBinding()]
  param(
    [switch]$Packages,
    [Parameter(ValueFromRemainingArguments)][ValidateSet('psmux', 'nvim')][string[]]$Components
  )
  $ErrorActionPreference = 'Stop'

  $repo = if ($env:DOTFILES_REPO) { $env:DOTFILES_REPO } else { 'https://github.com/meowKen/dotfiles.git' }
  $ref = if ($env:DOTFILES_REF) { $env:DOTFILES_REF } else { 'main' }
  $dir = if ($env:DOTFILES_DIR) { $env:DOTFILES_DIR } else { Join-Path $env:USERPROFILE '.dotfiles' }
  $backup = Join-Path $env:USERPROFILE (".dotfiles-backup\" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  if (-not $Components) { $Components = 'psmux', 'nvim' }

  function Say($m) { Write-Host "==> $m" -ForegroundColor Blue }
  function Warn($m) { Write-Host "  ! $m" -ForegroundColor Yellow }
  function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
  function Update-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  }

  # Need <commande> <id winget> : vrai si présente, l'installe avec -Packages
  function Need($cmd, $wingetId) {
    if (Has $cmd) { return $true }
    if ($Packages) {
      Say "Installation de $wingetId"
      winget install --id $wingetId -e --accept-source-agreements --accept-package-agreements | Out-Host
      Update-Path
      if (Has $cmd) { return $true }
    }
    Warn "$cmd absent (relancer avec -Packages, ou : winget install $wingetId)"
    return $false
  }

  # Move-ToBackup <chemin> : déplace un fichier ou dossier existant dans la sauvegarde
  function Move-ToBackup($path) {
    $rel = $path.Substring($env:USERPROFILE.Length).TrimStart('\')
    if ($path.StartsWith($env:LOCALAPPDATA)) { $rel = 'AppData\Local\' + $path.Substring($env:LOCALAPPDATA.Length).TrimStart('\') }
    $dest = Join-Path $backup $rel
    New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
    Move-Item $path $dest
    Write-Host "  sauvé   $path -> $backup"
  }

  function Get-Target($path) { (Get-Item $path -Force -ErrorAction SilentlyContinue).Target | Select-Object -First 1 }

  Say "Dépôt dans $dir"
  if (-not (Need git 'Git.Git')) { return }
  if (Test-Path (Join-Path $dir '.git')) {
    git -C $dir fetch -q origin $ref
    git -C $dir checkout -q $ref
    git -C $dir merge -q --ff-only "origin/$ref"
    if ($LASTEXITCODE) { Warn "$dir a divergé de origin/$ref : non mis à jour" }
  } else {
    # fins de ligne LF : les fichiers sont partagés avec Linux
    git clone -q -c core.autocrlf=false --branch $ref $repo $dir
    if ($LASTEXITCODE) { throw "échec du clone de $repo" }
  }

  foreach ($c in $Components) {
    switch ($c) {
      'psmux' {
        Say 'psmux'
        $src = Join-Path $dir '.psmux.conf'
        $dst = Join-Path $env:USERPROFILE '.psmux.conf'
        $stub = "source-file '$($src -replace '\\', '/')'"
        if ((Get-Target $dst) -eq $src -or ((Test-Path $dst) -and (Get-Content $dst -Raw).Trim() -eq $stub)) {
          Write-Host "  ok      $dst"
        } else {
          if (Test-Path $dst) { Move-ToBackup $dst }
          try {
            New-Item -ItemType SymbolicLink -Path $dst -Target $src -ErrorAction Stop | Out-Null
            Write-Host "  lien    $dst -> $src"
          } catch {
            # sans Mode développeur ni droits admin, pas de lien symbolique : une ligne qui charge le fichier du repo
            Set-Content -Path $dst -Value $stub -Encoding ascii
            Write-Host "  stub    $dst ($stub)"
          }
        }
        # psmux lit ~\.psmux.conf avant ~\.tmux.conf, qui n'est pas modifié
        $plugins = Join-Path $env:USERPROFILE '.psmux\plugins'
        $wanted = 'ppm', 'psmux-resurrect', 'psmux-continuum'
        $missing = $wanted | Where-Object { -not (Test-Path (Join-Path $plugins $_)) }
        if ($missing) {
          $tmp = Join-Path $env:TEMP ("psmux-plugins-" + [guid]::NewGuid())
          git clone -q --depth 1 https://github.com/psmux/psmux-plugins.git $tmp
          New-Item -ItemType Directory -Force $plugins | Out-Null
          foreach ($p in $missing) { Copy-Item -Recurse (Join-Path $tmp $p) (Join-Path $plugins $p) }
          Remove-Item -Recurse -Force $tmp
          Write-Host "  plugins psmux installés : $($missing -join ', ')"
        } else { Write-Host "  plugins psmux déjà présents" }
        [void](Need psmux 'marlocarlo.psmux')
      }
      'nvim' {
        Say 'Neovim'
        $src = Join-Path $dir '.config\nvim'
        $dst = Join-Path $env:LOCALAPPDATA 'nvim'
        if ((Get-Target $dst) -eq $src) {
          Write-Host "  ok      $dst"
        } else {
          if (Test-Path $dst) { Move-ToBackup $dst }
          # une jonction ne demande pas de droits admin
          New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
          Write-Host "  jonction $dst -> $src"
        }
        if (Need nvim 'Neovim.Neovim') {
          nvim --headless '+Lazy! restore' +qa 2>&1 | Out-Null
          if ($LASTEXITCODE) { Warn 'échec de l''installation des plugins : lancer nvim puis :Lazy restore' }
          else { Write-Host '  plugins nvim installés' }
        }
      }
    }
  }

  if (Test-Path $backup) { Say "Anciens fichiers sauvegardés dans $backup" }
  Say 'Terminé. Relancer psmux (ou prefix + r) pour charger la config.'
}

Install-Dotfiles @args
