# Dnydd Studios | Area Farming

Area Farming places pinned flags and sprinklers on separate timers in the area where you stand. It can also refill fruit using your shared fruit choices.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. In Pet Simulator 99, go to the area you want to farm. Pin the flag and sprinkler you plan to use in the Roblox **Items** tab.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Area Farming**.
4. Open **Settings > Area Farming > General**. Select the same flag and sprinkler you pinned, set their intervals, then select **Save and continue**.
5. Click **Start** or press **F8**. The macro checks each pinned item for **Place Max** when its timer is due.

## Settings and controls

| Setting | Default |
| --- | --- |
| Flag | Fortune Flag |
| Flag interval | 300,000 ms (5 minutes) |
| Sprinkler | Sprinkler |
| Sprinkler interval | 60,000 ms (1 minute) |

Enable **Automatically refill fruit in Area Farming** on the same page to use the fruit selections and refill interval under **Rank Quests and Masteries > Fruit**.

While it waits between placements, Area Farming jumps so Roblox doesn't disconnect you for being idle (3 jumps every 10 minutes by default). Change the wait and count, or turn it off, under **Settings > Area Farming > Idle Jumps**.

The dashboard shows the selected items and the time until their next placement. If it asks you to pin an item, check the selected item and its pin in Roblox. If it cannot verify **Place Max**, it waits for the next scheduled attempt.

The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**. Click **Stop** to end the run while leaving the dashboard open.
