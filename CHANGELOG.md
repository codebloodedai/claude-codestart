# Changelog

All notable changes to `claude-codestart` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-13

### Added

- `scripts/build-pulse.ps1`: PowerShell version for Windows (PowerShell 5.1 and 7)
- `config.env`: plain `KEY=VALUE` settings shared by both scripts, read as data and never executed
- Sections for daily notes (`YYYY-MM-DD.md`), repo status, open GitHub PRs and issues, and a knowledge-base map
- `--print` / `-Print` flag so the hook is one short command
- `examples/starter/` with working identity, focus and config files plus a sample pulse
- `hooks/session-start.windows.example.json`
- Tests (bats) and CI using the CodeBloodedAI shared workflows

### Changed

- `build-pulse.sh` is now a working script instead of a template with placeholders. Your content moves to `identity.md` and `focus.md`. See "Upgrading from 0.0.1" in `docs/installation.md`
- `jq` is no longer required
- README shortened; installation guide covers Windows

### Removed

- `examples/minimal/` (replaced by `examples/starter/`)
- Personal details from the README demo and credits

## [0.0.1] - 2026-04-08

### Added

- Initial public release
- `scripts/build-pulse.sh` — generic pulse generator template (bash + jq)
- `hooks/session-start.example.json` — reference SessionStart hook config for `~/.claude/settings.json`
- `docs/architecture.md` — the 4-layer model (Static Core + Dynamic Pulse + Manifest + On-Demand)
- `docs/installation.md` — step-by-step install for macOS and Linux
- `examples/minimal/` — minimal reference implementation for first-time users
- `README.md` — project pitch, quickstart, FAQ
- MIT License

### Status

- **Experimental.** The shape of the template script and hook format may change before v0.1.0 based on community feedback.
- Verified working on macOS with Claude Code v2.x. Linux should work identically but has not been tested at launch.

[Unreleased]: https://github.com/codebloodedai/claude-codestart/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/codebloodedai/claude-codestart/compare/v0.0.1...v0.1.0
[0.0.1]: https://github.com/codebloodedai/claude-codestart/releases/tag/v0.0.1
