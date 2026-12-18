# Dnydd Studios | Rank Quests (Simple)

Rank Quests (Simple) is a Treehouse-style rewrite of the Rank Quests loop. It sits beside the original in `macros/ps99/Workers/rank-quests-simple/` and leaves the original unchanged. It uses the same quest table, the same Settings and the same game helpers. Only the decision loop is new.

## How to run it

Double-click `macros/ps99/Workers/rank-quests-simple/Rank Quests Simple.ahk`. Setup is the same as the original: Fantasy World at your farming zone, 1920×1080 fullscreen, Auto Farm and Auto Tap on. **F8** starts, pauses or resumes. **Ctrl+F8** scans now. **F5** closes. **Settings** opens the shared Settings window and reloads this macro when you save. **Mode** goes back to the launcher.

Logs are written to `Logs/rank-quests-simple/`.

## How it works

The macro runs one loop with five steps.

1. **Scan.** It opens Rank Rewards once, reads the four rows and closes it. If the read fails, it retries up to **Automatic recovery retries** times, then pauses for review.
2. **Judge.** It compares the quest it just worked on with the new reading. If the count went down, the quest is finished, or the quest was replaced, the cooldown is cleared. If the count did not move, only that quest goes on cooldown.
3. **Pick.** It chooses the highest **Quest Priority** that is not on cooldown.
4. **Do one batch.** It runs that quest once (see the table below) without reading Rewards partway through.
5. **Idle.** If nothing can run, it keeps farming until the next scan.

The **Status** column shows each quest's cooldown and its reason, such as "Out of Comet 4m 00s", "No progress 1m 00s" or "Area occupied".

### The cooldown

There is one cooldown per quest. When the same reason repeats, the wait doubles, up to a maximum.

| Reason | First wait | Doubles up to |
|---|---|---|
| No progress, interrupted, machine or search failed | **Retry quest after no progress** (30 s) | **Maximum missing supply recheck** (20 min) |
| Out of an item (coin jars, comets, piñatas, lucky blocks, potions, pets to convert) | **Initial missing supply recheck** (5 min) | **Maximum missing supply recheck** (20 min) |
| Area occupied | Wait before retrying the occupied quest | No doubling |

These are existing timings under **Settings → Rank Quests → Advanced Timing**. The macro adds no new settings. **Comet or coin jar uses before a Rewards scan** (default 3) sets how many coin jars or comets one batch uses. Raise it to 10 for fewer scans.

## What changed from the original

| Problem | Simple version |
|---|---|
| Rewards was read many times (853 scans for 92 quests on Dec 11) | One scan per batch. Coin jars, comets, piñatas and lucky blocks are used back to back, with no HUD reads or Rewards scans between items. |
| Quest items running out | Inventory finds nothing → "Out of X" cooldown on that quest only. There is no separate supply tracker. |
| Golden and Rainbow pets stuck | No reading before the conversion and no pending file. The macro opens the machine, searches the pet, sets the slider and presses OK, then closes the machine. The next scan checks progress. |
| Egg hatching stopping for review | The egg name check is tried first. If it fails, any Auto Hatch dialog with a green third Buy button is accepted. While Auto Hatch runs, the macro jumps on the timer under **Settings > Rank Quests and Masteries > Idle Jumps** so Roblox does not disconnect you. The macro **always walks the S taps back**, even after a failure, and pauses only if Auto Hatch is still running after it returns. |
| Overlapping retry systems | Seven mechanisms are replaced by the one cooldown table. |

## Quest coverage

The table below checks every goal type in the BIG Games rank goal pools (all 57 rank records, from `ps99.biggamesapi.io/api/collection/Ranks`, read Dec 11, 2026) against the macro. Amounts are the ranges that appear across all ranks.

| Goal type | Macro quest (id) | Amount range | Ranks | What the macro uses | Mode |
|---|---|---|---|---|---|
| 1 | Break Breakables (1) | 25–400 | 1–3 | Farms for **Time To Break Breakables (ms)** | Auto |
| 1 + Coin/Safe/Present | Break Breakables (1) | 20–400 | 2–3 | Same as above. These quests say coins, safes or presents, so the regex may not match them. | Check live |
| 3 | Hatch Eggs (3) | 15 | 1 | Nearby egg, **Egg name shown in Roblox** | Auto when egg quests are on |
| 6 | Unlock Zones (6) | 1 | 2–40 | — | Manual |
| 7 | Earn Diamonds (7) | 50–23,000 | 1–40 | Farms for **Time To Earn Diamonds (ms)** | Auto |
| 8 | Break Mini-Chests (8) | 1–2 | 2–7 | Farms for **Time To Break Mini Chests (ms)** | Auto |
| 9 | Break Diamond Breakables (9) | 5–2,300 | 1–40 | Best zone or VIP (**Use VIP for Diamond Breakables**) | Auto |
| 12 (Tier III / IV) | Upgrade Potions (12) | 1–100 | 5–40 | Potion upgrade list. Tier II → III takes 3 inputs, III → IV takes 4. | Auto |
| 13 (Tier III / IV) | Upgrade Enchants (13) | 1–100 | 5–40 | Enchant upgrade list, same recipes | Auto |
| 14 | Collect Potions (14) | 1–160 | 2–40 | Potion upgrades, one tier higher allowed | Auto |
| 15 | Collect Enchants (15) | 1–160 | 2–40 | Enchant upgrades, one tier higher allowed | Auto |
| 20 | Hatch Best Egg (20) | 30–4,700 | 2–40 | **Egg name shown in Roblox**, **W/S taps for the egg route**, Auto Hatch | Auto when egg quests are on |
| 21 | Break Breakables in Best Area (21) | 40–6,700 | 2–40 | Farms for **Time To Break Breakables (ms)** | Auto |
| 25 | Find Chests in the Digsite (25) | 40–70 | 16–35 | — | Manual |
| 26 | Catch Fish (26) | 50–70 | 16–35 | — | Manual |
| 31 | Break Coin Jars (31) | 3 | 3–5 | **Basic Coin Jar** (Coin Jar key or inventory) | Auto |
| 32 | Break Comets (32) | 1–3 | 3–5 | **Comet** (Comet key or inventory) | Auto |
| 33 | Use Flags (33) | 1–8 | 3–7 | **Quest Flag** (hotbar key or inventory) | Auto |
| 34 (Tier I) | Use Tier 1 Potions (34-I) | 3–4 | 2–3 | — | Manual |
| 34 (Tier II) | Use Tier 2 Potions (34-II) | 4–6 | 4–5 | — | Manual |
| 34 (Tier III) | Use Tier 3 Potions (34-1) | 2–5 | 5–6 | **Tier3 Potion** plus potion fallbacks | Auto |
| 34 (Tier IV) | Use Tier 4 Potions (34-2) | 1–100 | 6–40 | **Tier4 Potion** plus potion fallbacks | Auto |
| 34 (Tier V) | Use Tier 5 Potions (34-3) | 2 | 8 | **Tier5 Potion** plus potion fallbacks | Auto |
| 35 | Eat Fruits (35) | 3–30 | 2–7 | Selected Rainbow and Shiny fruit | Auto |
| 37 | Break Coin Jars in Best Area (37) | 1–11 | 4–40 | **Basic Coin Jar** | Auto |
| 38 | Break Comets in Best Area (38) | 1–11 | 4–40 | **Comet** | Auto |
| 39 | Break Mini-Chests in Best Area (39) | 1–11 | 4–40 | Farms for **Time To Break Mini Chests (ms)** | Auto |
| 40 | Make Golden Pets from Best Egg (40) | 50–2,400 | 6–40 | **Pet name to make gold**, **Conversion slider clock hour** | Auto |
| 41 | Make Rainbow Pets from Best Egg (41) | 5–230 | 6–40 | **Pet name to make rainbow**, **Conversion slider clock hour** | Auto |
| 42 | Hatch Legendary or Better Pets (42) | 1–94 | 6–40 | Same route as Hatch Best Egg | Auto when egg quests are on |
| 43 | Break Piñatas in the Best Area (43) | 3–8 | 15–40 | **Piñata**, or **Party Box** with **Use Party Box Instead Of Pinata** | Auto |
| 44 | Trigger Lucky Blocks in the Best Area (44) | 3–8 | 15–40 | **Lucky Block**, optional TNT Crates with **Use Tnt Crates After Lucky Block** | Auto |
| 45 | Find Chests in the Advanced Digsite (45) | 75–90 | 16–35 | — | Manual |
| 46 | Catch Fish in Advanced Fishing (46) | 75–90 | 16–35 | — | Manual |
| 76 | Break Superior Mini-Chests in Best Area (76) | 1–3 | 10–40 | Farms for **Time To Break Superior Mini Chests (ms)** | Auto |

The macro's quest table keeps every older quest too (for example Make Golden Pets (4), Make Rainbow Pets (5) and the minigame quests), so nothing was removed.

## Adding it to the launcher (optional)

To add a **Rank Quests (Simple)** button to the launcher, make these two edits in `Workers/rank-quests/Rank Quests and Masteries.ahk`:

1. In the `workers := Map(` list, add `"--rank-quests-simple", "Workers\rank-quests-simple\Rank Quests Simple.ahk",`.
2. In `selectMacroMode()`, add `["Rank Quests (Simple)", "--rank-quests-simple"]` to the button list, and add `rank-quests-simple|` to the argument regex on its first line.

## Files

- `Rank Quests Simple.ahk` holds the loop, the cooldown table and the quest actions (about 450 lines of new code).
- `Helpers.ahk` holds menu, OCR, click and travel helpers copied unchanged from the original.
- Quest data, items, eggs, fruit and masteries come from `Workers/rank-quests/Modules/`.
