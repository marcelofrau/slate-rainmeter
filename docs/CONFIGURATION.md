# Configuration

Most things can be changed from the [settings window](../README.md#-settings) (right-click the big clock → **Slate settings…**). This page lists everything else.

All user-facing values live in one file:

```
<SkinPath>\Slate\@Resources\variables.inc
```

Edit it in any text editor, then right-click a skin → **Refresh skin** (or run `deploy.ps1 -NoActivate` from the repo). The file is UTF-16 once deployed, so use an editor that keeps the encoding (VS Code, Notepad3, Notepad) or change the repo copy and redeploy.

## Variables

### Location and weather

| Variable | Default | Notes |
| :--- | :--- | :--- |
| `Latitude`, `Longitude` | `41.6488`, `-0.8891` | Used by Weather, WeatherDetails and SunMoon. Decimal degrees with a dot. |
| `LocationName` | `Zaragoza` | Only the label shown on the Weather card. |
| `UnitTemp` | `C` | Label only. Open-Meteo is always queried in °C. |

### World clocks

| Variable | Notes |
| :--- | :--- |
| `WorldCity1`, `WorldCity2` | Name shown on the card. |
| `WorldSub1`, `WorldSub2` | Short label in the corner (`IST`, `PT`, `UTC+9`…). |
| `WorldTZ1`, `WorldTZ2` | UTC offset in hours, standard time (`5.5`, `-8`). Use a dot as the decimal separator. |
| `WorldDST1`, `WorldDST2` | `1` adds daylight saving. Rainmeter applies it with **your machine's** DST rules, so a zone whose DST dates differ from yours can be one hour off for a few weeks a year. |

### Colors

Colors are `R,G,B` (`R,G,B,A` for fills).

| Variable | Default | Used for |
| :--- | :--- | :--- |
| `AccentColor` | `110,185,172` | Highlights, bars, graph lines, icons, the visualizer. |
| `AccentFill` | `110,185,172,42` | Soft accent backgrounds. Keep it equal to `AccentColor` plus an alpha. The settings window does this for you. |
| `CardColor`, `CardStroke`, `CardBevel` | `26,28,34,210` … | Card background, border and top highlight. |
| `GraphBorder`, `BarTrack` | | Graph frames and empty bar tracks. |
| `TextPrimary`, `TextSecondary`, `TextFaint` | | Three text levels. |

### Fonts

`FontMain`, `FontMedium`, `FontBold`, `FontClock`, `FontMono`. Defaults are [Oxanium](https://fonts.google.com/specimen/Oxanium) and [Geist Mono](https://vercel.com/font). Any installed font works; keep the family names exact.

### Hardware and visualizer

| Variable | Default | Notes |
| :--- | :--- | :--- |
| `GPUTotalMB` | `12282` | Fallback VRAM size, used when Windows does not report the card's VRAM. |
| `VizBands`, `VizBarW`, `VizBarGap` | `32`, `8`, `3` | Easiest to set from the visualizer's right-click presets. |
| `VizHeight` | `72` | Maximum bar height in pixels. |
| `VizPeakHold` | `1` | `0` hides the peak markers. |
| `VizSensitivity` | `42` | Audio gain. Raise it if the bars barely move. |

## Where things are stored

| Location | Content | In Git? |
| :--- | :--- | :---: |
| `Slate/@Resources/variables.inc` | The variables above. | yes (defaults) |
| `.env` (repo root), copied to `%APPDATA%\Rainmeter\SlateWork\.env` | Work profile URLs and tokens. | **no** |
| `%APPDATA%\Rainmeter\SlateWork\*.txt` | Caches written by the Work fetchers, and your notes (`work-notes.txt`). | no |
| `%APPDATA%\Rainmeter\SlateWork\layout-state.json` | Lock state and the last monitor arrangement. | no |
| `%APPDATA%\Rainmeter\SlateWork\saved-layout.json` | Card positions you saved, per monitor arrangement. | no |
| `%APPDATA%\Rainmeter\SlateWork\update-state.json` | Last update check. | no |
| `%APPDATA%\Rainmeter\Rainmeter.ini` | Which skins are active and where they are. Rainmeter owns this file. | no |

## What survives an update

The in-app updater replaces the skin files, then restores these keys from your old `variables.inc`: `Latitude`, `Longitude`, `LocationName`, `UnitTemp`, `WorldCity1/2`, `WorldSub1/2`, `WorldTZ1/2`, `WorldDST1/2`, `AccentColor`, `AccentFill`, `GPUTotalMB`, `VizBands`, `VizBarW`, `VizBarGap`. Other edits to `variables.inc` (colors, fonts, other visualizer values) are overwritten, so keep a copy if you changed them. Running `deploy.ps1` from the repo overwrites the file completely.
