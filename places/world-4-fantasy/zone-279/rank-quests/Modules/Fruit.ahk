#Requires AutoHotkey v2.0
; Runs at startup and safe quest boundaries. Never interrupts a search/menu operation.
eatFruit(statusReader := readFruitStatusText, keyPresser := pressGameHotkey, clock := fruitClock, dismiss := dismissFruitLimit) {
    global NEXT_FRUIT_AT
    if (getSetting("EatFruit") != "true" || clock.Call() < NEXT_FRUIT_AT)
        return
    setCurrentAction("Filling fruit queue")
    reason := "press limit reached; queue-full message was not detected"
    presses := 0
    deadline := clock.Call() + 20000
    writeToLogFile("Fruit: starting bounded queue fill")
    try {
        Loop Integer(getSetting("FruitMaxPresses")) {
            if (clock.Call() >= deadline) {
                reason := "20-second limit reached; returning to quests"
                break
            }
            setCurrentAction("Fruit presses: " presses "/" getSetting("FruitMaxPresses"))
            keyPresser.Call(getSetting("FruitKey"))
            presses++
            statusText := statusReader.Call()
            if fruitQueueIsFull(statusText) {
                dismiss.Call()
                reason := "queue-full message detected"
                break
            }
            if RegExMatch(statusText, "i)(no|not enough|out of|don't have any|do not have any)\s+fruits?") {
                reason := "no fruit available"
                break
            }
        }
    } catch as err {
        reason := "stopped because status could not be read: " err.Message
    }
    ; One hour after the attempt finishes, including a bounded failed attempt.
    NEXT_FRUIT_AT := clock.Call() + 3600000
    writeToLogFile("Fruit: " presses " presses; " reason ". Next attempt in one hour.")
    setCurrentAction("Fruit finished")
}

fruitQueueIsFull(text) {
    ; Require queue/fruit context, not an unrelated MAX rank/upgrade label.
    text := RegExReplace(StrLower(text), "\s+", " ")
    if RegExMatch(text, "can only have \d+ of (?:this |the )?fruit active at once")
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
    activateRoblox()
    ; Screen-relative rectangle matches OCR.FromRect, even if the window moves.
    WinGetPos &x, &y, &width, &height, "ahk_exe RobloxPlayerBeta.exe"
    previousDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := A_TickCount + 5000
    try {
        return OCR.FromRect(x, y, width, height, , 1).Text
    } finally {
        OCR.AsyncDeadline := previousDeadline
    }
}

fruitClock() => A_TickCount

dismissFruitLimit() {
    global FRUIT_QUEST_BLOCKED_UNTIL := A_TickCount + 3600000
    ; Only called after a fruit-limit message was positively recognized.
    leftClickMouseAndWait(clientPointToWindow(958, 717), 400)
}
