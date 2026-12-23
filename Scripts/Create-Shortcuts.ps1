[CmdletBinding()]
param(
    [ValidateSet("Deceive", "Original")]
    [string]$Naming = "Deceive",

    [string]$LauncherFolder
)

$ErrorActionPreference = "Stop"

# When run from the extracted ZIP, use the script's own folder.
# When pasted into an interactive PowerShell window, use the current folder.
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

$launchers = @(
    [pscustomobject]@{
        File = "Deceive-LoL.exe"
        Name = if ($Naming -eq "Deceive") { "Deceive League of Legends" } else { "League of Legends" }
    }
    [pscustomobject]@{
        File = "Deceive-TFT.exe"
        Name = if ($Naming -eq "Deceive") { "Deceive Teamfight Tactics" } else { "Teamfight Tactics" }
    }
)

foreach ($launcher in $launchers) {
    $target = Join-Path $LauncherFolder $launcher.File

    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        throw "Could not find $($launcher.File) in '$LauncherFolder'. Make sure you extracted the ZIP and kept this script beside both launcher EXEs."
    }
}

try {
    $shell = New-Object -ComObject WScript.Shell
}
catch {
    throw "Windows shortcut creation is unavailable. Run this script in Windows PowerShell on Windows. Details: $($_.Exception.Message)"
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
