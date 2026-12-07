# Dnydd Studios | Rank Quest

[Download ZIP](https://github.com/DKLYNTLY/pet-sim-99-macros/archive/refs/heads/main.zip) · [Setup guide](https://github.com/DKLYNTLY/pet-sim-99-macros#getting-started) · [Report an issue on Discord](https://discord.com/invite/mUGHmQxHG8)

Run **PS99 Macros.ahk** with AutoHotkey v2 and choose **Rank Quests**. Set your world and zone under **Settings → Rank Quests → Farming**, then start there at 1920×1080 and 100% scaling with Auto Farm and Auto Tap enabled. The defaults are Fantasy World and zone 279. The macro uses the location you enter for its display. **Mode** returns to the chooser after the current quest.

## Local setup

On first launch, set your world and zone under **Game**, then configure the exact pet names and the number of pets required for each conversion. For example, if the machine shows **8 Pets to 1 Gold Pet**, enter **8**. Choose your potions, enchants, and hotkeys, review **Fallbacks**, and click **Save and continue**.

The form opens before game input on first setup.
Existing saved answers remain populated. Use Settings later to edit; saving restarts the macro.
Personal answers are stored in `macros/ps99/Settings.local.ini` alongside the other modes' settings. The file is excluded from Git.
F8 pauses and F5 exits by default. Number actions use top-row keyboard events:
Game hotkeys default to blank. Bind keys for optional shortcuts, or open the Supercomputer in Roblox before using it.

Under **Settings → Hotkeys**, you can also assign hotbar keys for Piñatas, Party Boxes, Lucky Blocks, TNT Crates, quest flags, and farming flags. Put the corresponding item in the matching Roblox slot. Leave an optional key blank to use the inventory.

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

Potion use verifies the hovered name/tier, clicks the item, and compares its quantity badge before/after.
This replaces the old single-white-pixel check. Badge changes indicate an inventory change, not an OCR count or proof of quest completion.
The next quest scan checks progress. Unreadable names or unchanged badges are logged and deferred.
Upgrade backups retain the original conversion selection routine after verifying the selected name.
When an item or egg quest attempt fails, the macro waits 30 seconds before retrying it and can do other quests in the meantime.

## Scheduling and rewards

Uses potions first, then upgrades and rainbow conversions, gold conversions, comets, and coin jars.
Passive breakables, diamond breakables, mini-chests, and superior mini-chests are skipped.
Legendary or better hatch goals are displayed as manual. Lucky Block goals recognize both the current “Trigger” wording and the older “Break” wording.
Quest batches continue indefinitely. Stand beside the egg you want to hatch. Enable **Hatch nearby eggs for egg quests (E)** in **Settings → Quests** to let the macro open it and select a recognized maximum hatch option. It is off by default. The macro reads the right-side quest tracker after each batch. It only buys again after the remaining count falls and it can still see the egg quest. For a best-egg quest, stand beside your best egg.

The BIG Games Index lists ranks from Noob (Rank 1) through Herald (Rank 40), with two to four active goals depending on the rank. It lists some rank numbers under multiple names, including Hacker and Conqueror at Rank 18. [BIG Games Index rank progression](https://db.biggames.io/wiki/ranks)

Every scan reads the player's rank and earned/required stars from the game. Claim All becomes eligible when the live counter reaches its full requirement.
Unreadable progress means no claim. Attempts for the same full rank are limited to once per minute.
The old reward-grid clicking is disabled. OCR regions exclude the Earn 2x Stars banner.

## Fruit

Under **Settings → Fruit**, switch **Automatically refill fruit** on or off. Put Shiny Fruit or other fruit in their own hotbar slots and enter their bindings under **Settings → Hotkeys → Extra fruit keys**. Fruit keys default to blank. Eat Fruits quests use the first configured fruit key.

When enabled, refills run at startup and at quest boundaries after the configured interval. Set **Minutes between fruit refills** under **Settings → Rank Quests → Fruit**. The default is 15 minutes. Each configured key is tried in order, and the macro stops pressing that key when the game reports its queue is full. Each key has its own press and time limits.


## Editing and verification

- Modules/SettingsCatalog.ahk: form fields, types, fallback defaults.
- Modules/SettingsUI.ahk: local setup, validation, slow literal text entry.
- Modules/ItemFallbacks.ahk: name lists, exclusions, potion-use checks, upgrade backups.
- Modules/RewardsScan.ahk and ScreenRegions.ahk: rank gating and scoped OCR.
- Modules/Quests.ahk: quest matching and priorities.
- Modules/Coords.ahk: fixed screen positions.

Policy tests cover rank gating, exact tiers, fallback exclusions, priorities, badge comparisons, and fruit timeouts.
Offline OCR checks used the supplied fruit-popup and rank screenshots; setup saving was smoke-tested.
Potion clicks, tooltip locations, badge comparisons, and upgrade outcomes still require live game verification.

## References and credits

Default families and progression were checked against:
- [Potions — Pet Simulator Wiki](https://pet-simulator.fandom.com/wiki/Potions_%28Pet_Simulator_99%29)
- [Enchants — Pet Simulator Wiki](https://pet-simulator.fandom.com/wiki/Enchants_%28Pet_Simulator_99%29)
- [Ranks — BIG Games Index](https://db.biggames.io/wiki/ranks)

Revived and maintained by **Dnydd Studios**. The original RankQuests macro was created by **waktool**.
The v2 distribution uses Dnydd's custom [All Rights Reserved license](../LICENSE). Bundled third-party material retains its own terms.


## Mastery and conversion settings

Open **Masteries** in Roblox. In the macro, open **Settings → Mastery** and select **Scan Masteries**. Review the detected levels and save. You can also enter levels by hand. A level of **0** means unknown.

When the machine recipe cannot be read, the wiki recipe uses your saved mastery discounts. Keep **Use wiki potion and enchant recipes** enabled for that calculation. Manual recipe settings remain available.


In **Pets**, set the minimum remaining quest amount for gold and rainbow conversions. The macro reads the machine recipe when visible and otherwise uses standard recipe counts by tier. Tier II to III takes 3 inputs, and Tier III to IV takes 4. If your machine differs, turn off **Use wiki potion and enchant recipes** in **General** and enter your counts in **Items**.

Only collection quests can try one tier higher of the same item before moving to another configured fallback. For example, Diamonds Potion II can fall back to Diamonds Potion III. Exclusions still apply.

Both pet conversion defaults are 10. A readable machine recipe takes precedence, and saved pet counts remain the fallback for mastery discounts.

Fruit mastery increases the queue from 20 to 30 at level 40, 50 at level 60, and 100 at level 90. Level 99 unlocks automatic fruit use in-game and raises the buff cap to 30. The macro stops on the game's queue-full popup.

Potion mastery unlocks multi-consume at level 50. Crafting tiers IX, X, and XI unlock at levels 70, 80, and 90. Enchant crafting tiers VIII, IX, and X unlock at the same levels. Both masteries unlock upgrading multiple item types at level 99. The macro uses verified named stacks one at a time to honor your configured item names and exclusions.

[Pet Simulator 99 mastery reference](https://pet-simulator.fandom.com/wiki/Mastery_%28Pet_Simulator_99%29)
