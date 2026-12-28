<#
.SYNOPSIS
  Copy Age of Empires IV keybinding profiles and game settings between this repo and the game.
.EXAMPLE
  .\keymap.ps1 save      # game -> repo (then commit and push yourself)
.EXAMPLE
  .\keymap.ps1 install   # git pull, back up the game's profiles, repo -> game
.EXAMPLE
  .\keymap.ps1 install -Settings   # same, plus the game settings (graphics, audio, mouse, UI)
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidateSet('save', 'install')]
    [string]$Command,

    # install only: settings include PC-specific values such as resolution. save always stores them.
    [switch]$Settings,

    [string]$GameDir = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Age of Empires IV\keyBindingProfiles')
)

$ErrorActionPreference = 'Stop'

$settingsName = 'configuration_system.lua'

function Get-KeyProfile([string]$Dir) {
    $profiles = @(Get-ChildItem -LiteralPath $Dir -Filter '*.rkp' -File)
    if ($profiles.Count -eq 0) { throw "No .rkp profiles in $Dir" }
    $profiles
}

function Copy-ChangedFile([IO.FileInfo[]]$Files, [string]$To, [string]$BackupDir) {
    foreach ($source in $Files) {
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

# The game keeps its settings file one level above the profile folder.
$settingsDir = Split-Path $GameDir -Parent
$gameRunning = [bool](Get-Process -Name 'RelicCardinal' -ErrorAction SilentlyContinue)

if ($Command -eq 'save') {
    if ($gameRunning) { Write-Warning 'AoE4 is running: changes it has not written to disk yet will be missed.' }
    Copy-ChangedFile -Files (Get-KeyProfile $GameDir) -To $PSScriptRoot

    $gameSettings = Join-Path $settingsDir $settingsName
    if (Test-Path -LiteralPath $gameSettings) {
        Copy-ChangedFile -Files (Get-Item -LiteralPath $gameSettings) -To $PSScriptRoot
    } else {
        Write-Warning "Settings not saved, file not found: $gameSettings"
    }

    git -C $PSScriptRoot status --short
    return
}

if ($gameRunning) { throw 'AoE4 is running and may overwrite the files. Close it, then run install again.' }

git -C $PSScriptRoot pull --ff-only
if ($LASTEXITCODE -ne 0) { throw 'git pull failed, nothing installed.' }

# Kept beside the profile folder so the game does not list backups as profiles.
$backupDir = Join-Path $settingsDir "keyBindingProfiles-backup\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-ChangedFile -Files (Get-KeyProfile $PSScriptRoot) -To $GameDir -BackupDir $backupDir

if ($Settings) {
    $repoSettings = Get-Item -LiteralPath (Join-Path $PSScriptRoot $settingsName)
    Copy-ChangedFile -Files $repoSettings -To $settingsDir -BackupDir $backupDir
}
