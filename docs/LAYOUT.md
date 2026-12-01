# Layout engine

The layout engine is `Slate/@Resources/Scripts/relayout.ps1`. It decides where every card goes, reacts to monitor changes, and lets you adjust and save positions.

## Using it

| Where | Action |
| :--- | :--- |
| Right-click the **big clock** → **Realign widgets** | Recompute the layout for the current monitors and move every card. |
| …→ **Save current positions** | Snap cards to the 8 px grid and remember their positions for this monitor arrangement. |
| …→ **Reset to smart default** | Forget saved positions for this arrangement and realign. |
| …→ **Lock / unlock dragging** | Unlock to drag cards. Locking snaps them to 8 px gaps. |
| **Clock card**, top-right icons | Padlock = lock/unlock. Four squares: left-click realign, right-click save, middle-click reset. |

The same actions exist on the big clock and the small clock card on purpose: the small icons are easy to miss, and the clock card might not be where you expect after a monitor change.

## When it runs by itself

The `Clock` skin has a cheap measure that adds up Rainmeter's own screen variables (`#NUMOFMONITORS#`, `#VSCREENAREAX#`, `#SCREENAREAWIDTH#`, `#WORKAREAHEIGHT#`…). When that number changes, the script starts with `-Action Watch`. Watch compares the arrangement against the last one it laid out and only realigns if it differs. Nothing runs while the arrangement stays the same.

## How positions are calculated

### Rainmeter's coordinate space

Rainmeter does **not** position skins in physical pixels. It uses each monitor's scaled ("logical") units. On a 4K monitor at 150%, `WindowX=2304` is physical pixel `3456`, and a `256 px` card is drawn `384 px` wide. A script that works in physical pixels asks for positions beyond the edge of the screen, and Rainmeter pulls every card back to the border (`KeepOnScreen`), stacking them on top of each other.

`Get-LogicalWork` converts a monitor's work area into those units: the offset from the monitor's own origin is divided by its DPI scale, then added back to the origin. This was verified on a 4K@150% main monitor with a 1920×1200@100% second monitor. A non-primary monitor with a scale other than 100% is untested.

### Home cards (main monitor)

- Two columns of `256 px` cards with `8 px` gaps, right-aligned with a margin of `3.75%` of the work width (at least `48`).
- Vertically centered in the work area.
- The big clock and visualizer sit on the left, at `8.5%` of the width and `52%` of the height.

### Work cards (second monitor)

Three columns of `256 px` cards, right-aligned with a `5%` margin (at least `32`), vertically centered. With a single monitor the Work cards are deactivated instead of cluttering the screen.

### Magnetic snap

When you lock after dragging, or press **Save**, each card snaps to a neighbour's edge (`8 px` gap, top or bottom alignment) if it is within `22 px`, otherwise to the `8 px` grid.

## Saved positions

`%APPDATA%\Rainmeter\SlateWork\saved-layout.json` maps a *topology key* (monitor count, positions, sizes, work areas, which one is primary) to the positions you saved. Your docked and undocked layouts are stored separately. `layout-state.json` keeps the lock state and the last arrangement that was laid out.

## Limits

- Only the main monitor and **one** second monitor are used. A third monitor is ignored.
- A change of Windows display scale may not be detected on its own. If a card looks off afterwards, use **Realign widgets**.
