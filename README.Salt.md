# SaltedBepInEx

BepInEx 6 fork for Salt and Sacrifice and Salt and Sanctuary. It is based on upstream BepInEx master and keeps the local diff small so upstream can be pulled regularly.

## Local changes

- `Runtimes/NET/BepInEx.NET.Framework.Launcher`: x64 launcher target and x64 NET.Framework build output, matching Salt and Sacrifice. Salt and Sanctuary is x86 and logs a non-fatal bitness error, but loads.
- `Runtimes/NET/BepInEx.NET.Framework.Launcher/Program.cs`: resolve the launcher path from the entry assembly under Mono. Without it, `MainModule.FileName` is `/usr/bin/mono-sgen` and BepInEx looks for its core DLLs in `/usr/bin`.
- `run_bepinex.sh`: Linux launcher helper for Salt and Sanctuary. It uses the Mono runtime embedded in the game's native `Salt` executable and falls back to system Mono only if that host cannot be prepared.

The non-Unity `GameDataPath` exception is already fixed upstream and is not a local change.

## Build

    dotnet build Runtimes/NET/BepInEx.NET.Framework.Launcher/BepInEx.NET.Framework.Launcher.csproj -c Release -f net40 -p:SolutionDir="$PWD/"

The launcher is written to `bin/NET.Framework/net40/` and the core DLLs sit next to it.

## Launch

Salt and Sanctuary on native Linux:

    ./run_bepinex.sh

The Linux build ships a Mono runtime inside its native `Salt` executable. The
script copies that host to `BepInExLauncher`, copies the BepInEx launcher to
`BepInExLauncher.exe` and `BepInExLauncher.exe.config`, and runs the host. The
copy is refreshed when `Salt` or the BepInEx launcher changes, and system Mono
is not required. The host name must not contain a dot because of the
MonoKickstart launcher convention.

Set `BEPINEX_FORCE_MONO=1` to use system Mono instead. If the embedded host
cannot be prepared, the script falls back to Mono and prints install hints when
Mono is missing.

Salt and Sacrifice uses the same launcher from the game folder under Windows or Wine.

Set the target executable in `BepInEx/config/BepInEx.cfg`:

    [Preloader.Entrypoint]
    Assembly = Salt.exe

or `ProjectMage.exe` for Salt and Sacrifice.

## Upstream

    git remote add upstream https://github.com/BepInEx/BepInEx.git
    git fetch upstream
    git rebase upstream/master
