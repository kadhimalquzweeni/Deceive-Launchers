$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root "dist"
$deceiveCommit = "18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925"
$tempRoot = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { $env:TEMP }`n$deceiveSource = Join-Path $tempRoot "Deceive-source"

if (Test-Path $dist) {
    Remove-Item $dist -Recurse -Force
}
New-Item -ItemType Directory -Path $dist | Out-Null

if (Test-Path $deceiveSource) {
    Remove-Item $deceiveSource -Recurse -Force
}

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

foreach ($name in @("Deceive-LoL", "Deceive-TFT")) {
    $project = Join-Path $root "Launchers/$name/$name.csproj"
    $output = Join-Path $dist "$name.exe"

    Write-Host "Publishing standalone $name.exe..." -ForegroundColor Cyan
    $publishArgs = @(
        "publish", $project,
        "-c", "Release",
        "-r", "win-x64",
        "--self-contained", "true",
        "-p:PublishSingleFile=true",
        "-p:IncludeNativeLibrariesForSelfExtract=true",
        "-p:DebugType=None",
        "-p:DebugSymbols=false",
        "-p:DeceivePayloadPath=$($deceiveExe.FullName)",
        "-p:DeceiveLicensePath=$deceiveLicense",
        "-o", $dist
    )

    & dotnet @publishArgs
    if ($LASTEXITCODE -ne 0) { throw "Publishing $name failed." }

    $publishedExe = Join-Path $dist "$name.exe"
    if (-not (Test-Path $publishedExe)) { throw "Expected output was not created: $publishedExe" }
}

Write-Host "Standalone launchers are ready in $dist" -ForegroundColor Green
