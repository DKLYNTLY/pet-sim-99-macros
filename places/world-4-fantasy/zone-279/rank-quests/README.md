# Rank Quests â€” World 4, Zone 279

## First run

Run Rank-Quests-Zone279-Corrected.ahk with AutoHotkey v2. A setup form opens before any game interaction.
Enter the exact normal/golden pet names and conversion amounts shown in-game, then review the other tabs.
For example, if the machine says **8 Pets â†’ 1 Gold Pet**, set **Normal pets per gold** to **8**.
The existing conversion default is retained until you change it.

Choose **Save and continue** to save locally and start. Cancel exits on first run without saving.
Use the **Settings** button later to edit your answers; saving restarts the macro so cached settings refresh.
Cancelling that form resumes the running macro without changes.

## Settings layout

- **Pets**: gold/rainbow pet names and required pet counts.
- **Items**: potion, enchant, and flag names; upgrade counts and mastery options.
- **Keys**: pause/exit and the four game hotkeys. Use distinct single keys.
- **Quests**: quest rows, hourly fruit, batch size, and item options.
- **Timing**: breaking waits in seconds, delay multiplier, and search typing speed in milliseconds.
- **General**: appearance, OCR outline, camera, and farming items.
- **Legacy**: compatibility settings for disabled routines; changing these does not enable travel or egg-start.

Settings/Settings.ini contains grouped defaults with the original key names.
Your form answers override them in **Settings/Settings.local.ini**, which is excluded from Git.
Changing defaults does not override an existing personal answer; use the form to change saved answers.
Modules/SettingsCatalog.ahk defines the fields, types, and fallback defaults.
Modules/SettingsUI.ahk handles validation, local saving, and slow literal search entry.
Modules/Coords.ahk contains screen positions; Modules/Quests.ahk contains quest matching and priorities.

## Reward claiming

Every quest scan, including startup and manual Refresh, checks the open rank panel for Claim All and clicks it before reading updated quests. A missing button or a zero counter is skipped. Attempts are limited to three per scan. This uses the existing 1920x1080 layout and requires live verification.

## Current behavior

Start in World 4, zone 279, at 1920x1080 fullscreen and 100% display scaling.
Keep Auto Farm and Auto Tap enabled in-game. No gamepass detection or automatic control scans run.
The stars column identifies quest rows 1â€“4; it does not check or apply Double Stars.

Defaults: 1 opens the Supercomputer, 6 uses comets, 5 uses coin jars, and 2 uses fruit.
Fruit runs immediately on startup: the macro presses the fruit key (default 2) and reads the game after each press until a max-queue/full-queue message appears. It repeats one hour after finishing, at the next safe quest boundary. No-fruit messages, OCR errors, or the editable FruitMaxPresses limit (default 120) also stop the attempt and are logged. Quest batches repeat indefinitely.
Search fields are cleared and typed slowly to reduce dropped letters.
Gold/rainbow conversions retain the existing conversion algorithm.
Travel and automatic egg-start remain disabled.

F8 pauses and F5 exits by default.
UI setup and persistence were smoke-tested in an isolated process; current game coordinates and conversion results still require live verification.

## Credits and license

Customized by Dnydd (formerly known as dklyntly), based on waktool's RankQuests.
Original copyright notices, GPL license, and third-party library notices remain applicable.

Fruit stall protection: each fill attempt has a 20-second budget, checked between presses, with up to five additional seconds for an in-progress OCR read. Timeout or unreadable status returns to quests and schedules another attempt in one hour. The action column shows the current press count.

Number hotkeys use keyboard key-down/key-up events with explicit top-row scan codes (not numpad keys or UI clicks). The Eat Fruits quest also uses FruitKey, in batches of up to 20, stopping early on a detected full queue. Supercomputer conversion and reward menus still use mouse interaction after opening.
