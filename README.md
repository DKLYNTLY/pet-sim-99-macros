# Pet Simulator 99 Macros

AutoHotkey v2 macros organized by world, zone, and activity.

| Place | Activity |
| --- | --- |
| World 1, Zone 15 — Enchanted Forest | [Tree House](places/world-1-spawn/zone-015-enchanted-forest/tree-house/) |
| World 4 — Fantasy World, Zone 279 (user configuration) | [Rank Quests](places/world-4-fantasy/zone-279/rank-quests/) |

## Run

Install AutoHotkey v2 on Windows. Download and extract the whole repository. Open Roblox at the relevant location, then open the activity folder and run its .ahk file. Keep Modules, Lib, Assets, and settings beside the script. F8 pauses; F5 exits.

Rank Quests uses 1920x1080 fullscreen coordinates at 100% display scaling.

## Zone 279 controls and status

- 1: remote Supercomputer.
- 6: comets; 5: coin jars, used for their respective quests.
- 2: twenty fruit presses after each hour, at the next quest boundary.
- Quest batches repeat indefinitely without reloading. Regular gold/rainbow quests are enabled; passive breaking rechecks every five seconds.
- Automatic control scans are disabled. Enable Auto Farm, Auto Tap, and Auto Hatch in-game before running.
- Charged and Golden egg settings are unchanged.
- Automatic egg-start and travel routines remain disabled. Enabling Auto Hatch does not start an egg purchase.
- Syntax checked locally; live gameplay and indicator coordinates remain unverified.

Each activity keeps its own dependencies and settings. Logs and backups are excluded. Do not commit private server codes.

## Credits and licenses

Customized and maintained by **Dnydd (formerly known as dklyntly)**, based on **waktool's RankQuests and TreeHouse**. See [credits and licensing](CREDITS.md). Original copyright notices and licenses remain in each activity folder.
