[CmdletBinding()]
param(
    [ValidateSet("Deceive", "Original")]
    [string]$Naming = "Deceive",

    [string]$LauncherFolder
)

$ErrorActionPreference = "Stop"

# Use the script's folder when run from the ZIP, or the current folder if pasted.
if ([string]::IsNullOrWhiteSpace($LauncherFolder)) {
    if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $LauncherFolder = $PSScriptRoot
    }
    else {
        $LauncherFolder = (Get-Location).Path
    }
}

$LauncherFolder = (Resolve-Path -LiteralPath $LauncherFolder -ErrorAction Stop).Path
$desktop = [Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)

if ([string]::IsNullOrWhiteSpace($desktop) -or -not (Test-Path -LiteralPath $desktop -PathType Container)) {
    throw "Could not find the Windows Desktop folder."
}

if ($Naming -eq "Deceive") {
    $leagueName = "Deceive League of Legends"
    $tftName = "Deceive Teamfight Tactics"
}
else {
    $leagueName = "League of Legends"
    $tftName = "Teamfight Tactics"
}

$launchers = @(
    [pscustomobject]@{ File = "Deceive-LoL.exe"; Name = $leagueName }
    [pscustomobject]@{ File = "Deceive-TFT.exe"; Name = $tftName }
)

# Validate both files before creating either shortcut.
foreach ($launcher in $launchers) {
    $target = Join-Path $LauncherFolder $launcher.File
    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        throw "Could not find $($launcher.File) in '$LauncherFolder'. Extract the ZIP and keep this script beside both launcher EXEs."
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
