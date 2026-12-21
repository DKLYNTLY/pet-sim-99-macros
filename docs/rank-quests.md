# Dnydd Studios | Rank Quest

[Download PS99-Macros.zip](https://github.com/DKLYNTLY/pet-sim-99-macros/releases/latest/download/PS99-Macros.zip) · [Setup guide](https://github.com/DKLYNTLY/pet-sim-99-macros#getting-started) · [Report an issue on Discord](https://discord.com/invite/mUGHmQxHG8)

Open **PS99 Macros.exe** and choose **Rank Quests**. Set your world and zone under **Settings → Rank Quests → Farming**, then start there at 1920×1080 and 100% scaling with Auto Farm and Auto Tap enabled. The defaults are Fantasy World and zone 279. The macro uses the location you enter for its display. **Mode** returns to the chooser after the current quest.

## Local setup

On first launch, set your world and zone, then configure the exact pet names and the conversion slider clock position. Choose your potions, enchants, and hotkeys, review **Fallbacks**, and click **Save and continue**.

The form opens before game input on first setup.
Existing saved answers remain populated. Use Settings later to edit; saving restarts the macro.
Personal answers are stored in `macros/ps99/Settings.local.ini` alongside the other modes' settings. The file is excluded from Git.
F8 starts, pauses, or resumes the run. **Ctrl+F8** refreshes the dashboard, **Shift+F8** stops the run, and **F5** closes the macro. Number actions use top-row keyboard events:
Game hotkeys default to blank. With no Supercomputer key set, the macro opens it with the blue **Super Computer** button on the left side of the Roblox HUD. Bind a key in Settings if you prefer a hotbar shortcut. If the Supercomputer is scrolled down, the macro scrolls back up before selecting the machine.

Under **Settings → Rank Quests → Hotkeys & Keybinds**, you can also assign hotbar keys for Piñatas, Party Boxes, Lucky Blocks, TNT Crates, quest flags, and farming flags. Put the corresponding item in the matching Roblox slot. Leave an optional key blank to use the inventory.

## Fallbacks

The Fallbacks tab accepts exact names separated by pipes (|) or newlines.
Primary items are tried first, followed by backups. Generic legacy values like Potion IV expand to explicit backups.
For automatic potion quests, `{tier}` expands to III, IV, or V. The macro displays Tier I and II goals as manual and matches the exact tier for automatic use.

Defaults:
- Potion use: Coins, Damage, Diamonds, Treasure Hunter at the required quest tier.
- Potion upgrades: Coins Potion II, Damage Potion II, Diamonds Potion II, Treasure Hunter Potion II.
- Enchant upgrades: Strong Pets II, Coins II, Diamonds II, Criticals II, Tap Power II.
- Excluded potions: Huge, Cocktail, Mastery, Instant.
- Excluded enchants: Huge Hunter, Shiny Hunter, Chest Mimic.

Exclusions match part of a name, case-insensitively, and apply to primary items and backups.
Empty exclusions disable those exclusions. Custom names are supported without a fixed catalog; non-upgradeable special items remain non-upgradeable.
Set input-per-upgrade amounts and mastery options for your account. The macro does not scan gamepasses.

Under **Settings → Rank Quests → Potions**, clear **Use batch menu for potion quests** to use single left-clicks. Batching is enabled by default.

Potion use verifies the hovered name and tier. In batch mode, it picks the largest numbered Consume option within the remaining quest count. For 30 remaining, that is Consume 25 followed by Consume 5. The macro rereads the row before each batch and checks the quantity badge afterward. If it cannot verify a change, it returns to Rewards before using more. Tier IV yields after three single clicks or 45 seconds per inventory visit.
This replaces the old single-white-pixel check. Badge changes indicate an inventory change, not an OCR count or proof of quest completion.
The next quest scan checks progress. A verified drop in the remaining count clears a quest-action retry delay, including for potion use, egg hatching, and conversions. Unreadable names or unchanged badges are logged and deferred.
Upgrade backups retain the original conversion selection routine after verifying the selected name.
When an item or egg quest attempt fails, the macro normally waits 30 seconds before retrying it. Collect Potions waits five minutes after exhausting its fallback list. Confirmed potion use or quest progress clears that longer cooldown early.

## Scheduling and rewards

Set each documented ranked quest's priority from 0 to 100 in **Settings → Rank Quests → Quest Priorities**. Higher numbers choose the next eligible quest. Once started, that quest stays selected until a Rewards scan verifies completion or a replacement in the same star slot. Each enabled quest type needs a unique priority. A priority of 0 skips scheduling that quest and can be shared by multiple quests. Passive progress in Roblox can continue during other work. Manual quests still require player input.

Under **Rank Quests → Advanced Timing**, **Wait between quest OCR reads** defaults to 500 ms. Under **Macro Settings → Advanced Timing**, **Screen OCR timeout** defaults to 12000 ms. **Automatic recovery retries** defaults to 3, and **Wait after a recovery refresh** defaults to 1000 ms. Recovery rechecks the failed step before issuing input again. Operations with a pending result are verified before any further spend.
If a verified inventory search finds no breakable item, Rank Quests keeps the current quest selected and shows **Waiting for supplies**. The inventory recheck starts at five minutes, doubles after confirmed empty results, and caps at 20 minutes by default. A matching hotbar tooltip or a manual **Refresh** can clear the wait early.

When Roblox says something is already in the area, the macro waits 45 seconds by default, then rescans Rewards and retries the same quest if it is still active. If Roblox loses focus while Rewards is opening, the macro retries opening it once by default. Both controls are under **Settings → Rank Quests → Advanced Timing → Quest actions**.

During passive farming, Rewards opens on the next scheduled scan. The interval defaults to 45 seconds and has a 30-second minimum, including when a quest cooldown is due. An unreadable count (`?`), a failed scan, or a deferred quest action queues the same refresh as **Ctrl+F8** at the next safe checkpoint. Automatic refreshes use the minimum Rewards scan interval as a cooldown. For a verified potion tier with an unreadable count, the macro uses one potion and reads Rewards again. When a Rewards row drops a count or potion tier, the macro also checks the matching quest on the HUD. Breakable items are used one at a time. The macro checks the matching HUD row between uses and stops the sequence if it cannot verify progress. Comets and coin jars get one full Rewards update at the end of each batch. If the Rewards read is interrupted while the panel stays open, a retry reads the existing panel. After a confirmed stall on any of these quests, the macro retries once and verifies the result in Rewards. If the count stays unchanged, the quest is deferred for two minutes. After a failed deferred retry, the macro waits before retrying the same quest.

Under **VIP**, enable **Use VIP for Diamond Breakables** to travel there for that quest. The option is off by default. Enter the exact VIP label shown in the teleport menu and on arrival. Set the return label under **Farming** if it differs from `Zone <number>`. The macro pauses for review if it cannot verify your return.

Under **Egg Hatching**, enable egg quest automation and enter the exact **Egg name** shown in Roblox. Hatching quest priorities take effect only when both are set. For **Hatch Best Egg** and **Hatch Legendary or Better Pets**, start from your farming spot facing the egg. Set **W/S taps for the egg route** to match that distance (default **30**). The macro taps **W** that many times, verifies that **Auto Hatch** is on, presses **E** once, and buys the rightmost option. While Auto Hatch runs it can jump so Roblox does not disconnect you for being idle. This is off by default: turn it on under **Settings → Rank Quests → AFK** (3 jumps every 10 minutes once on). The same page has **Keys to tap after jumping**, empty by default. Walking can move you off the egg, so keep it empty or use keys that bring you back, such as W then S. After verifying quest completion, it taps **S** the same number of times to return. Set Charged Eggs and Golden Eggs in Roblox before running this route.

Regular and rarity egg quests use the nearby egg and verified maximum purchase button. For rarity quests, enter the egg name and optional teleport destination. These quests use the macro's charged and golden settings and check the quest tracker between purchases.

The priority list follows the goal pools in the BIG Games rank database. The December 10, 2026 review covered all 57 listed rank records and five potion tiers. [BIG Games rank goal pools](https://db.biggames.io/wiki/ranks)

**Automatically claim available rank rewards** is off by default under **Settings → Rank Quests → Quests**. When enabled, the macro verifies the green Claim All button and can claim available rewards before the rank fills. Claim-related OCR runs only when this setting is enabled.

## Fruit

In **Settings → Rank Quests → Fruit**, select **Rainbow Fruit** and any Shiny fruit you want to use. The macro searches for each selection, verifies the hovered fruit, and chooses **Eat Max** or the highest verified numbered **Eat** option. If the pass cannot use any fruit, it retries after 15 seconds at the next quest boundary.

Enable **Automatically refill fruit** to refill at startup and at quest boundaries after the configured interval. The default is 900000 ms (15 minutes). Enter all quest and fruit timing values in milliseconds. For example, 60000 ms is 1 minute and 300000 ms is 5 minutes.

## Editing and verification

- Modules/SettingsCatalog.ahk: form fields, types, fallback defaults.
- Modules/SettingsUI.ahk: local setup, validation, slow literal text entry.
- Modules/ItemFallbacks.ahk: name lists, exclusions, potion-use checks, upgrade backups.
- Modules/RewardsScan.ahk and ScreenRegions.ahk: rank gating and scoped OCR.
- Modules/Quests.ahk: quest matching and priorities.
- Modules/Coords.ahk: fixed screen positions.

Policy tests cover rank gating, exact tiers, fallback exclusions, priorities, badge comparisons, and fruit timeouts.
Offline OCR checks used the supplied fruit-popup and rank screenshots; setup saving was smoke-tested.
Before changing machine OCR, run `AutoHotkey64.exe /ErrorStdOut "macros/ps99/Tests/MachineFontOcr.ahk"` from the repository root. It checks 16 cropped labels from the updated font using the shared black-and-white preprocessing.
Potion clicks, tooltip locations, badge comparisons, and upgrade outcomes still require live game verification.

## References and credits

Default families and progression were checked against:
- [Potions — Pet Simulator Wiki](https://pet-simulator.fandom.com/wiki/Potions_%28Pet_Simulator_99%29)
- [Enchants — Pet Simulator Wiki](https://pet-simulator.fandom.com/wiki/Enchants_%28Pet_Simulator_99%29)
- [Ranks — BIG Games Index](https://db.biggames.io/wiki/ranks)

Revived and maintained by **Dnydd Studios**. The original RankQuests macro was created by **waktool**.
The v2 distribution uses Dnydd's custom [All Rights Reserved license](../LICENSE). Bundled third-party material retains its own terms.


## Mastery and conversion settings

Enter your levels under **Settings → Mastery → Levels**. A level of **0** means unknown.

When the machine recipe cannot be read, the wiki recipe uses your saved mastery discounts. Keep **Use wiki potion and enchant recipes** enabled for that calculation. Manual recipe settings remain available.


In **Pets**, set the minimum remaining quest amount for gold and rainbow conversions. Potion and enchant upgrades use the visible recipe when it can be read and otherwise use their configured fallback. Tier II to III takes 3 inputs, and Tier III to IV takes 4. If your machine differs, turn off **Use wiki potion and enchant recipes** in **General** and enter your counts in **Items**.

Only collection quests can try one tier higher of the same item before moving to another configured fallback. For example, Diamonds Potion II can fall back to Diamonds Potion III. Exclusions still apply.

Gold and Rainbow pet quests use the configured conversion slider clock position, then press the verified green OK button. The slider position determines the full batch size. The next quest read verifies that the conversion advanced the quest.

Fruit mastery increases the queue from 20 to 30 at level 40, 50 at level 60, and 100 at level 90. Level 99 unlocks automatic fruit use in-game and raises the buff cap to 30. The macro stops on the game's queue-full popup.

Potion mastery unlocks multi-consume at level 50. Crafting tiers IX, X, and XI unlock at levels 70, 80, and 90. Enchant crafting tiers VIII, IX, and X unlock at the same levels. Both masteries unlock upgrading multiple item types at level 99. The macro uses verified named stacks one at a time to honor your configured item names and exclusions.

[Pet Simulator 99 mastery reference](https://pet-simulator.fandom.com/wiki/Mastery_%28Pet_Simulator_99%29)
