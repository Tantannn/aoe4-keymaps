<#
.SYNOPSIS
  Copy Age of Empires IV keybinding profiles between this repo and the game.
.EXAMPLE
  .\keymap.ps1 save      # game -> repo (then commit and push yourself)
.EXAMPLE
  .\keymap.ps1 install   # git pull, back up the game's profiles, repo -> game
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('save', 'install')]
    [string]$Command,

    [string]$GameDir = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Age of Empires IV\keyBindingProfiles')
)

$ErrorActionPreference = 'Stop'

function Copy-ChangedProfile([string]$From, [string]$To, [string]$BackupDir) {
    $profiles = @(Get-ChildItem -LiteralPath $From -Filter '*.rkp' -File)
    if ($profiles.Count -eq 0) { throw "No .rkp profiles in $From" }

    foreach ($source in $profiles) {
        $target = Join-Path $To $source.Name
        if (Test-Path -LiteralPath $target) {
            if ((Get-FileHash -LiteralPath $source.FullName).Hash -eq (Get-FileHash -LiteralPath $target).Hash) {
                Write-Host "same    $($source.Name)"
                continue
            }
            if ($BackupDir) {
                New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
                Copy-Item -LiteralPath $target -Destination $BackupDir
                Write-Host "backup  $(Join-Path $BackupDir $source.Name)"
            }
        }
        Copy-Item -LiteralPath $source.FullName -Destination $target
        Write-Host "copied  $($source.Name)"
    }
}

if (-not (Test-Path -LiteralPath $GameDir)) {
    throw "Game profile folder not found: $GameDir. Start the game once, or pass -GameDir."
}

$gameRunning = [bool](Get-Process -Name 'RelicCardinal' -ErrorAction SilentlyContinue)

if ($Command -eq 'save') {
    if ($gameRunning) { Write-Warning 'AoE4 is running: changes it has not written to disk yet will be missed.' }
    Copy-ChangedProfile -From $GameDir -To $PSScriptRoot
    git -C $PSScriptRoot status --short
    return
}

if ($gameRunning) { throw 'AoE4 is running and may overwrite the profiles. Close it, then run install again.' }

git -C $PSScriptRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'git pull failed, nothing installed.' }

# Kept beside the profile folder so the game does not list backups as profiles.
$backupDir = Join-Path (Split-Path $GameDir -Parent) "keyBindingProfiles-backup\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-ChangedProfile -From $PSScriptRoot -To $GameDir -BackupDir $backupDir
