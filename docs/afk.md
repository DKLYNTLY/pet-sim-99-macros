# Dnydd Studios | AFK

AFK makes your character jump on a timer so Roblox doesn't disconnect you for being idle. It's free and jumps 3 times every 10 minutes by default.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. Open Pet Simulator 99 in Roblox.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **AFK**.
4. Click **Start** or press **F8**. The macro brings Roblox to the front (in fullscreen), jumps right away, then jumps again after every wait. Before each jump it checks that Roblox is the active window and refocuses it if needed, so keys never go to another app. Roblox stays focused afterwards.

## Settings and controls

- **Settings > AFK > General > Time between jumps (ms)** defaults to **600,000 ms** (10 minutes). Roblox disconnects idle players after about 20 minutes, so keep it below **1,200,000 ms**.
- **Settings > AFK > General > Switch Roblox to fullscreen** is on by default. Untick it to keep Roblox windowed or minimized: before each round of jumps the macro restores and focuses Roblox for a moment, jumps, minimizes it again if it was minimized, and switches back to the window you were using.
- Macros that stand still jump on their own, so you don't need AFK beside them. Each has its own settings: **Settings > Rank Quests > AFK** (egg hatching, off by default), **Settings > Mastery > AFK** and **Settings > Zone Farming > AFK**. Changing AFK doesn't change them.
- **Settings > AFK > General > Jumps each time** defaults to **3**. The wait between those jumps is under **Advanced Timing > AFK > Jump**.
- **Settings > AFK > General > Keys to tap after jumping** is empty by default. Put one key on each line (W, A, S, D, Space, or any single letter or digit) and AFK taps each one once, top to bottom, after every round of jumps. For example, W, A, S, D walks a small square. **Advanced Timing > AFK > Jump** has **Hold each tapped key (ms)** (100 ms) and **Wait between tapped keys (ms)** (300 ms). With fullscreen off, AFK keeps Roblox focused for the taps too, then puts the window back. Rank Quests, Mastery and Zone Farming have their own **Keys to tap after jumping** list on their AFK page, also empty by default. Walking there can move you off the egg or out of your flags and sprinklers, so leave it empty or use keys that bring you back, such as W then S.
- The dashboard shows the countdown to the next jump and the time of the last one. To see how many jumps it has made, enable **Settings > Shared Macro Settings > Appearance > Show macro dashboard stats**.
- While it runs, **Refresh** does a round of jumps straight away and restarts the countdown. Pausing holds the countdown until you resume.
- The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**, or just for AFK under **Settings > AFK > Hotkeys**.
