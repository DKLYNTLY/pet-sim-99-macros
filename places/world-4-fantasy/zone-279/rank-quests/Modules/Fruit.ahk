#Requires AutoHotkey v2.0
; Runs at startup and safe quest boundaries. Never interrupts a search/menu operation.
eatFruit(statusReader := readFruitStatusText, keyPresser := pressGameHotkey) {
    global NEXT_FRUIT_AT
    if (getSetting("EatFruit") != "true" || A_TickCount < NEXT_FRUIT_AT)
        return
    setCurrentAction("Filling fruit queue")
    reason := "press limit reached; queue-full message was not detected"
    presses := 0
    try {
        Loop Integer(getSetting("FruitMaxPresses")) {
            keyPresser.Call(getSetting("FruitKey"))
            presses++
            statusText := statusReader.Call()
            if fruitQueueIsFull(statusText) {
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
    NEXT_FRUIT_AT := A_TickCount + 3600000
    writeToLogFile("Fruit: " presses " presses; " reason ". Next attempt in one hour.")
    setCurrentAction("Fruit finished")
}

fruitQueueIsFull(text) {
    ; Require queue/fruit context, not an unrelated MAX rank/upgrade label.
    text := RegExReplace(StrLower(text), "\s+", " ")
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
    return OCR.FromRect(x, y, width, height, , 1).Text
}
