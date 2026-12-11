# SaltedBepInEx

BepInEx 6 fork for Salt and Sacrifice and Salt and Sanctuary. It is based on upstream BepInEx master and keeps the local diff small so upstream can be pulled regularly.

## Local changes

- `Runtimes/NET/BepInEx.NET.Framework.Launcher`: the main x64 launcher targets net40, net45 and net452. Salt and Sacrifice uses the net45 build.
- `Runtimes/NET/BepInEx.NET.Framework.Launcher.x86`: the x86 net45 launcher for Salt and Sanctuary. It links the same sources and writes to `bin/NET.Framework-x86/net45`. Salt and Sanctuary must be x86: its game executable and its `CSteamworks.dll`, `steam_api.dll` and `SteamworksNative.dll` are 32-bit. With the x64 launcher the game still runs, but Steamworks cannot load, the game stays offline and SaSTogether waits for Steam.
- `Runtimes/NET/BepInEx.NET.Framework.Launcher/Program.cs`: resolve the launcher path from the entry assembly under Mono. Without it, `MainModule.FileName` is `/usr/bin/mono-sgen` and BepInEx looks for its core DLLs in `/usr/bin`.
- `run_bepinex.sh`: Linux launcher helper for Salt and Sanctuary. It uses the Mono runtime embedded in the game's native `Salt` executable and falls back to system Mono only if that host cannot be prepared.

The non-Unity `GameDataPath` exception is already fixed upstream and is not a local change.

## Build

Salt and Sacrifice, x64 net45:

    dotnet build Runtimes/NET/BepInEx.NET.Framework.Launcher/BepInEx.NET.Framework.Launcher.csproj -c Release -f net45 -p:SolutionDir="$PWD/"

The launcher is written to `bin/NET.Framework/net45/` and the core DLLs sit next to it.

Salt and Sanctuary, x86 net45:

    dotnet build Runtimes/NET/BepInEx.NET.Framework.Launcher.x86/BepInEx.NET.Framework.Launcher.x86.csproj -c Release -f net45 -p:SolutionDir="$PWD/"

The x86 launcher is written to `bin/NET.Framework-x86/net45/` and is PE32 i386. Copy
`BepInEx.NET.Framework.Launcher.exe` to the game root, and copy it as `BepInExLauncher.exe`
too for `run_bepinex.sh`.

The main launcher also builds net40 and net452 x64 for general use. The release tool writes all
targets under `bin/dist/`:

    ./build.sh --target=Publish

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

On Windows or Proton, Salt and Sanctuary must start through the x86 launcher. The game's native
Steam libraries are 32-bit; the x64 launcher leaves Steam uninitialized even when Steam launched
the game.

Salt and Sacrifice uses the x64 launcher from the game folder under Windows or Wine.

Set the target executable in `BepInEx/config/BepInEx.cfg`:

    [Preloader.Entrypoint]
    Assembly = Salt.exe

or `ProjectMage.exe` for Salt and Sacrifice.

## Upstream

    git remote add upstream https://github.com/BepInEx/BepInEx.git
    git fetch upstream
    git rebase upstream/master
