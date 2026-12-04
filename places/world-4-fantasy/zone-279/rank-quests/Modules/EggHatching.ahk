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

    setCurrentAction("Opening nearby egg with E")
    pressGameHotkey("e", 700)
    try {
        crop := readClientRegion([475, 265, 965, 550])
        for line in crop.ocr.Lines {
            if !RegExMatch(Trim(line.Text), "i)^(?:buy|hatch|open)\s+(?:eggs?\s+)?(?:the\s+)?max(?:imum)?[.!]?$")
                continue
            if !line.Words.Length
                continue
            word := line.Words[line.Words.Length]
            target := screenPointToWindow(crop.x + word.X + word.W / 2,
                crop.y + word.Y + word.H / 2)
            setCurrentAction("Hatching one maximum batch")
            EGG_LAST_PURCHASE[questId] := remaining
            leftClickMouseAndWait(target, 4500)
            QUEST_RETRY_AFTER[questId] := A_TickCount + 5000
            return
        }
        writeToLogFile("Egg hatch deferred: no readable Buy Max or Hatch Max button")
    } catch as err {
        writeToLogFile("Egg hatch deferred: " err.Message)
    }
    QUEST_RETRY_AFTER[questId] := A_TickCount + 30000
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
