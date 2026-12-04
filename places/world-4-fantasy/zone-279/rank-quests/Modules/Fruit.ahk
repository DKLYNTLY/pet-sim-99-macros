#Requires AutoHotkey v2.0
; Runs at startup and safe quest boundaries. Never interrupts a search/menu operation.
eatFruit(statusReader := readFruitStatusText, keyPresser := pressFruitKey, clock := fruitClock, dismiss := dismissFruitLimit) {
    global NEXT_FRUIT_AT
    if (getSetting("EatFruit") != "true" || clock.Call() < NEXT_FRUIT_AT)
        return
    for key in configuredFruitKeys()
        fillFruitSlot(key, statusReader, keyPresser, clock, dismiss)
    NEXT_FRUIT_AT := clock.Call() + 900000
    setCurrentAction("Fruit finished")
}

configuredFruitKeys() {
    keys := [], seen := Map()
    for value in StrSplit(getSetting("FruitKey") "|" getSetting("ExtraFruitKeys"), "|") {
        key := Trim(value)
        if key == ""
            continue
        normalized := StrLower(key)
        if !seen.Has(normalized) {
            seen[normalized] := true
            keys.Push(key)
        }
    }
    return keys
}

fillFruitSlot(key, statusReader, keyPresser, clock, dismiss) {
    reason := "press limit reached; queue-full message was not detected"
    presses := 0
    deadline := clock.Call() + 20000
    limit := Integer(getSetting("FruitMaxPresses"))
    writeToLogFile("Fruit: starting queue fill for key " key)
    try {
        Loop limit {
            if clock.Call() >= deadline {
                reason := "20-second limit reached; moving on"
                break
            }
            setCurrentAction("Fruit key " key ": " presses "/" limit)
            keyPresser.Call(key)
            presses++
            statusText := statusReader.Call()
            if fruitQueueIsFull(statusText) {
                dismiss.Call()
                reason := "queue-full message detected"
                break
            }
            if RegExMatch(statusText, "i)(no|not enough|out of|don't have any|do not have any)\s+(?:shiny\s+)?fruits?") {
                reason := "no fruit available"
                break
            }
        }
    } catch as err {
        reason := "stopped because status could not be read: " err.Message
    }
    writeToLogFile("Fruit key " key ": " presses " presses; " reason ". Next attempt in 15 minutes.")
}

fruitQueueIsFull(text) {
    ; Require queue/fruit context, not an unrelated MAX rank/upgrade label.
    text := RegExReplace(StrLower(text), "\s+", " ")
    if RegExMatch(text, "can only have \d+ of (?:this |the )?(?:shiny )?fruit active at once")
        return true
    if RegExMatch(text, "(?:max(?:imum|ed)?(?:ed)?(?: out)?|limit).{0,45}que(?:ue)?|que(?:ue)?.{0,30}(?:full|max(?:imum|ed)?|limit reached)")
        return true
    return !!RegExMatch(text,
        "(?:max(?:imum|ed)?\s+(?:(?:amount|number)\s+of\s+)?(?:fruits?\s+)?que(?:ue)?"
        . "|que(?:ue)?\s+(?:is\s+)?(?:full|max(?:imum|ed)?)"
        . "|(?:fruits?.{0,35}(?:max(?:imum)?|limit).{0,20}(?:reached|queued)"
        . "|(?:max(?:imum)?|limit).{0,35}fruits?.{0,20}(?:reached|queued)))")
}

readFruitStatusText() {
    return readClientRegion([650, 340, 620, 165]).ocr.Text
}

pressFruitKey(key) => pressGameHotkey(key, 140)

fruitClock() => A_TickCount

dismissFruitLimit() {
    global FRUIT_QUEST_BLOCKED_UNTIL := A_TickCount + 900000
    ; Only called after a fruit-limit message was positively recognized.
    leftClickMouseAndWait(clientPointToWindow(958, 717), 400)
}
