# Dnydd Studios | Spinny Wheel

Spinny Wheel uses tickets at an open wheel in Pet Simulator 99 and acknowledges the reward after each spin.

## Getting started

1. Follow the [download and AutoHotkey v2 setup instructions](../README.md#getting-started).
2. In Roblox, open the Spinny Wheel you want to use and make sure you have tickets for that wheel.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Spinny Wheel**.
4. Click **Start** or press **F8** with the wheel open. The macro verifies the wheel controls, clicks **Spin**, waits for the configured delay, clicks **X**, then waits for the reward.

## Settings and controls

- **Settings > Spinny Wheel > Timing > Delay from Spin to X (ms)** defaults to **1,500 ms**. It controls the wait between clicking **Spin** and closing the wheel.
- If the macro asks you to review a pending spin, bring the reward into view and follow the dashboard prompt before continuing. If the wheel controls are unavailable, open the wheel in Roblox and check your tickets.
- To see spins started and rewards confirmed, enable **Settings > Shared Macro Settings > Appearance > Show macro dashboard stats**.
- The default hotkeys are **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close. They can be changed under **Settings > Shared Macro Settings > Hotkeys**. Click **Stop** to end the run while leaving the dashboard open.
