# Dnydd Studios | Anti AFK

Anti AFK makes your character jump on a timer so Roblox doesn't disconnect you for being idle. It's free and jumps every 10 minutes by default.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. Open Pet Simulator 99 in Roblox.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Anti AFK**.
4. Click **Start** or press **F8**. The macro switches Roblox to fullscreen if needed, jumps once right away, then jumps again after every wait. If you were using another window, it switches back to that window after each jump.

## Settings and controls

- **Settings > Anti AFK > General > Time between jumps (ms)** defaults to **600,000 ms** (10 minutes). Roblox disconnects idle players after about 20 minutes, so keep it below **1,200,000 ms**.
- The dashboard shows the countdown to the next jump and the time of the last one. To see how many jumps it has made, enable **Settings > Shared Macro Settings > Appearance > Show macro dashboard stats**.
- While it runs, **Refresh** jumps straight away and restarts the countdown. Pausing holds the countdown until you resume.
- The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**, or just for Anti AFK under **Settings > Anti AFK > Hotkeys**.
