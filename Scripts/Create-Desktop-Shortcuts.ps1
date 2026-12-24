# Creates desktop shortcuts for both Deceive launchers.
# Keep this script in the same folder as Deceive-LoL.exe and Deceive-TFT.exe.
# Run it by right-clicking the file and selecting "Run with PowerShell".

[CmdletBinding()]
param(
    [string]$LauncherFolder = $PSScriptRoot
)

$ErrorActionPreference = "Stop"
$completed = $false

try {
    Write-Host ""
    Write-Host "Deceive Launchers - Desktop Shortcut Setup" -ForegroundColor Cyan
    Write-Host "------------------------------------------" -ForegroundColor Cyan
    Write-Host ""

    if ([string]::IsNullOrWhiteSpace($LauncherFolder)) {
        $LauncherFolder = (Get-Location).Path
    }

    if (-not (Test-Path -LiteralPath $LauncherFolder -PathType Container)) {
        throw "Launcher folder does not exist: '$LauncherFolder'."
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

    # Validate both launchers before creating either shortcut.
    foreach ($launcher in $launchers) {
        $target = Join-Path $LauncherFolder $launcher.File
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            throw "Could not find $($launcher.File) in '$LauncherFolder'. Make sure this script is beside both launcher EXEs."
        }
    }

    $shell = New-Object -ComObject WScript.Shell

    foreach ($launcher in $launchers) {
        $target = (Resolve-Path -LiteralPath (Join-Path $LauncherFolder $launcher.File)).Path
        $shortcutPath = Join-Path $desktop ($launcher.Name + ".lnk")
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $target
        $shortcut.WorkingDirectory = $LauncherFolder
        $shortcut.IconLocation = "$target,0"
        $shortcut.Save()

        Write-Host "Created: $($launcher.Name)" -ForegroundColor Green
    }

    $completed = $true
    Write-Host ""
    Write-Host "Both desktop shortcuts were created successfully." -ForegroundColor Green
}
catch {
    Write-Host ""
    Write-Host "Shortcut creation failed:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow
}
finally {
    if ($null -ne $shell) {
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
    }

    Write-Host ""
    if ($completed) {
        Write-Host "Press Enter to close this window." -ForegroundColor Cyan
    }
    else {
        Write-Host "No further changes will be made. Check the error above." -ForegroundColor Yellow
        Write-Host "Press Enter to close this window." -ForegroundColor Cyan
    }

    [void](Read-Host)
}
