#Requires AutoHotkey v2.0

typeInventorySearch(value, checkInput := () => 0, characterDelay?) {
    checkInput()
    Send "^a"
    enterSearchText(value, checkInput, characterDelay?)
}

clickInventoryPoint(x, y, button := "Left") {
    suffix := button = "Right" ? ", Right" : ""
    SendEvent "{Click, " x ", " y ", 1" suffix "}"
}

inventorySlotHasResult(x, y) {
    return !PixelSearch(&foundX, &foundY, x, y, x, y, 0xFFFFFF, 5)
}

activateMouseHover() {
    Sleep 50
    MouseMove 1, 1, , "R"
    Sleep 50
    MouseMove -1, -1, , "R"
    Sleep 50
}

; Clear and enter literal text slowly so Roblox can process every character.
enterSearchText(value, checkInput := () => 0, characterDelay?) {
    if !IsSet(characterDelay)
        characterDelay := Integer(getSetting("SearchCharacterDelayMs"))
    checkInput()
    SendEvent "^a"
    Sleep 150
    checkInput()
    SendEvent "{Backspace}"
    Sleep 150
    Loop Parse value {
        checkInput()
        SendEvent "{Text}" A_LoopField
        Sleep characterDelay
    }
    Sleep 500
}
