$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$solution = Join-Path $root "Deceive-Launchers.slnx"
$dist = Join-Path $root "dist"

$launchers = @("Deceive-LoL", "Deceive-TFT", "Deceive-VALORANT", "Deceive-LoR")

if (Test-Path $dist) {
    Remove-Item $dist -Recurse -Force
}
New-Item -ItemType Directory -Path $dist | Out-Null

dotnet restore $solution
if ($LASTEXITCODE -ne 0) { throw "Solution restore failed." }

foreach ($name in $launchers) {
    $project = Join-Path $root "Launchers/$name/$name.csproj"
    $output = Join-Path $dist $name

    Write-Host "Publishing $name..." -ForegroundColor Cyan
    dotnet publish $project -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=None -p:DebugSymbols=false -o $output
    if ($LASTEXITCODE -ne 0) { throw "Publishing $name failed." }
}

Write-Host "All launchers were published to $dist" -ForegroundColor Green
