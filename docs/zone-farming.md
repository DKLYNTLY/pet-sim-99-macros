# Dnydd Studios | Zone Farming

Zone Farming is free. It places pinned flags and sprinklers on separate timers in the area where you stand. It can also refill fruit using its own fruit choices.

## Getting started

1. [Download the free Zone Farming build](https://raw.githubusercontent.com/DKLYNTLY/pet-sim-99-macros/main/download/PS99%20Macros.zip) and extract the ZIP. You don't need to install AutoHotkey.
2. In Pet Simulator 99, go to the area you want to farm. Pin the flag and sprinkler you plan to use in the Roblox **Items** tab.
3. Open **PS99 Macros.exe** and choose **Zone Farming**.
4. Open **Settings > Zone Farming > Items**. Select the same flag and sprinkler you pinned, set their intervals under **Timing**, then select **Save and continue**.
5. Click **Start** or press **F8**. The macro checks each pinned item for **Place Max** when its timer is due.

## Settings and controls

| Setting | Default |
| --- | --- |
| Flag | Fortune Flag |
| Flag interval | 300,000 ms (5 minutes) |
| Sprinkler | Sprinkler |
| Sprinkler interval | 60,000 ms (1 minute) |

Enable **Eat fruit while Zone Farming runs** under **Zone Farming > Fruit**. Choose fruit and a refill interval here. Zone Farming and Rank Quests share the next refill time because the game has one fruit queue.

While it waits between placements, Zone Farming jumps so Roblox doesn't disconnect you for being idle (3 jumps every 10 minutes by default). Change the wait and count, or turn it off, under **Settings > Zone Farming > AFK**. That page also has **Keys to tap after jumping**, empty by default. Walking can move you out of your flags and sprinklers, so keep it empty or use keys that bring you back, such as W then S.

The dashboard shows the selected items and the time until their next placement. If it asks you to pin an item, check the selected item and its pin in Roblox. If it cannot verify **Place Max**, it waits for the next scheduled attempt.

The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Macro Settings > Hotkeys & Keybinds**. Click **Stop** to end the run while leaving the dashboard open.
