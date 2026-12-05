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
| `UnitTemp` | `auto` | `C`, `F` or `auto`. Open-Meteo returns the values already in that unit. |
| `UnitWind` | `auto` | `kmh`, `mph`, `ms` (m/s), `kn` (knots) or `auto`. |

`auto` (or any value not in the list) follows the *Measurement system* of your Windows region (**Settings → Time & language → Language & region → Regional format**; registry `HKCU\Control Panel\International\iMeasure`). U.S. gives °F and mph, metric gives °C and km/h. The resolution lives in `@Resources/units.inc`.

### World clocks

| Variable | Notes |
| :--- | :--- |
| `WorldClocks` | `2` shows two cities side by side, `1` shows one city with a globe. |
| `WorldCity1`, `WorldCity2` | Name shown on the card. |
| `WorldSub1`, `WorldSub2` | Short label in the corner (`IST`, `PT`, `UTC+9`…). |
| `WorldTZ1`, `WorldTZ2` | UTC offset in hours, standard time (`5.5`, `-8`). Use a dot as the decimal separator. |
| `WorldDST1`, `WorldDST2` | `1` adds daylight saving. Rainmeter applies it with **your machine's** DST rules, so a zone whose DST dates differ from yours can be one hour off for a few weeks a year. |

### Clock

| Variable | Default | Notes |
| :--- | :--- | :--- |
| `ClockFormat` | `24` | `24` shows `14:05`, `12` shows `2:05 PM`. Applies to the big clock, the Clock card and the world clocks. |

The time formats are `TimeFormat24` and `TimeFormat12` (Windows `strftime` codes, so `%#I` is the hour without a leading zero). The world clocks add AM/PM inline with their own `TimeFormat12`.

### Cards

Easiest from **Slate settings… → Cards**. Card ids are folder names under `Slate` (list in `@Resources/Scripts/cards.psd1`).

| Variable | Default | Notes |
| :--- | :--- | :--- |
| `CardsOn` | empty | Cards that are off by default and you turned on, comma-separated (`Work\Notes,Work\Battery`). |
| `CardsOff` | empty | Default cards you turned off (`Media,Visualizer`). `Clock` cannot be turned off: it hosts the updater and the layout watcher. |
| `Disk1` … `Disk4` | `C:`, empty… | One Disk card per drive (`D:`, `E:`…). Empty = that card is off. Each card shows the space and the I/O of its own drive. |
| `CardModeCPU`, `CardModeGPU`, `CardModeRAM`, `CardModeDisk`, `CardModeNet` | `1`, `1`, `0`, `1`, `1` | `0` is slim (64 px), `1` is full (128 px with history graph). Disk mode applies to all four Disk cards. The settings window changes and realigns these together. |

### Extra cards

Easiest from **Slate settings… → Extras**.

| Variable | Default | Notes |
| :--- | :--- | :--- |
| `PingHost` | `1.1.1.1` | Host or IP the Ping card measures. |
| `AqiScale` | `auto` | `us`, `eu` or `auto` (U.S. region gives the US AQI, otherwise the European one). |
| `CountdownDate1..3`, `CountdownName1..3` | empty | Date as `yyyy-MM-dd` and its label. Past dates are hidden. |
| `ShortcutName1..6`, `ShortcutPath1..6` | Explorer, Terminal, Settings | Launcher tiles: a program, folder, file or URL (`ms-settings:` works). Empty = hidden. |

### Colors

Colors are `R,G,B` (`R,G,B,A` for fills).

| Variable | Default | Used for |
| :--- | :--- | :--- |
| `AccentColor` | `110,185,172` | Highlights, bars, graph lines, icons, the visualizer. |
| `AccentFill` | `110,185,172,42` | Soft accent backgrounds. Keep it equal to `AccentColor` plus an alpha. The settings window does this for you. |
| `AccentCPU`, `AccentGPU`, `AccentRAM`, `AccentDisk`, `AccentNet` | `#AccentColor#` | Chart color per card. Use RGB values to override; `#AccentColor#` follows the global color. |
| `AccentCPUFill`, `AccentGPUFill`, `AccentDiskFill`, `AccentNetFill` | `#AccentFill#` | Soft graph fills paired with the per-card RGB colors. |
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
| `%APPDATA%\Rainmeter\SlateWork\update.log` | Why an update check or install failed. | no |
| `%APPDATA%\Rainmeter\Rainmeter.ini` | Which skins are active and where they are. Rainmeter owns this file. | no |

## What survives an update

The in-app updater replaces the skin files, then restores these keys from your old `variables.inc`: `Latitude`, `Longitude`, `LocationName`, `UnitTemp`, `UnitWind`, `WorldClocks`, `CardsOn`, `CardsOff`, `Disk1`..`Disk4`, the extra-card keys above, `WorldCity1/2`, `WorldSub1/2`, `WorldTZ1/2`, `WorldDST1/2`, `ClockFormat`, `CardModeCPU`, `CardModeGPU`, `CardModeRAM`, `CardModeDisk`, `CardModeNet`, `AccentColor`, `AccentFill`, `AccentCPU`, `AccentCPUFill`, `AccentGPU`, `AccentGPUFill`, `AccentRAM`, `AccentDisk`, `AccentDiskFill`, `AccentNet`, `AccentNetFill`, `GPUTotalMB`, `VizBands`, `VizBarW`, `VizBarGap`. Other edits to `variables.inc` (colors, fonts, other visualizer values) are overwritten, so keep a copy if you changed them. Running `deploy.ps1` from the repo overwrites the file, except the card choices (`CardsOn`, `CardsOff`, `Disk1`..`Disk4`), which it keeps like the window positions. `deploy.ps1 -ProfileName Work` also turns all Work cards on.
