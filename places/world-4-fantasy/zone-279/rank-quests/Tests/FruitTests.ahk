#Requires AutoHotkey v2.0
#Include "%A_ScriptDir%\..\Modules\Fruit.ahk"
global NEXT_FRUIT_AT := 0
global count := 0
global lastLog := ""
try {
    for text in ["Max queue!", "Maximum fruit queue reached", "Your queue is full", "Maximum amount of fruits queued"] {
        if !fruitQueueIsFull(text)
            throw Error("Missed message: " text)
    }
    for text in ["MAX RANK", "Maximum pets", "Fruit finished", "Make golden pets"] {
        if fruitQueueIsFull(text)
            throw Error("False match: " text)
    }
    eatFruit((*) => count >= 3 ? "Max queue!" : "", pressTest)
    if count != 3 || NEXT_FRUIT_AT <= A_TickCount
        throw Error("Queue full did not stop/schedule correctly")
    eatFruit((*) => "", pressTest)
    if count != 3
        throw Error("Hourly deadline not respected")
    NEXT_FRUIT_AT := 0
    count := 0
    eatFruit((*) => "", pressTest)
    if count != 5 || !InStr(lastLog, "press limit reached")
        throw Error("Press cap was not enforced")
    NEXT_FRUIT_AT := 0
    count := 0
    eatFruit((*) => "You have no fruit", pressTest)
    if count != 1 || !InStr(lastLog, "no fruit available")
        throw Error("Empty inventory was not handled")
    FileAppend "PASS: queue recognition, immediate run, full stop, hourly deadline, press cap, empty inventory.", "*"
    ExitApp
} catch as err {
    FileAppend err.Message, "*"
    ExitApp 1
}
pressTest(*) {
    global count
    count++
}
getSetting(key) {
    return key == "EatFruit" ? "true" : key == "FruitMaxPresses" ? "5" : "2"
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
