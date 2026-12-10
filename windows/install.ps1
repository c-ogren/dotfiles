#Requires -Version 7
<#
.SYNOPSIS
    Link this repo's common/ and windows/ configs into their Windows locations.

.DESCRIPTION
    The Windows counterpart of linux/bootstrap.sh's stow step. Windows apps
    keep config in different places than on Linux (%APPDATA%,
    %LOCALAPPDATA%, Documents), so each link is listed below instead of
    mirroring $HOME.

    Folders become junctions; files become symbolic links (needs Developer
    Mode, which allows them without admin). A real file or folder already at
    a target is moved aside to <name>.pre-dotfiles first. Safe to re-run.
    Every link is read back at the end; exits 1 if any is wrong.

.EXAMPLE
    ~/dotfiles/windows/install.ps1 -DryRun   # show what would change
    ~/dotfiles/windows/install.ps1
#>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$docs = [Environment]::GetFolderPath('MyDocuments')

# Repo path (relative) -> where Windows looks for it.
$links = [ordered]@{
    # ---- common/: shared with Linux and macOS
    'common/nvim/.config/nvim'                           = "$env:LOCALAPPDATA\nvim"
    'common/starship/.config/starship.toml'              = "$HOME\.config\starship.toml"
    'common/bat/.config/bat/config'                      = "$env:APPDATA\bat\config"
    'common/bat/.config/bat/themes'                      = "$env:APPDATA\bat\themes"
    'common/glow/.config/glow'                           = "$HOME\.config\glow"   # $GLOW_STYLE path
    'common/glow/.config/glow/glow.yml'                  = "$env:APPDATA\glow\glow.yml"
    'common/fastfetch/.config/fastfetch'                 = "$HOME\.config\fastfetch"
    'common/lazygit/.config/lazygit/config.yml'          = "$env:LOCALAPPDATA\lazygit\config.yml"
    'common/mise/.config/mise/config.toml'               = "$HOME\.config\mise\config.toml"
    'common/git/.config/git/ignore'                      = "$HOME\.config\git\ignore"
    'common/git/.config/git/common.gitconfig'            = "$HOME\.config\git\common.gitconfig"
    'common/claude/.claude/themes/github-dark-colorblind.json' = "$HOME\.claude\themes\github-dark-colorblind.json"
    # ---- windows/: this OS only
    'windows/git/.gitconfig'                             = "$HOME\.gitconfig"
    'windows/powershell/Microsoft.PowerShell_profile.ps1' = "$docs\PowerShell\Microsoft.PowerShell_profile.ps1"
    'windows/gitbash/.bashrc'                            = "$HOME\.bashrc"
    'windows/gitbash/.bash_profile'                      = "$HOME\.bash_profile"
    'windows/gitbash/.config/gitbash'                    = "$HOME\.config\gitbash"
    'windows/gitbash/.minttyrc'                          = "$HOME\.minttyrc"   # Start Menu Git Bash window
    'windows/claude/.claude/CLAUDE.md'                   = "$HOME\.claude\CLAUDE.md"
}

function Get-LinkTarget([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if (-not $item -or -not $item.LinkType) { return $null }
    [IO.Path]::GetFullPath($item.LinkTarget, (Split-Path $Path))
}

$devMode = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' -ErrorAction SilentlyContinue).AllowDevelopmentWithoutDevLicense
if ($devMode -ne 1 -and -not $DryRun) {
    throw 'File symlinks need Developer Mode: Settings > System > For developers > Developer Mode.'
}

foreach ($rel in $links.Keys) {
    $source = [IO.Path]::GetFullPath((Join-Path $repo $rel))
    $target = $links[$rel]
    if (-not (Test-Path -LiteralPath $source)) { Write-Warning "missing in repo: $rel"; continue }
    if ((Get-LinkTarget $target) -eq $source) { continue }   # already right

    $existing = Get-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
    if ($DryRun) {
        $what = if (-not $existing) { 'create' } elseif ($existing.LinkType) { 'relink' } else { 'back up + link' }
        '{0,-15} {1}' -f $what, $target
        continue
    }

    if ($existing.LinkType) {
        $existing.Delete()   # removes the link only, never what it points at
    } elseif ($existing) {
        $backup = "$target.pre-dotfiles"
        if (Test-Path -LiteralPath $backup) { $backup += '-' + (Get-Date -Format 'yyyyMMdd-HHmmss') }
        Move-Item -LiteralPath $target $backup
        "backed up       $target -> $backup"
    }
    $null = New-Item -ItemType Directory -Force (Split-Path $target)
    $type = if (Test-Path -LiteralPath $source -PathType Container) { 'Junction' } else { 'SymbolicLink' }
    $null = New-Item -ItemType $type -Path $target -Target $source
    '{0,-15} {1}' -f "linked ($type)", $target
}

if ($DryRun) { 'dry run: nothing changed'; return }

if (Get-Command bat -ErrorAction SilentlyContinue) {
    bat cache --build | Out-Null   # registers the custom bat/delta theme
}

# ---- verify: read every link back
$bad = 0
foreach ($rel in $links.Keys) {
    $source = [IO.Path]::GetFullPath((Join-Path $repo $rel))
    if ((Get-LinkTarget $links[$rel]) -ne $source) { "✗ not linked: $($links[$rel])"; $bad++ }
}
if ($bad) { exit 1 }
"✓ all $($links.Count) links point into $repo"
