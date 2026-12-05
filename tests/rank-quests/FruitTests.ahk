#Requires AutoHotkey v2.0
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\Fruit.ahk"
global NEXT_FRUIT_AT := 0
global count := 0
global lastLog := ""
global extraKeys := "", attemptedKeys := ""
global refillEnabled := true
try {
    for text in ["Max queue!", "Maximum fruit queue reached", "Your queue is full", "Maximum amount of fruits queued", "Your fruit queue is at max!", "You reached the maximum amount in your fruit queue"] {
        if !fruitQueueIsFull(text)
            throw Error("Missed message: " text)
    }
    for text in ["MAX RANK", "Maximum pets", "Fruit finished", "Make golden pets"] {
        if fruitQueueIsFull(text)
            throw Error("False match: " text)
    }
    eatFruit((*) => count >= 3 ? "Max queue!" : "", pressTest, fruitClock, (*) => 0)
    if count != 3 || NEXT_FRUIT_AT <= A_TickCount
        throw Error("Queue full did not stop/schedule correctly")
    eatFruit((*) => "", pressTest, fruitClock, (*) => 0)
    if count != 3
        throw Error("Hourly deadline not respected")
    NEXT_FRUIT_AT := 0
    count := 0
    eatFruit((*) => "", pressTest, fruitClock, (*) => 0)
    if count != 5 || !InStr(lastLog, "press limit reached")
        throw Error("Press cap was not enforced")
    NEXT_FRUIT_AT := 0
    count := 0
    eatFruit((*) => "You have no fruit", pressTest, fruitClock, (*) => 0)
    if count != 1 || !InStr(lastLog, "no fruit available")
        throw Error("Empty inventory was not handled")
    NEXT_FRUIT_AT := 0
    count := 0
    global fakeNow := 0
    eatFruit(slowStatus, pressTest, (*) => fakeNow, (*) => 0)
    if count != 1 || !InStr(lastLog, "20-second limit")
        throw Error("Time limit was not enforced")
    NEXT_FRUIT_AT := 0
    count := 0
    eatFruit(failedStatus, pressTest, fruitClock, (*) => 0)
    if !InStr(lastLog, "status could not be read")
        throw Error("OCR failure did not return")
    NEXT_FRUIT_AT := 0
    extraKeys := "4|2|7"
    attemptedKeys := ""
    eatFruit((*) => "You can only have 20 of this shiny fruit active at once!", pressTest, fruitClock, (*) => 0)
    if attemptedKeys != "247"
        throw Error("Fruit slots did not stop and advance in order")
    refillEnabled := false
    NEXT_FRUIT_AT := 0
    eatFruit((*) => "", pressTest, fruitClock, (*) => 0)
    if attemptedKeys != "247"
        throw Error("Disabled refills still pressed keys")
    FileAppend "PASS: time limit, OCR failure,  queue recognition, immediate run, full stop, hourly deadline, press cap, empty inventory.", "*"
    ExitApp
} catch as err {
    FileAppend err.Message, "*"
    ExitApp 1
}
pressTest(key) {
    global count, attemptedKeys
    attemptedKeys .= key
    count++
}
getSetting(key) {
    if key == "EatFruit"
        return refillEnabled ? "true" : "false"
    if key == "ExtraFruitKeys"
        return extraKeys
    return key == "FruitMaxPresses" ? "5" : "2"
}
writeToLogFile(text) {
    global lastLog := text
}
setCurrentAction(*) {
}
activateRoblox() {
}
pressGameHotkey(*) {
}
class OCR {
    static FromRect(*) {
        throw Error("Live OCR must not run during tests")
    }
}

slowStatus(*) {
    global fakeNow := 21000
    return ""
}
failedStatus(*) {
    throw Error("Simulated OCR timeout")
}

clientPointToWindow(*) => [0, 0]
leftClickMouseAndWait(*) => 0

readClientRegion(*) => {ocr: {Text: ""}}
