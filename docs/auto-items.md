# Dnydd Studios | Auto Items

Auto Items opens or uses a pinned Pet Simulator 99 inventory item. The dashboard shows the last action clicked. Slot vouchers also show confirmed counts.

## Getting started

1. [Download and extract the repository](../README.md#getting-started) and install AutoHotkey v2. Keep the `macros/ps99` folder together.
2. In Roblox, pin the item you want to use. Maximize Roblox or switch to fullscreen with a **16:9** window.
3. Run [PS99 Macros.ahk](../macros/ps99/PS99%20Macros.ahk) and choose **Auto Items**. Double-click the item row, then select the item from the list or enter its exact in-game name.
4. Click **Start**. The macro pastes the full item name into Roblox Search. It verifies the item in **Pinned** once, then uses that slot for left-clicks and right-clicks. It checks the slot's icon between clicks and scans for the item again after an inventory reopen or a manual refresh. For bundles, fruit, toys, flags, sprinklers, and key halves, it right-clicks and chooses the largest supported option within your batch limit. The default **100** setting also allows **Max**, **Use All** for toys, **Place Max** for flags and sprinklers, and **Combine All** for key halves when offered. **Combine All** ends the run after one click because unmatched halves can stay in the inventory.

Auto Items left-clicks other inventory items, including Charm Stones, Mini Chests, and tickets that can be used directly from inventory, one at a time. It also left-clicks when a batch item only offers **Open**. Set **Wait between single-item clicks (ms)** under **Settings → Auto Items**. The default is `750 ms`, and the range is `250–15000 ms`.

## Tickets and vouchers

- Pin the Booth Slot, Daycare Slot, Exclusive Daycare Slot, or Arcade Slot Voucher to redeem it from inventory. Auto Items clicks one voucher, checks that the confirmation matches it, dismisses the result, and rechecks the stack.
- The picker includes tickets for wheels, raffles, machines, and older events. Selecting one shows its redemption destination. Use the wheel, raffle, or machine in Roblox for those tickets. [BIG Games Item Index](https://db.biggames.io/database/items)

## Settings and controls

- **Settings → Auto Items** lets you adjust OCR timeouts, the maximum batch size, and whether to reopen the inventory automatically. **Wait after clicking a batch (ms)** defaults to 1,200 ms.
- Press **F8** to start, pause, or resume, **Ctrl+F8** to refresh, **Shift+F8** to stop the run, and **F5** to close the macro.
- If another window takes focus, Auto Items waits 250 ms by default before bringing Roblox forward. Set the delay under **Settings → Shared → Timing → Wait before refocusing Roblox (ms)**. Returning to Roblox sooner skips the rest of the wait. Auto Items clears the old item menu if it is still open, then checks the saved slot before continuing.
- If the macro pauses during voucher redemption, press **Ctrl+F8** to recheck the pending voucher. The log is saved to `Logs/auto-items/Auto Items.tsv`.

The presets cover regular inventory items and ticket entries from the [BIG Games Item Index](https://db.biggames.io/database/items).
