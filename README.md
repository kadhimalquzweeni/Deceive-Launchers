# Deceive Launchers

Windows x64 launchers for appearing offline in **League of Legends** and **Teamfight Tactics**.

## Downloads

| Download | Starts / contains |
|---|---|
| `Deceive-LoL.exe` | Standalone League of Legends launcher with Deceive included |
| `Deceive-TFT.exe` | Standalone Teamfight Tactics launcher with Deceive included |
| `Deceive-Launchers-Portable-win-x64.zip` | Both lightweight launchers and one shared Deceive copy |

## Use the standalone launchers

1. Open the repository's [Releases](https://github.com/kadhimalquzweeni/Deceive-Launchers/releases) page.
2. Download `Deceive-LoL.exe` or `Deceive-TFT.exe`.
3. Run the executable. No separate Deceive installation is required.

Each standalone launcher is a self-contained, single-file Windows x64 executable. On first run, it extracts its embedded Deceive payload into:

```
%LOCALAPPDATA%\Deceive-Launchers\1.18.0-18629fdd\
```

## Use the portable ZIP

1. Download and extract `Deceive-Launchers-Portable-win-x64.zip`.
2. Keep the two launcher executables and the `Deceive` folder together.
3. Run `Deceive-LoL.exe` for League of Legends or `Deceive-TFT.exe` for Teamfight Tactics.

The portable ZIP contains only one copy of `Deceive.exe`, shared by both launchers. It also includes `Create-Desktop-Shortcuts.ps1`, which creates desktop shortcuts named “Deceive League of Legends” and “Deceive Teamfight Tactics”. It creates both shortcuts automatically; no prompt or command-line options are needed. Keep the launchers beside the `Deceive` folder.

## Repository layout

```text
.github/workflows/       GitHub Actions build and release workflow
Assets/Icons/             Launcher application icons
Launchers/Deceive-LoL/    League of Legends launcher project
Launchers/Deceive-TFT/    Teamfight Tactics launcher project
Shared/Launcher.Core/     Shared launcher and Deceive integration code
Scripts/                  Build and desktop-shortcut PowerShell scripts
Deceive-Launchers.slnx    Visual Studio solution
README.md                 Project overview and usage instructions
```

Build output is generated locally in `dist/` and is not part of the source tree.

## Build

Requirements: Windows, .NET 10 SDK, Visual Studio Build Tools/MSBuild, and NuGet.

Run from PowerShell:

```powershell
./Scripts/Build-All.ps1
```

The script checks out and builds a pinned upstream Deceive source revision. It produces the two standalone executables and a portable ZIP containing two launchers plus one shared Deceive payload. GitHub Actions builds these assets on pushes to `master` and attaches them to a published GitHub Release.

## Custom icons

The launcher projects use the supplied multi-resolution icons in [Assets/Icons](Assets/Icons/).

## Deceive and licensing

Deceive is an independent open-source project by [molenzwiebel](https://github.com/molenzwiebel/Deceive), licensed under the GNU General Public License v3.0. This repository builds and redistributes an unmodified Deceive binary from pinned source revision [18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925](https://github.com/molenzwiebel/Deceive/tree/18629fdd7afdcf0c18d17d1dcfe44b0f5da8e925). The GPL license is included with the standalone payload extraction and in the portable ZIP beside the shared Deceive executable.

The launchers have their own Windows executable icons. Deceive itself continues to own its notification-area icon and process.
