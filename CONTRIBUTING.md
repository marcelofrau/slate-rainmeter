# Contributing

Thanks for looking. Slate is a small personal project, so keep changes focused and tell me what you tested.

## Repository layout

```
Slate/                      the Rainmeter suite (copied to your SkinPath by deploy.ps1)
  @Resources/
    variables.inc           user-facing variables (colors, location, world clocks, ...)
    styles.inc, blur.inc    shared meter styles
    Scripts/                Lua skins logic and PowerShell helpers
      relayout.ps1          layout engine (realign, save, reset, lock, monitor watch)
      settings.ps1          settings window
      updater.ps1           in-app updater
      fetch_*.ps1           Work profile data collectors
    Images/, Data/          icons, weather images, quotes
  <Skin>/<Skin>.ini         one folder per skin; Work/<Card>/ for Work cards
deploy.ps1                  copy, convert encoding, activate, align
release.ps1                 bump version, tag, push
package.ps1                 build the .rmskin package into dist/
docs/                       documentation and screenshots
```

## Working on a skin

```powershell
# copy your edits into SkinPath without moving windows, then refresh
pwsh -NoProfile -File .\deploy.ps1 -NoActivate
```

Conventions:

- **Encoding.** Repo files are UTF-8, LF. `deploy.ps1` writes UTF-16 into your SkinPath because Rainmeter needs it.
- **Performance.** Do not add a process per update. Prefer a Rainmeter measure, throttle probes, and declare `DynamicVariables=1` only on meters that need it ([rules](docs/PERFORMANCE.md#design-rules)).
- **Scripts.** Lua stays ASCII. PowerShell must run on `pwsh` 7 without a profile (`-NoProfile`).
- **Coordinates.** Positions are in Rainmeter's scaled units ([why](docs/LAYOUT.md#rainmeters-coordinate-space)).
- **Privacy.** No tokens, internal URLs, names or personal data in code, docs or screenshots. Blur anything private in images.
- **Shortcuts.** Mark a known limit in a comment: `shortcut: <the limit>, <when to upgrade>`.

## Testing

There is no automated suite. Before opening a PR, at least:

1. `deploy.ps1 -NoActivate` and check the skins you touched look right and nothing errors in Rainmeter's log (enable *Debug → Show log*).
2. If you touched `settings.ps1`, run its helper functions without UI: `. .\Slate\@Resources\Scripts\settings.ps1 -NoUI`.
3. If you touched `relayout.ps1`, test with one monitor and with two, and with a mixed-DPI setup if you have one (`deploy.ps1 -ListMonitors` prints scale and work areas).

## Releasing

```powershell
pwsh -NoProfile -File .\release.ps1 -Bump patch -Push   # or minor / major, or -Version X.Y.Z
```

This syncs the version into `VERSION`, `variables.inc` and every skin, commits, tags `vX.Y.Z` and pushes. The GitHub Actions workflow then builds `Slate-vX.Y.Z.zip` and `Slate-vX.Y.Z.rmskin` (`package.ps1`) and publishes the release. The in-app updater downloads that zip.

Add a line to [CHANGELOG.md](CHANGELOG.md) with every user-visible change.
