# Layout engine

The layout engine is `Slate/@Resources/Scripts/relayout.ps1`. It decides where every card goes, reacts to monitor changes, and lets you adjust and save positions.

## Using it

| Where | Action |
| :--- | :--- |
| Right-click the **big clock** → **Realign widgets** | Recompute the layout for the current monitors and move every card. |
| …→ **Save current positions** | Snap cards to the 8 px grid and remember their positions for this monitor arrangement. |
| …→ **Reset to smart default** | Forget saved positions for this arrangement and realign. |
| …→ **Lock / unlock dragging** | Unlock to drag cards: every card gets an accent border while you edit. Locking snaps them to 8 px gaps **and saves** the positions, so there is no separate save step. |
| **Clock card**, top-right icons | Padlock = lock/unlock. Four squares: left-click realign, right-click save, middle-click reset. |
| Right-click **any card** | **Slate settings…** and **Lock / unlock layout** are in every card's menu. |
| **Slate settings… → Layout** | Lock / unlock with the current state shown, Realign, Save positions, Reset to default, and your monitors. Closing the window while the cards are unlocked asks whether to lock and save. |
| **Slate settings… → Cards** | Turn cards on or off and pick the drives of up to four Disk cards. |

The same actions exist on the big clock and the small clock card on purpose: the small icons are easy to miss, and the clock card might not be where you expect after a monitor change.

## When it runs by itself

The `Clock` skin has a cheap measure that adds up Rainmeter's own screen variables (`#NUMOFMONITORS#`, `#VSCREENAREAX#`, `#SCREENAREAWIDTH#`, `#WORKAREAHEIGHT#`…). When that number changes, the script starts with `-Action Watch`. Watch compares the arrangement, and the set of cards that are on, against the last ones it laid out and only realigns if either differs. Nothing runs while both stay the same. The settings window starts Watch after you turn cards on or off.

## Which cards exist

`Slate/@Resources/Scripts/cards.psd1` lists every card: folder, size, column, whether it is on by default and what it costs. `variables.inc` only stores your differences from those defaults (`CardsOn`, `CardsOff`) and the Disk drives (`Disk1`..`Disk4`). A card that is off is deactivated in Rainmeter, so it costs nothing.

The first time this version runs on an existing install, it writes `CardsOn` / `CardsOff` from the cards that are active at that moment, so an update keeps your cards as they are.

## How positions are calculated

### Rainmeter's coordinate space

Rainmeter does **not** position skins in physical pixels. It uses each monitor's scaled ("logical") units. On a 4K monitor at 150%, `WindowX=2304` is physical pixel `3456`, and a `256 px` card is drawn `384 px` wide. A script that works in physical pixels asks for positions beyond the edge of the screen, and Rainmeter pulls every card back to the border (`KeepOnScreen`), stacking them on top of each other.

`Get-LogicalWork` converts a monitor's work area into those units: the offset from the monitor's own origin is divided by its DPI scale, then added back to the origin. This was verified on a 4K@150% main monitor with a 1920×1200@100% second monitor. A non-primary monitor with a scale other than 100% is untested.

### Home cards (main monitor)

- Two columns of `256 px` cards with `8 px` gaps, right-aligned with a margin of `3.75%` of the work width (at least `48`). Only cards that are on take a slot, so turning one off closes its gap.
- Vertically centered in the work area.
- Extra cards (Disk 2..4) stack in more columns to the left of the first one, starting a new column when the screen height runs out.
- The big clock and visualizer sit on the left, at `8.5%` of the width and `52%` of the height.
- Saved positions win over the calculated ones. After turning cards off, **Reset to smart default** repacks them.

### Work cards (second monitor)

Three columns of `256 px` cards, right-aligned with a `5%` margin (at least `32`), vertically centered. They are off by default. With a single monitor, the Work cards you turned on join the extra columns of the main one.

### Magnetic snap

When you lock after dragging, or press **Save**, each card snaps to a neighbour's edge (`8 px` gap, top or bottom alignment) if it is within `22 px`, otherwise to the `8 px` grid.

## Saved positions

`%APPDATA%\Rainmeter\SlateWork\saved-layout.json` maps a *topology key* (monitor count, positions, sizes, work areas, which one is primary) to the positions you saved. Your docked and undocked layouts are stored separately. `layout-state.json` keeps the lock state, the last arrangement and the last set of cards that was laid out.

## Limits

- Only the main monitor and **one** second monitor are used. A third monitor is ignored.
- A change of Windows display scale may not be detected on its own. If a card looks off afterwards, use **Realign widgets**.
