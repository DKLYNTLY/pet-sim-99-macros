# Dnydd Studios | Zone Farming

Zone Farming places pinned flags and sprinklers on separate timers in the area where you stand. It can also refill fruit using your shared fruit choices.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. In Pet Simulator 99, go to the area you want to farm. Pin the flag and sprinkler you plan to use in the Roblox **Items** tab.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Zone Farming**.
4. Open **Settings > Zone Farming > General**. Select the same flag and sprinkler you pinned, set their intervals, then select **Save and continue**.
5. Click **Start** or press **F8**. The macro checks each pinned item for **Place Max** when its timer is due.

## Settings and controls

| Setting | Default |
| --- | --- |
| Flag | Fortune Flag |
| Flag interval | 300,000 ms (5 minutes) |
| Sprinkler | Sprinkler |
| Sprinkler interval | 60,000 ms (1 minute) |

Enable **Eat fruit while Zone Farming runs** on the same page to use the fruit selections and refill interval under **Shared Macro Settings > Fruit**.

While it waits between placements, Zone Farming jumps so Roblox doesn't disconnect you for being idle (3 jumps every 10 minutes by default). Change the wait and count, or turn it off, under **Settings > Zone Farming > AFK**. That page also has **Keys to tap after jumping**, empty by default. Walking can move you out of your flags and sprinklers, so keep it empty or use keys that bring you back, such as W then S.

The dashboard shows the selected items and the time until their next placement. If it asks you to pin an item, check the selected item and its pin in Roblox. If it cannot verify **Place Max**, it waits for the next scheduled attempt.

The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**. Click **Stop** to end the run while leaving the dashboard open.
