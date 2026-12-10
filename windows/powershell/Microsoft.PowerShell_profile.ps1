# ============================================================
# 1. Environment
# ============================================================

$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'
$env:GLOW_STYLE = "$HOME\.config\glow\github-dark-deutan.json"

$env:EZA_COLORS = @(
    'di=38;2;88;166;255', 'ln=38;2;57;197;207', 'ex=38;2;87;171;90',
    'ur=38;2;201;209;217', 'uw=38;2;210;153;34', 'ux=38;2;88;166;255',
    'gr=38;2;118;131;144', 'gw=38;2;210;153;34', 'gx=38;2;88;166;255',
    'tr=38;2;118;131;144', 'tw=38;2;210;153;34', 'tx=38;2;88;166;255',
    'uu=38;2;201;209;217', 'gu=38;2;118;131;144', 'da=38;2;118;131;144',
    'sn=38;2;210;153;34', 'sb=38;2;201;209;217', 'xx=38;2;255;123;114'
) -join ':'

# ============================================================
# 2. PSReadLine: history, keys, autosuggest, highlighting
# ============================================================

Set-PSReadLineOption -EditMode Emacs `
    -MaximumHistoryCount 10000 -HistoryNoDuplicates `
    -PredictionSource History -PredictionViewStyle InlineView `
    -BellStyle None `
    -AddToHistoryHandler { param($line) -not $line.StartsWith(' ') } `
    -Colors @{
        Command          = "`e[1;38;2;87;171;90m"     # #57AB5A bold
        Keyword          = "`e[38;2;83;155;245m"      # #539BF5
        Parameter        = "`e[38;2;83;155;245m"
        String           = "`e[38;2;198;144;38m"      # #C69026
        Operator         = "`e[38;2;86;212;221m"      # #56D4DD
        Number           = "`e[38;2;86;212;221m"
        Variable         = "`e[38;2;152;110;226m"     # #986EE2
        Type             = "`e[38;2;205;217;229m"     # #CDD9E5
        Member           = "`e[38;2;205;217;229m"
        Default          = "`e[38;2;173;186;199m"     # #ADBAC7
        Comment          = "`e[38;2;118;131;144m"     # #768390
        Error            = "`e[1;38;2;229;83;75m"     # #E5534B bold
        InlinePrediction = "`e[38;2;84;93;104m"       # #545D68
        Selection        = "`e[48;2;55;62;71m"        # #373E47
    }

Set-PSReadLineKeyHandler -Key UpArrow        -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow      -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key Tab            -Function MenuComplete
Set-PSReadLineKeyHandler -Key Ctrl+RightArrow -Function ForwardWord
Set-PSReadLineKeyHandler -Key Ctrl+LeftArrow  -Function BackwardWord

# ============================================================
# 3. Aliases (built-ins that clash: ls, gc, gp, gl, diff, md)
# ============================================================

foreach ($a in 'ls', 'gc', 'gp', 'gl', 'diff', 'md') {
    Remove-Item "alias:$a" -Force -ErrorAction SilentlyContinue
}

# Get-Command scans PATH (~15 ms each); a file check is near-free.
$wingetLinks = "$env:LOCALAPPDATA\Microsoft\WinGet\Links"

if ([IO.File]::Exists("$wingetLinks\eza.exe")) {
    function ls { eza --icons=auto @args }
    function ll { eza -la --icons=auto @args }
    function la { eza -a --icons=auto @args }
    function lt { eza --tree --level=2 --icons=auto @args }
}

Set-Alias c bat
function rgrep { rg --smart-case --hyperlink-format=default @args }
function md { New-Item -ItemType Directory -Force @args | Out-Null }
function path { $env:PATH -split ';' }
function ff { Clear-Host; fastfetch; $null = [Console]::ReadKey($true) }
function sshsafe {
    ssh -o IdentitiesOnly=yes -o PubkeyAuthentication=yes -o PasswordAuthentication=no @args
}
function ports {
    Get-NetTCPConnection -State Listen | Sort-Object LocalPort |
        Select-Object LocalAddress, LocalPort,
            @{ n = 'Process'; e = { (Get-Process -Id $_.OwningProcess).ProcessName } }
}

function myip([string]$v) {
    switch ($v) {
        '4'     { (curl.exe -4 -fsS https://ifconfig.me) }
        '6'     { (curl.exe -6 -fsS https://ifconfig.me) }
        ''      {
            "IPv4: $((curl.exe -4 -fsS https://ifconfig.me 2>$null) ?? 'unavailable')"
            "IPv6: $((curl.exe -6 -fsS https://ifconfig.me 2>$null) ?? 'unavailable')"
        }
        default { 'usage: myip [4|6]' }
    }
}

function ipinfo([string]$ip) {
    $tokenFile = "$HOME\.config\ipinfo\token"
    if (-not (Test-Path $tokenFile)) { Write-Error "ipinfo token not found: $tokenFile"; return }
    $token = (Get-Content $tokenFile -Raw).Trim()
    Invoke-RestMethod "https://ipinfo.io/$ip" -Headers @{ Authorization = "Bearer $token" }
}

# ============================================================
# 4. Git
# ============================================================

function gs { git status @args }
function ga { git add @args }
function gc { git commit @args }
function gp { git push @args }
function gl { git log --oneline --graph --decorate @args }

# Usage: gnew <branch-name> <commit-message>
function gnew {
    if ($args.Count -lt 2) { 'usage: gnew <branch-name> <commit-message>'; return }
    $branch, $rest = $args
    $message = $rest -join ' '

    # Commit what's staged; if nothing is, stage tracked changes only.
    git diff --cached --quiet
    if ($LASTEXITCODE -eq 0) {
        git add -u; if ($LASTEXITCODE) { return }
        git diff --cached --quiet
        if ($LASTEXITCODE -eq 0) {
            Write-Error 'gnew: nothing to commit (stage new files with git add first)'; return
        }
    }

    git switch -c $branch && git commit -m $message &&
        git push -u origin $branch && gh pr create --fill
}

# ============================================================
# 5. Runtime initializations (cached)
# ============================================================

# starship and zoxide print their init scripts on every launch (~150 ms
# together). Keep them in $env:LOCALAPPDATA\pwsh-init and regenerate only
# when the exe is newer than the cache (i.e. after an upgrade). Delete
# that folder to force a refresh.
#
# mise needs nothing here: %LOCALAPPDATA%\mise\shims is on the user PATH
# (shims mode, like `mise activate --shims` in .zshrc).
function Get-InitCache([string]$Name, [string]$Exe, [string[]]$InitArgs) {
    if (-not [IO.File]::Exists($Exe)) { return }
    $real = [IO.FileInfo]::new($Exe).LinkTarget          # WinGet\Links are symlinks
    if ($real -and -not [IO.Path]::IsPathRooted($real)) { $real = Join-Path (Split-Path $Exe) $real }
    $file = "$env:LOCALAPPDATA\pwsh-init\$Name.ps1"
    # A missing cache file reports 1601-01-01, so it is always regenerated.
    if ([IO.File]::GetLastWriteTimeUtc($file) -lt [IO.File]::GetLastWriteTimeUtc(($real ?? $Exe))) {
        $null = [IO.Directory]::CreateDirectory((Split-Path $file))
        & $Exe @InitArgs | Out-String | Set-Content $file -Encoding utf8
    }
    $file
}

# Dot-sourced here, not inside the function, so the definitions are global.
$init = Get-InitCache starship "$env:ProgramFiles\starship\bin\starship.exe" init, powershell, --print-full-init
if ($init) { . $init }
$init = Get-InitCache zoxide "$wingetLinks\zoxide.exe" init, powershell
if ($init) { . $init }
Remove-Variable init

# PSFzf costs ~150 ms to import, so it loads on the first Ctrl+t / Ctrl+r.
function Import-PSFzfOnce { if (-not (Get-Module PSFzf)) { Import-Module PSFzf -Global } }
Set-PSReadLineKeyHandler -Chord Ctrl+t -BriefDescription 'fzf: insert path' -ScriptBlock {
    Import-PSFzfOnce; Invoke-FzfPsReadlineHandlerProvider
}
Set-PSReadLineKeyHandler -Chord Ctrl+r -BriefDescription 'fzf: history' -ScriptBlock {
    Import-PSFzfOnce; Invoke-FzfPsReadlineHandlerHistory
}

# Overrides zoxide's built-in zi to add the eza tree preview.
function zi {
    $dir = zoxide query -l | fzf --preview 'eza --tree --level=2 --icons=auto {}'
    if ($dir) { Set-Location $dir }
}

# ============================================================
# 6. Startup time
# ============================================================

# Like .zshrc: on the first prompt, print the time from process start,
# then put the real prompt back.
$global:__realPrompt = $function:prompt
function global:prompt {
    $function:global:prompt = $global:__realPrompt
    Remove-Variable __realPrompt -Scope Global
    $ms = [int]([datetime]::Now - [Diagnostics.Process]::GetCurrentProcess().StartTime).TotalMilliseconds
    Write-Host "started in $ms ms" -ForegroundColor DarkGray
    & $function:global:prompt
}
