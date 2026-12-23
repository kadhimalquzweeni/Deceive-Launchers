# Deceive Launchers

Four lightweight Windows launchers for the original Deceive application.

| Executable | Game |
|---|---|
| Deceive-LoL.exe | League of Legends |
| Deceive-TFT.exe | Teamfight Tactics |
| Deceive-VALORANT.exe | VALORANT |
| Deceive-LoR.exe | Legends of Runeterra |

Each launcher starts the original `Deceive.exe` with its supported game argument. Place the launcher executables in the same folder as `Deceive.exe` before running them.

## Build

Open `Deceive-Launchers.sln` in Visual Studio 2022 with the .NET 10 SDK, or run `./Scripts/Build-All.ps1` in PowerShell. The script publishes self-contained, single-file win-x64 executables under `dist/`.

## Icons

Place the four multi-resolution `.ico` files in `Assets/Icons/` using the exact names in `Assets/Icons/README.md`, then rebuild. Each icon is embedded in its corresponding executable.

## Note

The launchers have their own executable icons in Explorer. The original Deceive process still owns the notification-area icon; these wrappers do not modify Deceive's tray icon.
