[CmdletBinding()]
param(
    [string]$LauncherFolder = $PSScriptRoot
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($LauncherFolder)) {
    $LauncherFolder = (Get-Location).Path
}

$LauncherFolder = (Resolve-Path -LiteralPath $LauncherFolder -ErrorAction Stop).Path
$desktop = [Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)

if ([string]::IsNullOrWhiteSpace($desktop) -or -not (Test-Path -LiteralPath $desktop -PathType Container)) {
    throw "Could not find the Windows Desktop folder."
}

$launchers = @(
    [pscustomobject]@{ File = "Deceive-LoL.exe"; Name = "Deceive League of Legends" }
    [pscustomobject]@{ File = "Deceive-TFT.exe"; Name = "Deceive Teamfight Tactics" }
)

# Check both launchers exist before creating either shortcut.
foreach ($launcher in $launchers) {
    $target = Join-Path $LauncherFolder $launcher.File
    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        throw "Could not find $($launcher.File) in '$LauncherFolder'. Keep this script beside both launcher EXEs."
    }
}

try {
    $shell = New-Object -ComObject WScript.Shell
}
catch {
    throw "Windows shortcut creation is unavailable. Run this script on Windows. Details: $($_.Exception.Message)"
}

foreach ($launcher in $launchers) {
    $target = (Resolve-Path -LiteralPath (Join-Path $LauncherFolder $launcher.File)).Path
    $shortcutPath = Join-Path $desktop ($launcher.Name + ".lnk")
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $target
    $shortcut.WorkingDirectory = $LauncherFolder
    $shortcut.IconLocation = "$target,0"
    $shortcut.Save()
    Write-Host "Created: $shortcutPath" -ForegroundColor Green
}

Write-Host "Both desktop shortcuts were created successfully." -ForegroundColor Cyan
