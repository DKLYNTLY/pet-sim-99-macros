# Mastery

Open **PS99 Macros.exe** and choose **Mastery**. Use Roblox at **1920 × 1080** and **100% display scaling**. Keep Roblox focused during a run and use one macro at a time.

On first launch, enter your current level (1–99) for each of the six masteries and click **Save and continue**. Saved levels appear in the dashboard and carry over to future launches. Edit them under **Settings → Mastery → Levels**.

Choose a mastery in the dropdown and click **Start**. The dashboard hides during the run so Roblox menus are fully visible. Press **F8** to start, pause, or resume. **Ctrl+F8** refreshes, **Shift+F8** stops the run, and **F5** closes the macro. The dashboard’s **Stop** button ends the run. Use **Mode** from the dashboard to return to the chooser.

The macro uses the blue **Super Computer** button on the left side of the Roblox HUD by default. Leave **Supercomputer hotbar key** blank under **Settings → Mastery → Hotkeys & Keybinds** to use the button, or set a key for a hotbar shortcut.

| Mastery | Setup | What the macro does |
| --- | --- | --- |
| Potions | Have diamonds available. | Starts at tier I. For each tier it searches every potion type separately (Coins Potion I, Damage Potion I, …), Shift-clicks the verified stack and presses **Ok**, then moves up a tier. It stops at the highest tier set under **Settings → Mastery → Upgrades** (default VI). |
| Enchants | Have diamonds available. | Same tier-by-tier workflow as Potions. The highest tier is under **Settings → Mastery → Upgrades** (default VI). |
| Fuse | Use **Change Fuse name** to enter one exact pet name per line. Under **Settings → Mastery → Fuse Pets**, choose any combination of **Normal**, **Golden**, and **Rainbow**, and optionally enable **Include Shiny** for the checked variants. | Starts with Rainbow only and Shiny excluded. The macro verifies the selected variants before Shift-clicking each stack. Stacks below the game's fusion minimum may remain. |
| Pets | Select **Pets**, and enter one exact pet name beside the mastery dropdown. | Makes the maximum Gold batches for that name, then makes the maximum Rainbow batches from the eligible Gold pets of the same name. |
| Fruit | Choose **Rainbow** (default) or **Shiny** beside the mastery dropdown. | Opens **Upgrade Fruits**. Rainbow Shift-clicks every fruit stack, then presses **Ok**. Shiny crafts one fruit variety at a time. |
| Eggs | Stand beside the egg you want to hatch, open its **Hatch Settings**, and turn on **Auto Hatch**. | The game hatches the eggs. The macro jumps every 5–10 minutes so Roblox does not disconnect you for being idle, using the **Jumps each time while Auto Hatch runs** count under **Settings → Mastery → AFK**. That page also has **Keys to tap after jumping**, empty by default; walking can move you off the egg, so keep it empty or use keys that bring you back, such as W then S. Change the wait under **Settings → Mastery → Advanced Timing → Eggs**. |

The game determines whether a batch is affordable and eligible. Choose upgrade targets and exclusions under **Settings → Mastery → Upgrades**. Rank Quests has separate preferences. Both use the same Potion and Enchant levels under **Mastery → Levels**.

If Fuse Pets cannot verify a search, it checks the field again. With Auto Restart enabled, failed runs retry automatically. The run log is under `Logs/mastery`.

Game reference: [BIG Games Mastery Index](https://db.biggames.io/wiki/mastery) · [Crafting unlocks](https://db.biggames.io/updates/24682) · [Supercomputer and Fuse machine](https://www.biggames.io/post/pet-simulator-99-update-29)
