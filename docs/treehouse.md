# Dnydd Studios | Treehouse

Treehouse v2 automates the Area 15 merchant in Pet Simulator 99. Dnydd Studios rebuilt the movement and reward loop and added the live reward table.

[Download PS99-Macros.zip](https://github.com/DKLYNTLY/pet-sim-99-macros/releases/latest/download/PS99-Macros.zip) · [Setup guide](https://github.com/DKLYNTLY/pet-sim-99-macros#getting-started) · [Report an issue on Discord](https://discord.com/invite/mUGHmQxHG8)

## Getting started

1. Download and extract **PS99-Macros.zip**. You don't need to install AutoHotkey.
2. In Roblox, go to **World 1 → Enchanted Forest (Area 15)**. Manually use **one Secret Key** to enter the Treehouse and claim any reward.
3. Click **Home**. Once you return, leave your character and camera exactly where they are.
4. Open **PS99 Macros.exe** and choose **Treehouse**. On the first launch, click **Yes** after completing setup. The macro remembers your confirmation.
5. Open **Settings → Treehouse** to adjust the A taps for the door and entry, the S taps to the merchant, or preferred rewards. Treehouse uses the keys under **Macro Settings → Rank Quests → Hotkeys & Keybinds**. Set the merchant count to **0** to hold S until the merchant opens. **F8** starts, pauses, or resumes the run. **Ctrl+F8** refreshes, **Shift+F8** stops the run, and **F5** closes the macro. **Mode** returns to the launcher at the next Home boundary.

The table shows each offer's rarity, recent average price per item, in-game count, and rank. Reward RAP comes from the official BIG Games API. Treehouse uses a saved official price snapshot when the API is unavailable. A reward without an official price shows a dash and contributes nothing to the RAP total. The macro checks **Preferred rewards** first, starting at priority 1. Edit the numbers to reorder rewards. New lines without numbers go last. Under **Settings → Treehouse → General → After preferred rewards**, choose **RAP first** or **Rarity first**. The other measure breaks ties. **Refresh data** fetches current item data from the [BIG Games Index](https://db.biggames.io/database).

Treehouse reads its priority list from `Workers/Premium/treehouse/priority.cfg` and keeps cached item data in `Cache/` beside it. Its logs are in `Logs/treehouse`. Preferred rewards set in Settings are saved in the suite's shared `Settings.local.ini`.

## Credits

Revived and maintained by **Dnydd Studios**. The original Treehouse macro was created by **waktool**. The v2 distribution uses Dnydd's custom [All Rights Reserved license](../LICENSE).
