#Requires AutoHotkey v2.0
global EGG_LAST_PURCHASE := Map()

hatchNearbyEgg(questId, remaining) {
    global QUEST_RETRY_AFTER, EGG_LAST_PURCHASE
    if getSetting("AutoHatchEggQuests") != "true" || remaining <= 0
        return
    ; A stale rewards panel must not trigger a purchase after the HUD quest changes.
    try tracker := readEggTracker(questId)
    catch {
        QUEST_RETRY_AFTER[questId] := A_TickCount + 15000
        return
    }
    if tracker.remaining <= 0 {
        QUEST_RETRY_AFTER[questId] := A_TickCount + 15000
        return
    }
    remaining := Min(remaining, tracker.remaining)
    ; Require quest progress after the previous purchase before spending again.
    if EGG_LAST_PURCHASE.Has(questId) && remaining >= EGG_LAST_PURCHASE[questId] {
        writeToLogFile("Egg hatch deferred: quest has not advanced since last purchase")
        QUEST_RETRY_AFTER[questId] := A_TickCount + 30000
        return
    }

    activateRoblox()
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
            finishEggAnimation(questId, tracker)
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

readEggTracker(questId) {
    result := readClientRegion([1530, 365, 389, 338]).ocr
    lines := []
    for line in result.Lines
        lines.Push(Trim(line.Text))
    return parseEggTracker(lines, questId)
}

parseEggTracker(lines, questId) {
    titles := 0, remaining := -1, total := 0, pending := false, matches := 0
    for line in lines {
        if RegExMatch(line, "i)\b(?:hatch|break|collect|use|make|earn|upgrade|open|fuse)\b") {
            titles++
            pending := getquestId(line) == questId
            if pending {
                matches++
                if RegExMatch(line, "i)\bhatch\s+([0-9,]+)\b", &count)
                    remaining := Integer(StrReplace(count[1], ","))
            }
        }
        if pending && RegExMatch(line, "\b([0-9,]+)\s*/\s*([0-9,]+)\b", &progress) {
            done := Integer(StrReplace(progress[1], ","))
            total := Integer(StrReplace(progress[2], ","))
            if total > 0 && done <= total
                remaining := total - done
            pending := false
        }
    }
    return {remaining: matches == 1 ? remaining : -1, total: total, present: matches > 0, titles: titles}
}

finishEggAnimation(questId, before) {
    ; Never clear clicks if the purchase did not close its menu.
    if findEggMaxButton()
        return
    clearPoint := clientPointToWindow(958, 570)
    Loop 6 {
        current := readEggTracker(questId)
        if current.remaining >= 0 && current.remaining < before.remaining {
            writeToLogFile("Egg tracker updated: " current.remaining " remaining")
            return
        }
        if (before.total && current.total && current.total != before.total)
            || (!current.present && current.titles >= Max(2, before.titles)) {
            writeToLogFile("Egg tracker changed quests")
            return
        }
        if current.remaining < 0
            return
        Loop 4
            leftClickMouseAndWait(clearPoint, 100)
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
