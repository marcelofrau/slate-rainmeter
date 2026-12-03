# Changelog

All notable changes. Versions follow [Semantic Versioning](https://semver.org/).

## 3.1.0

### Added
- **Settings window** (right-click the clock → *Slate settings…*): location with city search, two world clocks with zone lookup, accent color with 14 swatches and free hex / `R,G,B` input.
- **Layout actions in the big clock's menu**: Realign widgets, Save current positions, Reset to smart default, Lock / unlock dragging.
- Configurable world-clock labels and per-clock DST flag (`WorldSub1/2`, `WorldDST1`).
- Documentation: new README with screenshots, and `docs/` (configuration, layout, performance, Work profile, troubleshooting), `CONTRIBUTING.md`, this changelog.

- **`.rmskin` package** (`Slate-vX.Y.Z.rmskin`, attached to every release): double-click it and Rainmeter's own installer does the rest. Build it locally with `package.ps1`.
- **GPU card works on AMD and Intel**, not only NVIDIA. It picks the adapter with the most VRAM, shows its name and vendor icon, and reads load and VRAM from the Windows GPU counters. NVIDIA still uses `nvidia-smi`.

### Changed
- **Layout engine now works in Rainmeter's scaled units.** Fixes cards stacking on top of each other (for example `Clock` and `CPU`) on high-DPI monitors such as 4K at 150%, and after switching monitors.
- **Monitor changes are detected with a built-in `Calc` measure** instead of starting PowerShell and compiling C# every 15 seconds.
- The layout lock icon follows the accent color.
- The updater also preserves `AccentColor`, `AccentFill`, `WorldDST1`, `WorldSub2`, `VizBarW` and `VizBarGap`.
- Performance: GPU queries `nvidia-smi` every 3 s instead of every second; Bluetooth refreshes every 3 min instead of every minute; the media card no longer redraws every second in standby; the visualizer runs at 30 fps (500 ms when silent); the stopwatch updates at 10 Hz while running and every 5 s when stopped.

## 3.0.0

- Release pipeline (GitHub Actions) and one-click in-app updater.
- Dynamic multi-monitor relayout, lock toggle and 8 px magnetic snap.
- Bluetooth card: charging bolt when the battery level is rising; improved diagnostics.
- Copilot quota: finds the JavaScript runtime without relying on `PATH` and keeps the last good cache when a fetch fails.
