# Deceive Launchers

Four lightweight Windows launchers for starting the original Deceive application directly into a selected Riot game.

| Executable | Starts |
|---|---|
| `Deceive-LoL.exe` | League of Legends |
| `Deceive-TFT.exe` | Teamfight Tactics |
| `Deceive-VALORANT.exe` | VALORANT |
| `Deceive-LoR.exe` | Legends of Runeterra |

Each launcher passes the supported game argument to the original `Deceive.exe`. These launchers do not contain or replace Deceive itself.

## How to use

1. Download Deceive from [the original project's releases](https://github.com/molenzwiebel/Deceive/releases).
2. Extract the original Deceive release.
3. Place the launcher executables in the same folder as `Deceive.exe`.
4. Run the launcher for the game you want.

The launcher checks for `Deceive.exe` beside itself and displays an error if it cannot find it.

## Build

Requirements: Windows and the .NET 10 SDK (Visual Studio 2022 or newer with .NET 10 support).

Open `Deceive-Launchers.slnx` in Visual Studio, or run this from PowerShell:

```powershell
./Scripts/Build-All.ps1
```

The script publishes four self-contained, single-file, 64-bit Windows executables into separate folders under `dist/`. GitHub Actions also builds them on pushes to `master` and makes the executables available as a workflow artifact.

## Custom icons

Upload one multi-resolution `.ico` file per game to `Assets/Icons/` using the exact filenames listed in [Assets/Icons/README.md](Assets/Icons/README.md). Rebuild afterwards; each icon is embedded into its matching executable.

## Important distinction

The launchers have their own executable icons in Windows Explorer and can be pinned as separate launcher entries. Once started, the original Deceive application owns its notification-area icon and process. These wrappers do not change Deceive's own tray icon or create separate Deceive tray instances.

## Project layout

- `Launchers/` — one executable project per game.
- `Shared/Launcher.Core/` — shared launch and error-handling logic.
- `Assets/Icons/` — game-specific executable icons.
- `Scripts/Build-All.ps1` — builds and publishes all four launchers.
- `.github/workflows/build.yml` — automated Windows build.
