#Requires AutoHotkey v2.0
global EGG_LAST_PURCHASE := Map()

hatchNearbyEgg(questId, remaining) {
    global QUEST_RETRY_AFTER, EGG_LAST_PURCHASE
    if getSetting("AutoHatchEggQuests") != "true" || remaining <= 0
        return
    ; Require quest progress after the previous purchase before spending again.
    if EGG_LAST_PURCHASE.Has(questId) && remaining >= EGG_LAST_PURCHASE[questId] {
        writeToLogFile("Egg hatch deferred: quest has not advanced since last purchase")
        QUEST_RETRY_AFTER[questId] := A_TickCount + 30000
        return
    }

    activateRoblox()
    inventoryBadge := sampleEggInventoryButton()
    try {
        ; Original RankQuests flow: E, verify the purchase menu, buy max,
        ; then clear the animation before reading the quest again.
        target := findEggMaxButton()
        if !target {
            Loop 3 {
                setCurrentAction("Opening nearby egg with E")
                pressGameHotkey("e", 450)
                target := findEggMaxButton()
                if target
                    break
            }
        }
        if target {
            MouseMove target[1], target[2], 0
            activateMouseHover()
            setCurrentAction("Hatching one maximum batch")
            EGG_LAST_PURCHASE[questId] := remaining
            leftClickMouseAndWait(target, 450)
            finishEggAnimation(inventoryBadge)
            QUEST_RETRY_AFTER[questId] := A_TickCount + 2500
            return
        }
        writeToLogFile("Egg hatch deferred: no readable Buy Max or Hatch Max button")
    } catch as err {
        writeToLogFile("Egg hatch deferred: " err.Message)
    }
    QUEST_RETRY_AFTER[questId] := A_TickCount + 30000
}

findEggMaxButton() {
    crop := readClientRegion([475, 265, 965, 550])
    for line in crop.ocr.Lines {
        if !RegExMatch(Trim(line.Text), "i)^(?:buy|hatch|open)\s+(?:eggs?\s+)?(?:the\s+)?max(?:imum)?[.!]?$")
            continue
        if line.Words.Length {
            word := line.Words[line.Words.Length]
            return screenPointToWindow(crop.x + word.X + word.W / 2,
                crop.y + word.Y + word.H / 2)
        }
    }
    return false
}

sampleEggInventoryButton() {
    ; Sample the colors inside the HUD's inventory icon before buying.
    colors := []
    for x in [566, 586, 606] {
        point := clientPointToWindow(x, 969)
        colors.Push(PixelGetColor(point[1], point[2]))
    }
    return colors
}

eggInventoryButtonVisible(reference) {
    colors := sampleEggInventoryButton()
    matches := 0
    for index, color in colors {
        expected := reference[index]
        if Abs((color & 255) - (expected & 255)) <= 12
            && Abs(((color >> 8) & 255) - ((expected >> 8) & 255)) <= 12
            && Abs(((color >> 16) & 255) - ((expected >> 16) & 255)) <= 12
            matches++
    }
    return matches >= 2
}

finishEggAnimation(inventoryBadge) {
    ; Never clear clicks if the purchase did not close its menu.
    if findEggMaxButton()
        return
    Loop 15 {
        if !eggInventoryButtonVisible(inventoryBadge)
            break
        Sleep 100
    }
    clearPoint := clientPointToWindow(958, 570)
    Loop 48 {
        if eggInventoryButtonVisible(inventoryBadge)
            return
        leftClickMouseAndWait(clearPoint, 110)
    }
}

clearCompletedEggPurchases() {
    ; An incomplete OCR scan cannot prove an egg quest has disappeared.
    if lvQuests.GetCount() == 0
        return
    active := Map()
    Loop lvQuests.GetCount() {
        id := lvQuests.GetText(A_Index, 2)
        if id == "-"
            return
        active[id] := true
    }
    for eggId in ["3", "20"] {
        if !active.Has(eggId) && EGG_LAST_PURCHASE.Has(eggId)
            EGG_LAST_PURCHASE.Delete(eggId)
    }
}
