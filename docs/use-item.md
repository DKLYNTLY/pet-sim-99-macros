# Dnydd Studios | Use Item

Use Item opens or uses a pinned Pet Simulator 99 inventory item in batches. The dashboard shows how many items remain and how many the macro has used.

## Getting started

1. [Download and extract the repository](../README.md#getting-started) and install AutoHotkey v2. Keep `Items.txt` in `macros/use-item` and keep the adjacent `macros/rank-quests` folder for the shared search and OCR code.
2. In Roblox, pin the item you want to use. Maximize Roblox or switch to fullscreen with a **16:9** window.
3. Run [Use Item.ahk](../macros/use-item/Use%20Item.ahk). Click **Change Item**, then select the item from the list or enter its exact in-game name.
4. Click **Start**. The macro verifies the item in **Pinned** and picks the largest available **Open** or **Use** option that fits the remaining count and the configured maximum batch size. Roblox determines which items offer those actions.

## Settings and controls

- **Settings** lets you adjust search typing, OCR timeouts, the maximum batch size, and whether to reopen the inventory automatically.
- Press **F8** to pause or resume and **F5** to exit.
- If the macro pauses because it cannot confirm the count, press **F8** to recheck the pending batch. The count log is saved to `macros/use-item/Logs/Use Item.tsv`.

The preset list covers regular inventory items from the [BIG Games Item Index](https://db.biggames.io/database/items).
