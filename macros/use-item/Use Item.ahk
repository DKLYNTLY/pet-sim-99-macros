#Requires AutoHotkey v2.0
#SingleInstance Ignore
#Include ../rank-quests/Lib/OCR.ahk
#Include ../rank-quests/Modules/SettingsCatalog.ahk
#Include ../rank-quests/Modules/SettingsRead.ahk
#Include ../rank-quests/Modules/SearchInput.ahk

global SETTINGS_INI := A_ScriptDir "\..\rank-quests\Settings\Settings.ini"
#Include ../rank-quests/Modules/Coords.ahk
#Include ../rank-quests/Modules/Delays.ahk
#Include Modules/Dashboard.ahk

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"
CoordMode "ToolTip", "Screen"
SetDefaultMouseSpeed 0
SetMouseDelay 10
Persistent
ShowUseItemDashboard()

F5::ExitApp
F8::ToggleUseItemPause()

RunSelectedItem() {
    app := UseItemApp
    try {
        game := WinExist("ahk_exe RobloxPlayerBeta.exe")
        if !game
            throw Error("Open Pet Simulator 99 before starting the macro.")

        WinActivate "ahk_id " game
        if !WinWaitActive("ahk_id " game, , 2)
            throw Error("Could not focus Roblox.")
        WinGetClientPos &x, &y, &width, &height, "ahk_id " game
        if width < 1200 || Abs(width / height - 1919 / 1056) > 0.08
            throw Error("Use a maximized or fullscreen 16:9 Roblox window.")
        view := {game: game, x: x, y: y, sx: width / 1919, sy: height / 1056}

        result := UsePinnedBatches(view, app.name)
        app.used := result.used, app.remaining := result.remaining
        SetUseItemStatus("Finished", "Results saved in Logs\Use Item.tsv")
    } catch as err {
        SetUseItemStatus("Stopped", err.Message)
    } finally {
        ToolTip
        app.running := false
        app.paused := false
        app.start.Enabled := app.change.Enabled := app.settings.Enabled := true
        app.pause.Text := "&Pause (F8)"
        app.pause.Enabled := false
    }
}

PickItem(owner) {
    catalog := StrSplit(Trim(FileRead(A_ScriptDir "\Items.txt", "UTF-8"), "`r`n"), "`n", "`r")
    name := ""
    picker := Gui("+AlwaysOnTop +Owner" owner, "Dnyd Studios | Change Item")
    picker.SetFont("s10", "Segoe UI")
    instructions := picker.AddText("w410", "Pin the item in Roblox, then choose it or type its exact name.")
    search := picker.AddEdit("w410")
    results := picker.AddListView("w410 r12 -Multi NoSortHdr", ["Item"])
    results.ModifyCol(1, 380)
    matches := catalog
    PopulateResults()
    useButton := picker.AddButton("Default w158", "Select item")
    cancelButton := picker.AddButton("x+8 w90", "Cancel")
    search.OnEvent("Change", UpdateResults)
    results.OnEvent("DoubleClick", AcceptItem)
    useButton.OnEvent("Click", AcceptItem)
    cancelButton.OnEvent("Click", (*) => picker.Destroy())
    picker.OnEvent("Close", (*) => picker.Destroy())
    picker.OnEvent("Escape", (*) => picker.Destroy())
    hwnd := picker.Hwnd
    picker.Show()
    search.Focus()
    WinWaitClose "ahk_id " hwnd
    return name

    UpdateResults(*) {
        matches := FilterItems(catalog, search.Value)
        PopulateResults()
        instructions.Text := "Pin the item in Roblox, then choose it or type its exact name."
    }

    PopulateResults() {
        results.Opt("-Redraw")
        try {
            results.Delete()
            for entry in matches
                results.Add(, entry)
        } finally {
            results.Opt("+Redraw")
        }
    }

    AcceptItem(*) {
        selected := results.GetNext()
        name := selected ? results.GetText(selected) : ""
        if name = "" {
            query := Trim(search.Value)
            for match in matches {
                if match = query {
                    name := match
                    break
                }
            }
            if matches.Length = 1
                name := matches[1]
            else if matches.Length = 0
                name := query
            else if name = "" {
                instructions.Text := "Select the item you want from the list."
                return
            }
        }
        if name != ""
            picker.Destroy()
    }
}

FilterItems(catalog, query) {
    query := Trim(query)
    matches := []
    for name in catalog {
        if query = "" || InStr(name, query, false)
            matches.Push(name)
    }
    return matches
}

class InventoryClosed extends Error {
}

class BatchMenuUnavailable extends Error {
}

UsePinnedBatches(view, name) {
    runId := A_NowUTC "-" A_TickCount
    WriteUseResult(runId, name, "start")
    try {
        return RunPinnedBatches(view, name, runId)
    } catch as err {
        WriteUseResult(runId, name, "stopped", "", "", err.Message)
        throw err
    }
}

RunPinnedBatches(view, name, runId) {
    expected := NormalizeName(name)
    target := false
    pending := false
    remaining := -1
    used := 0
    reopenAttempts := 0

    Loop {
        try {
            if !target {
                SearchInventory(view, name)
                target := FindPinnedItem(view, expected)
                if !target {
                    if pending && pending.before = pending.menu.count && PinnedSearchIsEmpty(view, expected) {
                        WriteUseResult(runId, name, "confirmed", pending.before, 0)
                        WriteUseResult(runId, name, "finished", 0, 0)
                        return {used: used + pending.before, remaining: 0}
                    }
                    throw Error("Could not verify " name " in the Pinned section.")
                }
                ParkInventoryPointer(view)
                target.art := ReadStackArt(view, target)
            }

            if pending {
                remaining := ConfirmBatch(view, target, name, pending, runId)
                actual := pending.before - remaining
                used += actual
                detail := actual != pending.menu.count ? "Selected " pending.menu.count "; used " actual : ""
                WriteUseResult(runId, name, "confirmed", pending.before, remaining, detail)
                pending := false
                reopenAttempts := 0
            } else {
                remaining := ReadStackCount(view, target)
                if used = 0 && remaining > 0
                    WriteUseResult(runId, name, "counted", remaining, remaining)
            }

            if remaining = 0 {
                WriteUseResult(runId, name, "finished", remaining, remaining)
                return {used: used, remaining: remaining}
            }

            limit := remaining < 0 ? 100 : Min(UseItemApp.values["Maximum"], remaining)
            batch := OpenBatchMenu(view, target, limit)
            if remaining < 0 {
                if batch.count != 1
                    throw Error("OCR could not read the pinned stack count.")
                ; Roblox does not draw a quantity badge for a single item.
                remaining := 1
                limit := 1
                WriteUseResult(runId, name, "counted", remaining, remaining, "Single item shown without a quantity badge")
            }

            batch := SelectVisibleBatch(view, target, batch, limit, (count) => WriteUseResult(runId, name, "requested", remaining, remaining - count))
            target.menuRow := batch
            pending := {before: remaining, menu: batch, retryAt: ActiveUseItemTick() + 1000, retried: false}
        } catch InventoryClosed {
            if !UseItemApp.values["Reopen"]
                throw Error("Roblox closed the inventory. Automatic reopening is off.")
            reopenAttempts++
            if reopenAttempts > 3
                throw Error("Roblox repeatedly closed the inventory. Confirmed used: " used ".")
            WriteUseResult(runId, name, "reopening", remaining, "", pending ? "Batch confirmation pending" : "")
            target := false
            Sleep 250
        }
    }
}

WriteUseResult(runId, name, state, before := "", after := "", detail := "") {
    logDir := A_ScriptDir "\Logs"
    DirCreate(logDir)
    file := logDir "\Use Item.tsv"
    if !FileExist(file)
        FileAppend("Time UTC`tRun`tItem`tStatus`tBefore`tAfter`tDetail`n", file, "UTF-8")
    name := RegExReplace(name, "[`t`r`n]+", " ")
    detail := RegExReplace(detail, "[`t`r`n]+", " ")
    FileAppend(FormatTime(A_NowUTC, "yyyy-MM-dd HH:mm:ss") "`t" runId "`t" name "`t" state
        . "`t" before "`t" after "`t" detail "`n", file, "UTF-8")
    switch state {
        case "counted":
            UseItemApp.remaining := before
            SetUseItemStatus("Running", "Pinned stack verified")
        case "requested":
            UseItemApp.batch := before - after
            SetUseItemStatus("Running", "Selecting " UseItemApp.batch)
        case "confirmed":
            actual := before - after
            UseItemApp.used += actual
            UseItemApp.remaining := after
            UseItemApp.batch := actual
            SetUseItemStatus("Running", detail = "" ? "Batch verified by OCR" : "Verified " actual " used; continuing")
        case "reopening":
            SetUseItemStatus("Reopening", "Waiting for the Items tab")
    }
}

OpenBatchMenu(view, target, limit) {
    x := ScreenX(view, target.x), y := ScreenY(view, target.y)
    for hold in [0, 110, 180] {
        CheckInventoryVisible(view)
        menuSeen := BatchMenuVisible(view, target)
        ; Reuse a known row, but open a fresh menu before asking OCR to read it.
        if menuSeen || target.HasOwnProp("menuRow") {
            batch := FindBatch(view, target, limit)
            if batch
                return batch
        }
        if !menuSeen {
            MouseMove x, y, 0
            activateMouseHover()
            CheckInventoryVisible(view)
            menuSeen := BatchMenuVisible(view, target)
        }
        if !menuSeen {
            if hold
                HoldGameClick(view, x, y, "Right", hold)
            else
                ClickGame(view, x, y, "Right")
            Sleep 300
        }
        deadline := ActiveUseItemTick() + UseItemApp.values["MenuMs"]
        while ActiveUseItemTick() < deadline {
            CheckInventoryVisible(view)
            batch := FindBatch(view, target, limit)
            if batch
                return batch
            menuSeen := menuSeen || BatchMenuVisible(view, target)
            Sleep 150
        }
        if menuSeen
            throw BatchMenuUnavailable("The pinned item menu opened, but OCR found no Open or Use amount that fits the stack.")
    }
    throw BatchMenuUnavailable("Roblox did not open the pinned item's menu after three right-clicks.")
}

BatchMenuVisible(view, target) {
    return BatchMenuSide(view, target) != 0
}

BatchMenuSide(view, target) {
    ; Sample the blank part of the gray context menu, away from its labels.
    for index, offsets in [[205, 225], [-100, -120]] {
        rows := 0
        for dy in [0, 48, 96, 144] {
            samples := 0
            for dx in offsets {
                color := PixelGetColor(ScreenX(view, target.x + dx), ScreenY(view, target.y + dy))
                if IsMenuGray(color)
                    samples++
            }
            if samples = offsets.Length
                rows++
        }
        if rows >= 2
            return index = 1 ? 1 : -1
    }
    return 0
}

IsMenuGray(color) {
    r := color >> 16, g := (color >> 8) & 255, b := color & 255
    return Min(r, g, b) >= 45 && Max(r, g, b) <= 130 && Max(r, g, b) - Min(r, g, b) <= 18
}

ConfirmBatch(view, target, name, pending, runId) {
    expected := pending.before - pending.menu.count
    refreshed := false
    Loop {
        ; The menu click is complete before OCR starts on the stack badge.
        Sleep 350
        result := ReadConfirmedBatch(view, target, name, pending, expected)
        if result.confirmed
            return result.count
        if result.count >= 0 && result.count != pending.before {
            WriteUseResult(runId, name, "unconfirmed", pending.before, result.count, "Expected " expected)
            throw Error("Expected " expected " remaining. OCR read " result.count ". Stopped before another click.")
        }
        if !refreshed {
            ParkInventoryPointer(view)
            SetUseItemStatus("Running", "Waiting for the pinned stack count to clear")
            refreshed := true
            continue
        }
        observed := result.count < 0 ? "" : result.count
        WriteUseResult(runId, name, "awaiting_count", pending.before, observed, "Batch still pending; press F8 to recheck")
        PauseUseItem("Count not confirmed. F8 to recheck the pending batch")
        CheckWindow(view)
        refreshed := false
    }
}

ReadConfirmedBatch(view, target, name, pending, expected) {
    absent := 0
    unreadable := 0
    observed := -1
    deadline := ActiveUseItemTick() + UseItemApp.values["BatchMs"]
    while ActiveUseItemTick() < deadline {
        CheckInventoryVisible(view)
        if !HasIconPixel(view, target.x, target.y) {
            absent++
            if expected = 0 && absent >= 2
                return {confirmed:true, count:0}
        } else {
            absent := 0
            count := ReadStackCount(view, target)
            prior := observed
            if count > 0
                observed := count
            if count = expected && ConfirmStackIdentity(view, target, name)
                return {confirmed:true, count:count}
            unreadable := count < 0 ? unreadable + 1 : 0
            if expected = 1 && unreadable >= 3 && ConfirmStackIdentity(view, target, name)
                return {confirmed:true, count:1}
            if count > expected && count < pending.before && count = prior && ConfirmStackIdentity(view, target, name)
                return {confirmed:true, count:count}
            if !pending.retried && count = pending.before && count = prior && ActiveUseItemTick() >= pending.retryAt
                && ConfirmStackIdentity(view, target, name)
                RetryVisibleBatch(view, target, pending)
        }
        Sleep Delay["InventoryBatchPoll"]
    }
    ; A smaller observed drop can arrive just as the confirmation window ends.
    ; Give the same pinned stack one more read before calling it unconfirmed.
    if observed > expected && observed < pending.before && ConfirmStackIdentity(view, target, name) {
        latest := ReadStackCount(view, target)
        if latest = observed || latest = expected
            return {confirmed:true, count:latest}
    }
    if expected = 0 && PinnedSearchIsEmpty(view, NormalizeName(name))
        return {confirmed:true, count:0}
    return {confirmed:false, count:observed}
}

ConfirmStackIdentity(view, target, name) {
    ; The tooltip was verified when the slot was selected. If the same art
    ; is still there, a slow tooltip animation need not block a partial batch.
    if target.HasOwnProp("art") && SameStackArt(target.art, ReadStackArt(view, target))
        return true
    matched := ItemTooltipMatchesAt(view, target.x, target.y, NormalizeName(name), Delay["InventoryItemHover"], 3)
    ParkInventoryPointer(view)
    if matched
        target.art := ReadStackArt(view, target)
    return matched
}

ReadStackArt(view, target) {
    CheckInventoryVisible(view)
    samples := []
    for dy in [-8, 0, 8, 16] {
        for dx in [-16, -8, 0, 8, 16] {
            samples.Push(PixelGetColor(ScreenX(view, target.x + dx), ScreenY(view, target.y + dy)))
        }
    }
    return samples
}

SameStackArt(first, second) {
    matches := 0
    colorMatches := 0
    for index, color in first {
        nextColor := second[index]
        r := color >> 16, g := (color >> 8) & 255, b := color & 255
        if Max(Abs(r - (nextColor >> 16)), Abs(g - ((nextColor >> 8) & 255)), Abs(b - (nextColor & 255))) > 35
            continue
        matches++
        if Max(r, g, b) - Min(r, g, b) >= 45
            colorMatches++
    }
    return matches >= 13 && colorMatches >= 9
}

SelectVisibleBatch(view, target, batch, limit, beforeClick) {
    Loop 2 {
        target.menuRow := batch
        CheckInventoryVisible(view)
        MouseMove batch.x, batch.y, 0
        Sleep Delay["InventoryBatchPoll"]
        current := FindBatch(view, target, limit)
        if SameBatchOption(view, current, batch) {
            CheckInventoryVisible(view)
            beforeClick(current.count)
            HoldGameClick(view, current.x, current.y, "Left", 110)
            return current
        }
        if A_Index = 1
            batch := OpenBatchMenu(view, target, limit)
    }
    throw Error("The batch option changed before the click.")
}

RetryVisibleBatch(view, target, pending) {
    pending.retried := true
    current := FindBatch(view, target, pending.menu.count)
    if !current && !BatchMenuVisible(view, target) {
        ; Two OCR reads confirmed the click left the stack unchanged. Reopen
        ; the same pinned item before reading or clicking a new menu row.
        try current := OpenBatchMenu(view, target, pending.menu.count)
        catch BatchMenuUnavailable
            return
        if current.count != pending.menu.count || current.action != pending.menu.action
            return
    } else if !SameBatchOption(view, current, pending.menu) {
        return
    }
    CheckInventoryVisible(view)
    HoldGameClick(view, current.x, current.y, "Left", 110)
    target.menuRow := current
}

SameBatchOption(view, current, expected) {
    return current && current.count = expected.count && current.action = expected.action
        && Abs(current.x - expected.x) <= 24 * view.sx && Abs(current.y - expected.y) <= 12 * view.sy
}

ParkInventoryPointer(view) {
    CheckWindow(view)
    MouseMove ScreenX(view, 1110), ScreenY(view, 296), 0
}

ReadStackCount(view, target) {
    CheckInventoryVisible(view)
    if target.HasOwnProp("badge") {
        count := ReadBadge(view, target, target.badge)
        if count > 0
            return count
    }
    ; Try tight and wide crops because the hover point can land at
    ; different heights within the icon.
    for crop in [[-10, -30, 62, 52], [-10, -72, 62, 84], [-13, -73, 77, 87]] {
        for scale in [3, 2, 4] {
            badge := {crop: crop, scale: scale}
            count := ReadBadge(view, target, badge)
            if count > 0 {
                target.badge := badge
                return count
            }
        }
    }
    return -1
}

ReadBadge(view, target, badge) {
    crop := badge.crop
    result := ReadRegion(view, target.x + crop[1], target.y + crop[2], crop[3], crop[4], badge.scale)
    return StackCount(result)
}

StackCount(result) {
    count := -1
    for line in result.Lines {
        if !RegExMatch(Trim(line.Text), "i)^[x×]\s*([0-9O]+|[0-9O]{1,3}(?:[, ][0-9O]{3})+)$", &match)
            continue
        value := Integer(StrReplace(RegExReplace(StrUpper(match[1]), "[, ]"), "O", "0"))
        if value <= 0 || (count > 0 && value != count)
            return -1
        count := value
    }
    return count
}

SearchInventory(view, name) {
    SetUseItemStatus("Running", "Opening the Items tab")
    OpenItemsTab(view)
    expected := NormalizeName(name)
    if SearchFieldMatches(view, expected)
        return

    probe := SubStr(name, 1, 4)
    probeText := NormalizeName(probe)
    if probeText = ""
        throw Error("Enter a name beginning with a letter or number.")

    fieldAcceptedInput := false
    for fieldX in [1285, 1370, COORDS["Inventory"]["Search"][1]] {
        SetUseItemStatus("Running", "Clicking the Search field")
        CheckInventoryVisible(view)
        HoldGameClick(view, ScreenX(view, fieldX), ScreenY(view, 242), "Left", 110)
        Sleep Max(450, Delay["InventoryAfterSearchClicked"])
        CheckInventoryVisible(view)
        typeInventorySearch(probe, () => CheckWindow(view), UseItemApp.values["TypingMs"])
        if !WaitForSearchText(view, probeText)
            continue
        fieldAcceptedInput := true
        SetUseItemStatus("Running", "Searching for the pinned item")
        if probeText != expected
            typeInventorySearch(name, () => CheckWindow(view), UseItemApp.values["TypingMs"])
        Sleep Delay["InventoryAfterSearchCompleted"]
        if WaitForSearchText(view, expected)
            return
    }
    if !fieldAcceptedInput
        throw Error("The Items tab opened, but the Search field did not accept test typing after three clicks.")
    throw Error("The Search field accepted test typing, but OCR could not confirm the complete item name.")
}

WaitForSearchText(view, expected) {
    deadline := ActiveUseItemTick() + UseItemApp.values["SearchMs"]
    matches := 0
    while ActiveUseItemTick() < deadline {
        CheckInventoryVisible(view)
        matches := SearchFieldMatches(view, expected) ? matches + 1 : 0
        if matches >= 2
            return true
        Sleep 125
    }
    return false
}

PinnedSearchIsEmpty(view, expected) {
    return SearchFieldMatches(view, expected) && !ReadPinnedHeading(view)
}

SearchFieldMatches(view, expected) {
    ; A tight crop isolates short, right-aligned text from the blank field and caret.
    crops := StrLen(expected) <= 8 ? [[1300, 225, 127, 39], [1142, 227, 289, 37]]
        : [[1142, 227, 289, 37], [1147, 225, 279, 39]]
    for crop in crops {
        for scale in [1, 2] {
            field := ReadRegion(view, crop[1], crop[2], crop[3], crop[4], scale)
            if SearchTextMatches(field.Text, expected)
                return true
        }
    }
    return false
}

SearchTextMatches(text, expected) {
    actual := NormalizeName(text)
    if actual = "" || actual == "search"
        return false
    if actual == expected
        return true
    ; Long names can be clipped on the left. Require at least two complete
    ; trailing words and leave the exact name check to the result's tooltip.
    return StrLen(actual) >= 8 && InStr(actual, " ")
        && SubStr(expected, -(StrLen(actual) + 1)) == " " actual
}

OpenItemsTab(view) {
    CheckWindow(view)
    panelVisible := WaitForInventoryPanel(view)
    if !panelVisible && DismissTeamsPrompt(view)
        panelVisible := WaitForInventoryPanel(view)
    if !panelVisible {
        CheckWindow(view)
        SendEvent "{f}"
        Sleep Delay["InventoryAfterOpened"]
        if !WaitForInventoryPanel(view) {
            DismissTeamsPrompt(view)
            throw InventoryClosed("Roblox did not show the inventory after F.")
        }
    }

    if ItemsTabVisible(view)
        return

    Loop 3 {
        bag := FindItemsTab(view)
        CheckInventoryVisible(view)
        HoldGameClick(view, bag.x, bag.y, "Left", 110)
        Sleep Delay["InventoryAfterTabClicked"]
        Loop 4 {
            CheckInventoryVisible(view)
            if ItemsTabVisible(view)
                return
            if A_Index < 4
                Sleep 100
        }
    }
    throw Error("Roblox did not switch to Items after three clicks on the backpack tab.")
}

FindItemsTab(view) {
    reference := COORDS["Inventory"]["Items"]
    x := reference[1]
    centerY := reference[2] - 19
    for offset in [0, -11, 11] {
        y := centerY + offset
        clickX := ScreenX(view, x), clickY := ScreenY(view, y)
        CheckInventoryVisible(view)
        MouseMove clickX, clickY, 0
        Sleep 350
        CheckInventoryVisible(view)
        MouseGetPos &mouseX, &mouseY
        if Abs(mouseX - clickX) > 8 || Abs(mouseY - clickY) > 8
            continue
        ; Read the tab's hover label beside the backpack, away from the title.
        for scale in [1, 2] {
            tooltip := ReadRegion(view, x + 19, y - 22, 130, 83, scale)
            if IsItemsTooltip(tooltip)
                return {x: clickX, y: clickY}
        }
    }
    throw Error("Could not read the Items tooltip beside the backpack.")
}

IsItemsTooltip(result) {
    for line in result.Lines {
        if NormalizeName(line.Text) == "items"
            return true
    }
    return false
}

WaitForInventoryPanel(view) {
    Loop 3 {
        CheckWindow(view)
        if InventoryPanelVisible((x, y) => PixelGetColor(ScreenX(view, x), ScreenY(view, y)))
            return true
        if A_Index < 3
            Sleep 100
    }
    return false
}

ClickGame(view, x, y, button := "Left") {
    CheckWindow(view)
    clickInventoryPoint(x, y, button)
}

HoldGameClick(view, x, y, button, hold) {
    CheckWindow(view)
    MouseMove x, y, 0
    Sleep 75
    CheckWindow(view)
    ; Send the target with both mouse events in case the pointer moved.
    clickAt := "{Click, " x ", " y ", " button ", "
    Critical "On"
    try {
        SendInput clickAt "Down}"
        Sleep hold
    } finally {
        if WinActive("ahk_id " view.game)
            SendInput clickAt "Up}"
        else
            SendInput "{Click, " button ", Up}"
        Critical "Off"
    }
}

CheckInventoryVisible(view) {
    CheckWindow(view)
    if InventoryPanelVisible((x, y) => PixelGetColor(ScreenX(view, x), ScreenY(view, y)))
        return
    if WaitForInventoryPanel(view)
        return
    DismissTeamsPrompt(view)
    throw InventoryClosed("Roblox closed the inventory.")
}

DismissTeamsPrompt(view) {
    readPixel := (x, y) => PixelGetColor(ScreenX(view, x), ScreenY(view, y))
    if !TeamsPromptFrameVisible(readPixel)
        return false

    prompt := ReadRegion(view, 645, 410, 630, 165, 1).Text
    if !RegExMatch(prompt, "i)\bturn\s+on\s+teams\s+mode\b")
        return false

    ; Try the center of No, then the dialog's close button if No is ignored.
    for point in [[1128, 720], [1296, 248]] {
        ClickGame(view, ScreenX(view, point[1]), ScreenY(view, point[2]))
        Loop 6 {
            CheckWindow(view)
            Sleep 100
            if !TeamsPromptFrameVisible(readPixel)
                return true
        }
    }
    throw Error("Roblox did not accept clicks on No or the Teams Mode close button.")
}

TeamsPromptFrameVisible(readPixel) {
    banner := readPixel(670, 257)
    yes := readPixel(687, 682)
    no := readPixel(1204, 722)
    return (banner >> 16) < 135 && ((banner >> 8) & 255) >= 190 && (banner & 255) >= 235
        && ((yes >> 8) & 255) >= 220 && (yes & 255) < 75
        && (no >> 16) >= 225 && ((no >> 8) & 255) < 75 && (no & 255) >= 55
}

InventoryPanelVisible(readPixel) {
    ; Sample the plain panel under the header, outside the editable search box.
    whiteSamples := 0
    for point in COORDS["Inventory"]["PanelBackgroundSamples"] {
        white := readPixel(point[1], point[2])
        if (white >> 16) >= 235 && ((white >> 8) & 255) >= 235 && (white & 255) >= 235
            whiteSamples++
    }
    if whiteSamples < 2
        return false

    pinkSamples := 0
    for point in COORDS["Inventory"]["CloseButtonSamples"] {
        color := readPixel(point[1], point[2])
        if (color >> 16) >= 225 && ((color >> 8) & 255) < 75 && (color & 255) >= 55
            pinkSamples++
    }
    return pinkSamples >= 2
}

ItemsTabVisible(view) {
    if BackpackHeaderVisible((x, y) => PixelGetColor(ScreenX(view, x), ScreenY(view, y)))
        return true
    for rect in [[470, 198, 188, 72], [470, 210, 184, 60]] {
        if RegExMatch(ReadRegion(view, rect[1], rect[2], rect[3], rect[4], 1).Text, "i)\bitems")
            return true
    }
    return false
}

BackpackHeaderVisible(readPixel) {
    brownSamples := 0
    for point in [[421, 219], [436, 223], [451, 229], [424, 240], [438, 243], [449, 254], [417, 259], [429, 262]] {
        color := readPixel(point[1], point[2])
        red := color >> 16
        green := (color >> 8) & 255
        blue := color & 255
        if red >= 115 && red - green >= 40 && green - blue >= 10
            brownSamples++
    }
    return brownSamples >= 6
}

FindPinnedItem(view, expected) {
    heading := ReadPinnedHeading(view)
    if !heading
        return false
    y := heading + 75
    item := FindItemInRow(view, expected, y, Delay["InventoryPinnedHover"])
    return item ? item : FindItemInRow(view, expected, y - 12, Delay["InventoryItemHover"])
}

ReadPinnedHeading(view) {
    region := COORDS["Inventory"]["PinnedHeadingRegion"]
    for scale in [1, 2] {
        header := ReadRegion(view, region[1], region[2], region[3], region[4], scale)
        for line in header.Lines {
            if IsPinnedHeading(line.Text)
                return region[2] + Round((line.Y + line.H / 2) / view.sy)
        }
    }
    return 0
}

IsPinnedHeading(text) {
    return RegExMatch(NormalizeName(text), "^(?:\pL{1,2} )?pinned(?: \pL{1,2})?$")
}

FindItemInRow(view, expected, y, hoverDelay) {
    CheckInventoryVisible(view)
    grid := COORDS["Inventory"]["GridColumns"]
    Loop grid[3] {
        x := grid[1] + (A_Index - 1) * grid[2]
        CheckWindow(view)
        if !inventorySlotHasResult(ScreenX(view, x), ScreenY(view, y)) || !HasIconPixel(view, x, y)
            continue
        if ItemTooltipMatchesAt(view, x, y, expected, hoverDelay)
            return {x: x, y: y}
    }
    return false
}

ItemTooltipMatchesAt(view, x, y, expected, hoverDelay, attempts := 1) {
    CheckInventoryVisible(view)
    MouseMove ScreenX(view, x), ScreenY(view, y), 0
    activateMouseHover()
    Sleep Max(0, hoverDelay - 150)
    Loop attempts {
        ; The title sits just below the pointer on most item tooltips.
        for left in [x + 8, x - 278] {
            if TooltipMatches(ReadRegion(view, left, y + 3, 272, 108, 1), expected, view.sy)
                return true
        }
        ; Keep the editable search text outside the tooltip crop.
        top := Max(292, y - 100)
        for left in [x + 6, x - 330] {
            if TooltipMatches(ReadRegion(view, left, top, 325, y + 140 - top), expected, view.sy)
                return true
        }
        if A_Index < attempts
            Sleep 160
    }
    return false
}

HasIconPixel(view, x, y) {
    for offset in [-14, 0, 14] {
        color := PixelGetColor(ScreenX(view, x + offset), ScreenY(view, y))
        r := (color >> 16) & 255
        g := (color >> 8) & 255
        b := color & 255
        if Max(r, g, b) - Min(r, g, b) >= 40 || Max(r, g, b) <= 170
            return true
    }
    return false
}

NormalizeName(text) => Trim(RegExReplace(StrLower(text), "[^\pL\pN]+", " "))

TooltipMatches(result, expected, scale := 1) {
    lines := result.Lines
    for index, line in lines {
        if index > 1 && SameTitle(lines[index - 1], line, scale)
            continue
        name := NormalizeName(line.Text)
        previous := line
        Loop Min(2, lines.Length - index) {
            next := lines[index + A_Index]
            if !SameTitle(previous, next, scale)
                break
            name .= " " NormalizeName(next.Text)
            previous := next
        }
        if name == expected
            return true
    }
    return false
}

SameTitle(first, second, scale) {
    gap := second.Y - first.Y - first.H
    alignment := Abs(second.X + second.W / 2 - first.X - first.W / 2)
    return gap >= -3 * scale && gap <= 20 * scale && alignment <= 42 * scale
        && Min(first.H, second.H) >= Max(first.H, second.H) * 0.65
}

UseItemBatchSizes() => [100, 50, 30, 20, 10, 5, 1]

LargestAllowedBatch(limit) {
    for count in UseItemBatchSizes() {
        if count <= limit
            return count
    }
    return 0
}

PreferBatch(best, candidate) {
    return candidate && (!best || candidate.count > best.count) ? candidate : best
}

FindBatch(view, item, limit) {
    preferred := LargestAllowedBatch(limit)
    best := false
    if item.HasOwnProp("menuRow") && item.menuRow.count <= limit {
        hint := item.menuRow
        x := Round((hint.x - view.x) / view.sx) - 76
        y := Round((hint.y - view.y) / view.sy) - 25
        for scale in [1, 2] {
            batch := ReadBatchOption(ReadRegion(view, x, y, 166, 46, scale), limit)
            if SameBatchOption(view, batch, hint) {
                best := batch
                if best.count = preferred
                    return best
            }
        }
    }

    ; The menu can open on either side of the pinned slot.
    top := Max(288, item.y - 450)
    bottom := Min(800, item.y + 465)
    side := BatchMenuSide(view, item)
    if side {
        best := PreferBatch(best, ReadMenuRows(view, item, side, top, bottom, limit))
        if best && best.count = preferred
            return best
    }
    for left in [item.x + 30, item.x - 300] {
        for scale in [1, 2] {
            best := PreferBatch(best, ReadBatchOption(ReadRegion(view, left, top, 280, bottom - top, scale), limit))
            if best && best.count = preferred
                return best
        }
    }
    return best
}

ReadMenuRows(view, item, side, top, bottom, limit) {
    stripeX := item.x + (side > 0 ? 225 : -100)
    bounds := FindMenuStripe((y) => PixelGetColor(ScreenX(view, stripeX), ScreenY(view, y)), top, bottom)
    if !bounds
        return false
    left := item.x + (side > 0 ? 66 : -270)
    preferred := LargestAllowedBatch(limit)
    best := ReadBatchOption(ReadRegion(view, left, bounds.top + 4, 181, bounds.bottom - bounds.top - 4, 1), limit)
    if best && best.count = preferred
        return best

    ; Isolate each row when broad OCR confuses outlined letters or digits.
    for row in [6, 5, 7, 4, 3, 2, 1, 0, 8] {
        for offset in [3, 0, 6] {
            y := bounds.top + offset + row * 50
            if y + 36 > bounds.bottom
                continue
            best := PreferBatch(best, ReadBatchOption(ReadRegion(view, left, y, 181, 42, 1), limit))
            if best && best.count = preferred
                return best
        }
    }
    return best
}

FindMenuStripe(readPixel, top, bottom) {
    first := -1
    last := -1
    best := false
    Loop Floor((bottom - top) / 3) + 1 {
        y := top + (A_Index - 1) * 3
        if IsMenuGray(readPixel(y)) {
            if first < 0 || y - last > 15
                first := y
            last := y
            if last - first >= 90 && (!best || last - first > best.bottom - best.top)
                best := {top: first, bottom: last}
        }
    }
    return best
}

ReadBatchOption(result, limit) {
    best := false
    allowed := UseItemBatchSizes()
    for line in result.Lines {
        if !RegExMatch(Trim(line.Text), "i)^[^\pL\pN]*(Open|Use)(?:[ .-]*([0-9OIlS]+))?[ .-]*$", &match)
            continue
        digits := StrReplace(StrReplace(StrReplace(StrReplace(StrUpper(match[2]), "O", "0"), "I", "1"), "L", "1"), "S", "5")
        if StrLen(digits) > 3
            continue
        count := digits = "" ? 1 : Integer(digits)
        if count > limit || (best && count <= best.count)
            continue
        supported := false
        for size in allowed {
            if count = size {
                supported := true
                break
            }
        }
        if !supported
            continue
        origin := result.Relative.Screen
        best := {action: match[1], count: count,
            x: Round(origin.x + line.X + line.W / 2), y: Round(origin.y + line.Y + line.H / 2)}
    }
    return best
}

ReadRegion(view, x, y, width, height, scale := 2) {
    CheckWindow(view)
    OCR.AsyncDeadline := A_TickCount + 4000
    return OCR.FromRect(ScreenX(view, x), ScreenY(view, y), Round(width * view.sx), Round(height * view.sy), "en-US", scale)
}

CheckWindow(view) {
    while UseItemApp.paused
        Sleep 50
    if UseItemApp.resumeFocus {
        UseItemApp.resumeFocus := false
        WinActivate "ahk_id " view.game
        if !WinWaitActive("ahk_id " view.game, , 2)
            throw Error("Could not refocus Roblox after resuming.")
    }
    if !WinActive("ahk_id " view.game)
        throw Error("Roblox lost focus. The macro stopped.")
    WinGetClientPos &x, &y, &width, &height, "ahk_id " view.game
    if x != view.x || y != view.y || width != Round(view.sx * 1919) || height != Round(view.sy * 1056)
        throw Error("The Roblox window changed size or position. The macro stopped.")
}

ScreenX(view, x) => view.x + Round(x * view.sx)
ScreenY(view, y) => view.y + Round(y * view.sy)
