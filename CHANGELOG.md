# Changelog

All notable changes to Nimbus are documented in this file.

## Unreleased

### Brand & Platform
- Rebranded the project from **Freefall** to **Nimbus** (`Fall fast. Land soft.`).
- Applied `brand/tokens.json` across the macOS SwiftUI theme (`NimbusTokens.swift`) and documentation site (`docs/tokens.css`), bundling SIL OFL fonts (`Bricolage Grotesque` and `Instrument Sans`).
- Generated Nimbus app icons and assets from `brand/logo-mark.svg` (Windows `.ico`, macOS `.icns`, Linux PNG set, favicons, social preview, and README hero banners).
- Added non-destructive migration for `~/.freefall` -> `~/.nimbus`, `~/.config/freefall` -> `~/.config/nimbus`, `FREEFALL_*` -> `NIMBUS_*` env vars, and a `freefall` CLI shim (`MIGRATION.md`).
- Added native Windows 10/11 setup (`scripts/install.ps1`), `.gitattributes`, and Windows test/display fallback fixes.
