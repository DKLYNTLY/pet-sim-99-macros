<h1 align="center">Dnydd Studios | Pet Simulator 99 Macros</h1>

<p align="center">One Windows launcher for Treehouse, Rank Quests, Masteries, Use Item, and Spinny Wheel.</p>

<p align="center">
  <a href="https://github.com/DKLYNTLY/pet-sim-99-macros/archive/refs/heads/main.zip"><strong>DOWNLOAD ZIP</strong></a>
  &middot; <a href="#getting-started"><strong>GETTING STARTED</strong></a>
  &middot; <a href="https://discord.com/invite/mUGHmQxHG8"><strong>REPORT A PROBLEM ON DISCORD</strong></a>
</p>

<p align="center">If you enjoy the macros, you can support my work through Ko-fi or PayPal.</p>

<p align="center">
  <a href="https://ko-fi.com/A3G129JCLF"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi"></a>
  <a href="https://www.paypal.com/ncp/payment/7ZKG8YG6GCERC"><img src="https://img.shields.io/badge/Support%20via-PayPal-0070BA?style=for-the-badge&amp;logo=paypal&amp;logoColor=white" alt="Support via PayPal" height="30"></a>
</p>

## Choose your macro

| Macro | What it does | Setup guide | Script |
| --- | --- | --- | --- |
| **PS99 Macros** | Choose a mode from one launcher with shared Settings. | [Rank Quests](docs/rank-quests.md) · [Masteries](docs/masteries.md) · [Treehouse](docs/treehouse.md) · [Use Item](docs/use-item.md) | [PS99 Macros.ahk](macros/ps99/PS99%20Macros.ahk) |

## Getting started

1. Install [AutoHotkey v2](https://www.autohotkey.com/) on Windows.
2. [Download the ZIP](https://github.com/DKLYNTLY/pet-sim-99-macros/archive/refs/heads/main.zip) and choose **Extract All**. Keep the extracted folders together so the scripts can load their settings and shared files.
3. Open Pet Simulator 99 and follow the setup guide for your macro.
4. Open **PS99 Macros.ahk** in `macros/ps99` and choose a mode. Each dashboard opens idle. Click **Start** when Roblox is ready. Keep the worker folders, Lib, and Assets together.

The suite stores local settings in `macros/ps99/Settings.local.ini`. The first launch imports older settings it finds, including the selected Use Item item and Treehouse setup confirmation. Older macro folders are kept under `macros/archive`.

- **Treehouse** — Go to **World 1 → Enchanted Forest (Area 15)**. Use one Secret Key, claim a reward, click **Home**, then leave your character and camera still before launching the macro.
- **Rank Quests** — Use fullscreen Roblox at **1920 × 1080** with **100% display scaling**, enable **Auto Farm** and **Auto Tap**, then set your world and zone in **Settings → Rank Quests → Farming**.
- **Use Item** — Pin the item in Roblox. Maximize the Roblox window or switch to fullscreen, double-click the item row to select it, then click **Start**.
- **Spinny Wheel** — Open the wheel with tickets available, choose **Spinny Wheel**, then click **Start** on the dashboard. The macro clicks **Spin!**, waits 1.5 seconds by default, clicks **X**, then clicks **OK** when the reward appears. It repeats when the wheel returns. Set **Delay from Spin to X (ms)** under **Settings → Spinny Wheel**. Press **F8** to pause or resume and **F5** to stop.

## Adding a macro

- Register the mode in the shared launcher and add its settings to the existing Settings window. Use the readers and atomic saves in `Lib/SettingsFile.ahk` for values in `Settings.local.ini`.
- Use `Lib/ScreenRegions.ahk` for Rank Quests OCR. `readClientRegion` reads a rectangle calibrated to the 1919 x 1056 Roblox client, and `readScreenRegion` accepts a screen rectangle with an optional language and timeout.
- Use `clickInventoryPoint` from `Lib/GameInput.ahk` for ordinary left and right clicks. It uses the caller's current mouse coordinate mode. Keep game-state checks, timing, and input sequences specific to the worker.
- Place runtime resources in `macros/ps99/Assets` and resolve them with `suiteAssetPath` from `Lib/SuitePaths.ahk`. Use `suiteLauncherCommand` to open the mode picker or shared Settings from a worker.

## Report a problem

Report macro issues on the [Dnydd Studios Discord](https://discord.com/invite/mUGHmQxHG8). Include the macro name, the steps that led to the problem, what happened, and a screenshot if it helps.

## Credits and license

Revived and maintained by **Dnydd Studios**. See [credits and licensing](CREDITS.md) and the [shared license](LICENSE).
