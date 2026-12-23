# Deceive Launchers

Two standalone Windows launchers for appearing offline in **League of Legends** and **Teamfight Tactics**.

| Download | Starts |
|---|---|
| `Deceive-LoL.exe` | League of Legends |
| `Deceive-TFT.exe` | Teamfight Tactics |

## Download and use

1. Open the repository's [Releases](https://github.com/kadhimalquzweeni/Deceive-Launchers/releases) page.
2. Download either `Deceive-LoL.exe` or `Deceive-TFT.exe`.
3. Run the executable. You do **not** need to download or install Deceive separately.

Each launcher is a self-contained, single-file Windows x64 executable. It contains the original Deceive application and the .NET 10 launcher runtime. On first run, it extracts Deceive into:

```
%LOCALAPPDATA%\Deceive-Launchers\1.18.0-18629fdd\
```

It then starts Deceive with the correct game selection. The extracted files are managed automatically; there is no separate setup wizard or Deceive installer.

## Build

Requirements: Windows, .NET 10 SDK, Visual Studio Build Tools/MSBuild, and NuGet.

Run from PowerShell:

```powershell
./Scripts/Build-All.ps1
```

The script checks out the pinned upstream Deceive source revision, builds it, embeds its executable and GPL license into each launcher, and publishes the two standalone executables into `dist/`.

GitHub Actions builds the launchers on pushes to `master`. When you publish a GitHub Release with a version tag such as `v1.0.0`, the release workflow builds the launchers and automatically attaches exactly the two executables.

## Custom icons

Upload multi-resolution `.ico` files into [Assets/Icons](Assets/Icons/) using these exact names:

- `Deceive-LoL.ico`
- `Deceive-TFT.ico`

The icons are embedded into their matching launcher executables when present.

## Deceive and licensing

Deceive is an independent open-source project by [molenzwiebel](https://github.com/molenzwiebel/Deceive), licensed under the GNU General Public License v3.0. This repository builds and redistributes an unmodified Deceive binary from pinned source revision [18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925](https://github.com/molenzwiebel/Deceive/tree/18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925). The GPL license text is embedded in each launcher and written beside the extracted Deceive executable.

The launchers have their own Windows executable icons. Deceive itself continues to own its notification-area icon and process.
