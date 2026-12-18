# Dnydd Studios | Stay AFK

Stay AFK makes your character jump on a timer so Roblox doesn't disconnect you for being idle. It's free and jumps 3 times every 10 minutes by default.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. Open Pet Simulator 99 in Roblox.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Stay AFK**.
4. Click **Start** or press **F8**. The macro brings Roblox to the front (in fullscreen), jumps right away, then jumps again after every wait. Before each jump it checks that Roblox is the active window and refocuses it if needed, so keys never go to another app. Roblox stays focused afterwards.

## Settings and controls

- **Settings > Stay AFK > General > Time between jumps (ms)** defaults to **600,000 ms** (10 minutes). Roblox disconnects idle players after about 20 minutes, so keep it below **1,200,000 ms**.
- **Settings > Stay AFK > General > Switch Roblox to fullscreen** is on by default. Untick it to keep Roblox windowed or minimized: before each round of jumps the macro restores and focuses Roblox for a moment, jumps, minimizes it again if it was minimized, and switches back to the window you were using.
- **Settings > Stay AFK > General > Also jump in macros that stand still** is on by default. Egg hatching in Rank Quests and Rank Quests (Simple), and Area Farming, then jump on the same timer while they wait in place, so you don't need to run Stay AFK beside them. Masteries **Eggs** always jumps.
- **Settings > Stay AFK > General > Jumps each time** defaults to **3**. The wait between those jumps is under **Advanced Timing > Stay AFK > Jump**.
- The dashboard shows the countdown to the next jump and the time of the last one. To see how many jumps it has made, enable **Settings > Shared Macro Settings > Appearance > Show macro dashboard stats**.
- While it runs, **Refresh** does a round of jumps straight away and restarts the countdown. Pausing holds the countdown until you resume.
- The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**, or just for Stay AFK under **Settings > Stay AFK > Hotkeys**.
