# Masteries

Run **PS99 Macros.ahk** from `macros/ps99` with AutoHotkey v2 and choose **Masteries**. Use Roblox at **1920 × 1080** and **100% display scaling**. Keep Roblox focused during a run and use one macro at a time.

On first launch, enter your current level (1–99) for each of the seven masteries and click **Save and continue**. Saved levels appear in the dashboard and carry over to future launches. Edit them under **Settings → Mastery**.

Choose a mastery in the dropdown and click **Start**. The dashboard hides during the run so Roblox menus are fully visible. Press **F5** to stop and bring back the dashboard. The stop key follows **Settings → Hotkeys → Exit or Stop Key**. Use **Switch Mode** from the dashboard to return to the chooser.

| Mastery | Setup | What the macro does |
| --- | --- | --- |
| Potions | Equip the Supercomputer in the configured hotbar slot (default **1**) and have diamonds available. | Searches each regular potion family from tier I through its highest craftable input and Shift-clicks each verified stack to upgrade the maximum allowed. |
| Enchants | Same Supercomputer and diamond setup. | Upgrades verified enchant stacks in tier order using the same bulk workflow. |
| Fuse | Equip the Supercomputer and enter exact names, for example **Wisp Griffin, Hacker Axolotl**. Under **Settings → Masteries → Fuse**, choose any combination of **Normal**, **Golden**, and **Rainbow**, and optionally enable **Include Shiny** for the checked variants. | Starts with Rainbow only and Shiny excluded. The macro verifies the selected variants before Shift-clicking each stack. Stacks below the game's fusion minimum may remain. |
| Pets | Equip the Supercomputer, select **Pets**, and enter one exact pet name beside the mastery dropdown. | Makes the maximum Gold batches for that name, then makes the maximum Rainbow batches from the eligible Gold pets of the same name. |
| Boost Exchange | Open the in-game Boost Exchange and have Millionaire Bucks available. | Fills available time for Diamond Boost, Drop Chance Boost, and Egg Luck Boost and checks that the timers increased. |
| Fruit | Equip the Supercomputer and choose **Shiny** (default) or **Rainbow** beside the mastery dropdown. | Opens **Upgrade Fruits** and Shift-clicks ingredients to craft maximum batches. Shiny crafts one fruit variety at a time. |
| Eggs | Stand beside the egg you want to hatch. Set the batch limit under **Settings → Mastery** (default 100). | Opens that egg with **E** and repeatedly chooses **Buy Max**. |

Potion and Enchant runs use the saved level to set their starting craft limits and check the in-game Mastery panel for new unlocks during the run. The game determines whether a batch is affordable and eligible. Use the **Fallbacks** tab for extra exact tiered item names and exclusions.

If the dashboard reports **Needs attention**, check the current Roblox panel before restarting. The run log is under `Logs/masteries`.

Game reference: [BIG Games Mastery Index](https://db.biggames.io/wiki/mastery) · [Crafting unlocks](https://db.biggames.io/updates/24682) · [Boost Exchange](https://www.biggames.io/post/pet-simulator-99-update-21) · [Supercomputer and Fuse machine](https://www.biggames.io/post/pet-simulator-99-update-29)
