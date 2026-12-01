# Work profile

The Work profile adds 11 cards on a second monitor. They integrate with tools I use at work, so **every one of them is optional**: a card without its data source simply shows an empty or `NO TOKEN` state.

```powershell
Copy-Item .env.example .env     # then edit .env
pwsh -NoProfile -File .\deploy.ps1 -ProfileName Work
```

Work needs exactly one secondary monitor. If you have more, pass `-WorkMonitorIndex N` (see `deploy.ps1 -ListMonitors`).

## Secrets stay out of Git

- `.env` is git-ignored. `deploy.ps1` copies it to `%APPDATA%\Rainmeter\SlateWork\.env`, which is where the fetch scripts read it (`load_env.ps1`).
- Fetchers write their results to `%APPDATA%\Rainmeter\SlateWork\*.txt`. The skins only read those caches.
- Never put a token in `variables.inc` or a skin file.
- Screenshots in this repo blur everything these cards show (mail, meetings, tickets, page titles, notes and spend).

## What each card needs

| Card | Needs | Notes |
| :--- | :--- | :--- |
| **Comms** | New Outlook for Windows (`olk.exe`) and Python 3 on `PATH` | Reads the client's local IndexedDB and logs. Nothing is sent anywhere. Depends on Outlook's internal file format, so a client update can break it. |
| **Bluetooth** | Devices paired in Windows | Reads the battery property of paired headset, keyboard and mouse through WMI/CIM. Windows exposes no charging flag, so the bolt means "the level rose in the last 30 minutes". |
| **Jira** | `JIRA_URL`, `JIRA_PERSONAL_TOKEN` | Jira Server / Data Center REST (`/rest/api/2`), bearer token. Shows your five most recently updated unresolved issues. |
| **Confluence** | `CONFLUENCE_URL`, `CONFLUENCE_PERSONAL_TOKEN` | Confluence Server / Data Center, bearer token. |
| **ClaudeCost** | Python 3, Claude Code's local logs (`~/.claude/projects`) | Cost is **estimated locally** from those logs with the per-million-token rates written in `fetch_ai_cost.ps1`. Edit them to match your pricing. `AI_COST_CLI` can point to an internal spend CLI, and `FINOPS_DASHBOARD_URL` is opened when you click the card. |
| **CopilotQuota** | The `opencode-quota` npm package cached under `~/.cache/opencode/npm`, and Node.js or Bun | Rainmeter starts `pwsh` with a minimal `PATH`, so the script looks for Node on `PATH`, then in fnm's installs, then for Bun. |
| **AIModels** | nothing | Static price sheet. Edit `Work/AIModels/AIModels.ini` to match your models and prices. |
| **Battery** | a laptop | Windows power status. |
| **Focus**, **Stopwatch** | nothing | |
| **Notes** | an editor | Click **EDIT** to open the file in `NotesEditor` (default: Notepad3 installed with scoop). Change it in `Work/Notes/Notes.ini`. |

## Refreshing

Click the small refresh icon on a card to fetch right away. Otherwise fetchers run on their own schedule, see [PERFORMANCE.md](PERFORMANCE.md#update-intervals).
