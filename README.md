<h1 align="center">Dnydd Studios | Pet Simulator 99 Macros</h1>

<p align="center"><strong>Treehouse and Rank Quest v2</strong><br>
<em>Windows macros revived and maintained by Dnydd Studios.</em></p>

<p align="center">
  <a href="https://github.com/DKLYNTLY/pet-sim-99-macros/archive/refs/heads/main.zip"><strong>DOWNLOAD</strong></a>
  &middot; <a href="#getting-started"><strong>GETTING STARTED</strong></a>
  &middot; <a href="https://github.com/DKLYNTLY/pet-sim-99-macros/issues"><strong>REPORT A PROBLEM</strong></a>
</p>

<p align="center"><strong>Current edition: v2</strong></p>

## Choose your macro

| Macro | Location | What it does |
| --- | --- | --- |
| [Treehouse](macros/treehouse/) · [Guide](docs/treehouse.md) | World 1, Zone 15: Enchanted Forest | Uses Secret Keys and chooses rewards. |
| [Rank Quest](macros/rank-quests/) · [Guide](docs/rank-quests.md) | Choose your location (default: Fantasy World, Zone 279) | Helps with conversions, upgrades, comets, coin jars, potions, and fruit. |
| [Use Item](macros/use-item/) | Wherever the item can be used | Uses a pinned stack in the largest available batch that fits and saves OCR counts. |

## Getting started

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. **[Download the macros](https://github.com/DKLYNTLY/pet-sim-99-macros/archive/refs/heads/main.zip)**, right-click the ZIP, and choose **Extract All**.
3. Open Pet Simulator 99 and go to the location listed above.
4. Open the **macros** folder and choose **treehouse**, **rank-quests**, or **use-item**.
5. Double-click **TreeHouse.ahk**, **Rank Quest.ahk**, or **Use Item.ahk**.

Keep the whole activity folder together. Do not move just the .ahk file.

**Before starting Treehouse:** manually use one Secret Key in Enchanted Forest (Area 15), claim any reward, and click **Home**. Once you return, keep your character and camera still, then start **TreeHouse.ahk**. See the [Treehouse guide](docs/treehouse.md).

**For Rank Quest:** use **1920 x 1080**, **100% display scaling**, and fullscreen Roblox. Turn on **Auto Farm** and **Auto Tap** in-game.

**For Use Item**, pin the item in Roblox, maximize the game or use fullscreen, then choose it with **Change Item** and click **Start**. The macro verifies the exact item in **Pinned** and uses the largest visible **Open** or **Use** option that fits the remaining count, down to a single item. Open **Settings** to adjust search typing, OCR timeouts, the maximum batch size, or automatic inventory reopening. The dashboard shows the remaining and used counts, and OCR results are saved to **Logs/Use Item.tsv**. Press **F8** to pause or resume and **F5** to exit. If OCR can’t confirm a batch, the macro pauses and checks that same batch when you resume. Keep **Items.txt** with the script and keep **rank-quests** alongside **use-item** for its shared search and OCR code.

The preset list comes from the [BIG Games Index](https://db.biggames.io/database/items) and the matching item collections in the BIG Games API. It covers regular Items inventory entries and omits event and discontinued entries. Roblox decides which items offer an **Open** or **Use** action.

---

<details>
<summary><strong>First-time Rank Quest setup</strong></summary>

A settings window opens before the macro starts. Enter your world and zone under **Location**, then go there in Roblox.

- Enter your pet names exactly as they appear in-game.
- Enter the number of pets needed for each conversion.
- Choose your potions, enchants, and keyboard shortcuts.
- Open **Fallbacks** to choose backup items and items you never want used.
- Select **Save and continue**.

Your answers are saved on your computer. Use the **Settings** button whenever you want to change them.

If the machine says **8 Pets to 1 Gold Pet**, enter **8** for that conversion.

</details>

---

<details>
<summary><strong>Keyboard controls</strong></summary>

| Key | Action |
| --- | --- |
| **F8** | Pause or resume |
| **F5** | Stop the macro |
| **1** | Open the Supercomputer |
| **2** | Use fruit |
| **5** | Use a coin jar |
| **6** | Use a comet |

Number keys apply to Rank Quest. Assign those items to the same numbered slots in-game, or change the keys in **Settings** to match your slots.

</details>

---

<details>
<summary><strong>How Rank Quest works</strong></summary>

- Uses potions first, then upgrades and rainbow conversions, then gold conversions.
- Handles comets next, then coin jars.
- Skips waiting on regular breakables, diamond breakables, and mini-chests.
- Uses fruit at startup, stops when the fruit limit is reached, and tries again an hour later.
- Claims rank rewards when the rank's star progress is full.
- Keeps repeating until you pause or stop it.

Keep Roblox open and visible while it runs.

To hatch eggs for quests, stand beside the right egg and turn on **Hatch nearby eggs for egg quests (E)** in **Settings → General**. This option is off by default.

</details>

---

<details>
<summary><strong>Need help?</strong></summary>

**The file will not open:** install AutoHotkey **v2**, and extract the ZIP before running it.

**Clicks miss the buttons:** check your resolution, display scaling, and Roblox fullscreen setting.

**A pet or item is not found:** check its exact name in **Settings** and make sure you have enough. Choose backup potions and enchants under **Fallbacks**.

**Something is not working:** press **F5** to stop, then [report the problem](https://github.com/DKLYNTLY/pet-sim-99-macros/issues). Include the macro name, what happened, and a screenshot.

</details>

---

<details>
<summary><strong>Credits and license</strong></summary>

Revived and maintained by **Dnydd Studios**.

Based on **[waktool's RankQuests](https://github.com/waktool/RankQuests)** and **[TreeHouse](https://github.com/waktool/TreeHouse)**.

Both v2 macros use the shared [All Rights Reserved license](LICENSE). See [credits and licensing](CREDITS.md).

</details>
