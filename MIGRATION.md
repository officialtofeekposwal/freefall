# Migrating from Freefall to Nimbus

Freefall has been rebranded to **Nimbus** (`Fall fast. Land soft.`).

## Summary of Changes

| Item | Old (Freefall) | New (Nimbus) | Compatibility |
|---|---|---|---|
| Python package | `freefall` | `nimbus` | Update imports (`from nimbus...`) |
| CLI command | `freefall` | `nimbus` | `freefall` alias remains for one release with a deprecation notice |
| Env var prefix | `FREEFALL_*` | `NIMBUS_*` | `NIMBUS_*` wins; `FREEFALL_*` falls back with a warning |
| Config file | `~/.config/freefall/config.toml` | `~/.config/nimbus/config.toml` | One-time non-destructive copy on startup |
| Data directory | `~/.freefall/` (`%APPDATA%\freefall` on Windows) | `~/.nimbus/` (`%APPDATA%\nimbus` on Windows) | One-time non-destructive copy on startup |
| Project config | `./freefall.toml` | `./nimbus.toml` | Rename in your project directory |
| macOS bundle ID | `ai.freefall.*` | `ai.nimbus.*` | Re-grant macOS Screen Recording, Accessibility, Microphone, and Input Monitoring |
| macOS app & DMG | `Freefall.app` / `Freefall-macOS.dmg` | `Nimbus.app` / `Nimbus-macOS.dmg` | — |
| Windows client & MSI | `freefall-windows.exe` / `Freefall-windows-x64.msi` | `nimbus-windows.exe` / `Nimbus-windows-x64.msi` | — |
| Linux client & AppImage | `freefall-linux` / `Freefall-linux-x86_64.AppImage` | `nimbus-linux` / `Nimbus-linux-x86_64.AppImage` | — |
| Rust crates | `freefall-protocol`, `freefall-client-core`, `freefall-gate`, `freefall-windows`, `freefall-linux` | `nimbus-protocol`, `nimbus-client-core`, `nimbus-gate`, `nimbus-windows`, `nimbus-linux` | Update `Cargo.toml` dependencies |

## Automatic Migration Details

1. **Directories**: On first run without an explicit `--config` path, `nimbus` checks `~/.freefall`, `~/.config/freefall`, and (on Windows) `%APPDATA%\freefall`. If the old folder exists and the new folder does not, it copies the contents non-destructively. The old folder is never deleted.
2. **Environment variables**: All `FREEFALL_*` variables (such as `FREEFALL_FPS`, `FREEFALL_MAX_TURNS`, `FREEFALL_DATA_DIR`, `FREEFALL_WHISPER_LOCAL_BASE_URL`) continue to work if the corresponding `NIMBUS_*` variable is not set, and emit a one-line deprecation warning to `stderr`.
3. **CLI shim**: Running `freefall ...` prints a deprecation notice to `stderr` and forwards all arguments to `nimbus`.

## macOS Permissions Note

Changing the macOS bundle identifier from `ai.freefall.*` to `ai.nimbus.*` means macOS treats `Nimbus.app` as a new app. Grant **Screen Recording**, **Accessibility**, **Microphone**, and **Input Monitoring** again in **System Settings > Privacy & Security** after upgrading.
