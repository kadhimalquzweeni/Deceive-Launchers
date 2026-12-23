$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root "dist"
$portable = Join-Path $dist "Deceive-Launchers-Portable"
$deceiveCommit = "18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925"
$tempRoot = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { $env:TEMP }
$deceiveSource = Join-Path $tempRoot "Deceive-source"

if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Path $dist | Out-Null

if (Test-Path $deceiveSource) { Remove-Item $deceiveSource -Recurse -Force }

Write-Host "Checking out the pinned upstream Deceive source..." -ForegroundColor Cyan
git clone --quiet --no-checkout https://github.com/molenzwiebel/Deceive.git $deceiveSource
if ($LASTEXITCODE -ne 0) { throw "Could not clone the Deceive source repository." }

git -C $deceiveSource checkout --quiet $deceiveCommit
if ($LASTEXITCODE -ne 0) { throw "Could not check out Deceive commit $deceiveCommit." }

$deceiveSolution = Join-Path $deceiveSource "Deceive.sln"
Write-Host "Restoring and building Deceive..." -ForegroundColor Cyan
nuget restore $deceiveSolution
if ($LASTEXITCODE -ne 0) { throw "Deceive NuGet restore failed." }

msbuild $deceiveSolution /m /p:Configuration=Release /v:minimal
if ($LASTEXITCODE -ne 0) { throw "Building the original Deceive application failed." }

$deceiveExe = Get-ChildItem (Join-Path $deceiveSource "Deceive/bin/Release") -Filter "Deceive.exe" -File -Recurse |
    Select-Object -First 1
$deceiveLicense = Join-Path $deceiveSource "LICENSE"
if (-not $deceiveExe) { throw "The Deceive build did not produce Deceive.exe." }
if (-not (Test-Path $deceiveLicense)) { throw "The upstream Deceive GPL-3.0 license file was not found." }

# Build the two standalone executables with the Deceive payload embedded.
foreach ($name in @("Deceive-LoL", "Deceive-TFT")) {
    $project = Join-Path $root "Launchers/$name/$name.csproj"
    $publishArgs = @(
        "publish", $project, "-c", "Release", "-r", "win-x64",
        "--self-contained", "true",
        "-p:PublishSingleFile=true",
        "-p:IncludeNativeLibrariesForSelfExtract=true",
        "-p:DebugType=None", "-p:DebugSymbols=false",
        "-p:DeceivePayloadPath=$($deceiveExe.FullName)",
        "-p:DeceiveLicensePath=$deceiveLicense",
        "-o", $dist
    )
    Write-Host "Publishing standalone $name.exe..." -ForegroundColor Cyan
    & dotnet @publishArgs
    if ($LASTEXITCODE -ne 0) { throw "Publishing standalone $name failed." }
    if (-not (Test-Path (Join-Path $dist "$name.exe"))) { throw "Standalone output missing: $name.exe" }
}

# Build lightweight launchers without embedded Deceive for the combined ZIP.
New-Item -ItemType Directory -Path $portable | Out-Null
foreach ($name in @("Deceive-LoL", "Deceive-TFT")) {
    $project = Join-Path $root "Launchers/$name/$name.csproj"
    $output = Join-Path $portable "$name.exe"
    Write-Host "Publishing portable $name.exe (shared Deceive payload)..." -ForegroundColor Cyan
    dotnet publish $project -c Release -r win-x64 --self-contained true `
        -p:PublishSingleFile=true `
        -p:IncludeNativeLibrariesForSelfExtract=true `
        -p:DebugType=None -p:DebugSymbols=false `
        -o $portable
    if ($LASTEXITCODE -ne 0) { throw "Publishing portable $name failed." }
    if (-not (Test-Path $output)) { throw "Portable output missing: $name.exe" }
}

$sharedPayload = Join-Path $portable "Deceive"
New-Item -ItemType Directory -Path $sharedPayload | Out-Null
Copy-Item $deceiveExe.FullName (Join-Path $sharedPayload "Deceive.exe")
Copy-Item $deceiveLicense (Join-Path $sharedPayload "Deceive-GPL-3.0.txt")

@'
Deceive Launchers — Portable bundle

Run Deceive-LoL.exe for League of Legends or Deceive-TFT.exe for Teamfight Tactics.
Both launchers use the single shared copy of Deceive in the Deceive folder.
Keep the Deceive folder beside the launcher executables. No separate Deceive
installation is required.

To create desktop shortcuts, run Create-Shortcuts.ps1. Use -Naming Deceive
(default) or -Naming Original to choose the shortcut names.

Deceive is distributed under GNU GPL v3.0. Its unmodified source revision is:
https://github.com/molenzwiebel/Deceive/tree/18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925
The accompanying Deceive-GPL-3.0.txt file contains the license.
'@ | Set-Content -Path (Join-Path $portable "README.txt") -Encoding utf8

# Include the shortcut helper in the portable bundle.
@'
[CmdletBinding()]
param(
    [ValidateSet("Deceive", "Original")]
    [string]$Naming = "Deceive",

    [string]$LauncherFolder = $PSScriptRoot
)

$ErrorActionPreference = "Stop"

$desktop = [Environment]::GetFolderPath("Desktop")
$shell = New-Object -ComObject WScript.Shell

$launchers = @(
    @{
        File = "Deceive-LoL.exe"
        Name = if ($Naming -eq "Deceive") { "Deceive League of Legends" } else { "League of Legends" }
    },
    @{
        File = "Deceive-TFT.exe"
        Name = if ($Naming -eq "Deceive") { "Deceive Teamfight Tactics" } else { "Teamfight Tactics" }
    }
)

foreach ($launcher in $launchers) {
    $target = Join-Path $LauncherFolder $launcher.File

    if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
        Write-Warning "Launcher not found: $target"
        continue
    }

    $shortcutPath = Join-Path $desktop "$($launcher.Name).lnk"
    $shortcut = $shell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = (Resolve-Path -LiteralPath $target).Path
    $shortcut.WorkingDirectory = (Resolve-Path -LiteralPath $LauncherFolder).Path
    $shortcut.IconLocation = "$target,0"
    $shortcut.Save()

    Write-Host "Created: $shortcutPath" -ForegroundColor Green
}
'@ | Set-Content -Path (Join-Path $portable "Create-Shortcuts.ps1") -Encoding utf8

$portableZip = Join-Path $dist "Deceive-Launchers-Portable-win-x64.zip"
Compress-Archive -Path (Join-Path $portable "*") -DestinationPath $portableZip -CompressionLevel Optimal
if (-not (Test-Path $portableZip)) { throw "Portable ZIP was not created." }

Write-Host "Standalone EXEs and shared-payload portable ZIP are ready in $dist" -ForegroundColor Green
