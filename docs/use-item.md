# Dnydd Studios | Use Item

Use Item opens or uses a pinned Pet Simulator 99 inventory item in batches. The dashboard updates the counts when it can read the stack badge.

## Getting started

1. [Download and extract the repository](../README.md#getting-started) and install AutoHotkey v2. Keep `Items.txt` in `macros/use-item` and keep the adjacent `macros/rank-quests` folder for the shared search and OCR code.
2. In Roblox, pin the item you want to use. Maximize Roblox or switch to fullscreen with a **16:9** window.
3. Run [Use Item.ahk](../macros/use-item/Use%20Item.ahk). Click **Change Item**, then select the item from the list or enter its exact in-game name.
4. Click **Start**. The macro verifies the item in **Pinned**, reads each visible menu row separately, and chooses the largest **Open**, **Use**, or **Redeem** option within your batch limit. It keeps going until the filtered Pinned result disappears.

## Tickets and vouchers

- Pin the Booth Slot, Daycare Slot, Exclusive Daycare Slot, or Arcade Slot Voucher to redeem it from inventory. Use Item clicks one voucher, checks that the confirmation matches it, dismisses the result, and rechecks the stack.
- The picker includes tickets for wheels, raffles, machines, and older events. Selecting one shows its redemption destination. Use the wheel, raffle, or machine in Roblox for those tickets. [BIG Games Item Index](https://db.biggames.io/database/items)

## Settings and controls

- **Settings** lets you adjust search typing, OCR timeouts, the maximum batch size, and whether to reopen the inventory automatically. Under **Timing**, **Wait after clicking a batch (ms)** defaults to 1,200 ms.
- Press **F8** to pause or resume and **F5** to exit.
- If another window takes focus, Use Item waits 250 ms by default before bringing Roblox forward. Set the delay under **Settings → Timing → Wait before refocusing Roblox (ms)**. Returning to Roblox sooner skips the rest of the wait. Use Item clears the old item menu if it is still open, then rechecks the pinned item before continuing.
- If the macro pauses during voucher redemption, press **F8** to recheck the pending voucher. The log is saved to `macros/use-item/Logs/Use Item.tsv`.

The presets cover regular inventory items and ticket entries from the [BIG Games Item Index](https://db.biggames.io/database/items).
