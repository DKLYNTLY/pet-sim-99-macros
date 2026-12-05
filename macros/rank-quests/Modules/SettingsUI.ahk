#Requires AutoHotkey v2.0
; Local persistence and setup UI. No gamepass detection or game input here.
localSettingsPath() {
    return A_ScriptDir "\Settings\Settings.local.ini"
}

getSetting(keyName) {
    for field in settingsCatalog() {
        if (StrLower(field[2]) = StrLower(keyName)) {
            keyName := field[2]  ; Use the catalog spelling for INI reads.
            defaultValue := IniRead(SETTINGS_INI, "Settings", keyName, field[5])
            return IniRead(localSettingsPath(), "Settings", keyName, defaultValue)
        }
    }
    throw Error("Unknown setting: " keyName)
}

putSetting(keyValue, keyName) {
    IniWrite keyValue, localSettingsPath(), "Settings", keyName
}

initializeSettings() {
    if (IniRead(localSettingsPath(), "Setup", "Complete", "false") != "true" || IniRead(localSettingsPath(), "Setup", "Version", "1") != "3") {
        if !showSettingsForm()
            ExitApp
    }
}

editSettings(*) {
    if POTION_IN_PROGRESS
        return
    ; This callback keeps the interrupted macro thread suspended until closed.
    if showSettingsForm()
        Reload  ; Reload cached delays, UI options, and hotkeys together.
}

showSettingsForm() {
    form := Gui("+AlwaysOnTop", "Dnydd Studios | Rank Quest Settings")
    form.SetFont("s10", "Segoe UI")
    form.AddText("x20 y15 w700", "Enter exact item names from your inventory. Answers stay on this PC.")
    form.AddText("x20 y40 w700", "Enter the world and zone where you plan to run the macro.")
    tabs := form.AddTab3("x20 y70 w720 h480", ["Location", "Pets", "Items", "Fallbacks", "Keys", "Quests", "Timing", "Fruit", "General", "Mastery", "Legacy"])
    controls := Map()
    rows := Map()
    for field in settingsCatalog() {
        group := field[1], key := field[2], label := field[3], kind := field[4]
        tabs.UseTab(group)
        row := rows.Has(group) ? rows[group] : 0
        rows[group] := row + 1
        y := 112 + row * (group == "Fallbacks" ? 75 : group == "Items" ? 30 : 33)
        form.AddText("x35 y" y " w365 h25", label)
        if (kind == "bool") {
            ctrl := form.AddCheckbox("x410 y" y " w300", "Enabled")
            ctrl.Value := getSetting(key) == "true"
        } else {
            ctrl := form.AddEdit("x410 y" y " w310 " (kind == "list" ? "h65 Multi" : "h25"), getSetting(key))
        }
        controls[key] := ctrl
    }
    tabs.UseTab("Mastery")
    form.AddText("x35 y225 w660", "Open the Masteries panel in Roblox before scanning.")
    scan := form.AddButton("x35 y260 w175", "Scan Masteries")
    scanStatus := form.AddText("x35 y305 w660 h44", "Unreadable levels keep their current values.")
    scan.OnEvent("Click", (*) => scanMasterySettings(form, controls, scanStatus))
    tabs.UseTab()
    form.AddText("x20 y560 w720", "Legacy options are retained for compatibility; disabled travel/hatching stays disabled.")
    save := form.AddButton("x410 y595 w160 Default", "Save and continue")
    cancel := form.AddButton("x590 y595 w130", "Cancel")
    state := {saved: false, done: false}
    save.OnEvent("Click", (*) => saveSetup(form, controls, state))
    cancel.OnEvent("Click", (*) => closeSetup(form, state))
    form.OnEvent("Close", (*) => closeSetup(form, state))
    form.OnEvent("Escape", (*) => closeSetup(form, state))
    form.Show("w760 h640")
    while !state.done
        Sleep 50
    return state.saved
}

closeSetup(form, state) {
    state.done := true
    form.Destroy()
}

saveSetup(form, controls, state) {
    pending := Map()
    for field in settingsCatalog() {
        key := field[2], kind := field[4]
        value := kind == "bool" ? (controls[key].Value ? "true" : "false") : Trim(controls[key].Value)
        if (kind == "mastery" && (!IsInteger(value) || value < 0 || value > 99)) {
            MsgBox "Enter a whole mastery level from 0 to 99.", "Check settings"
            return
        }
        if (kind == "number" && (!IsNumber(value) || value <= 0)) {
            MsgBox field[3] " must be a number greater than zero.", "Check settings"
            return
        }
        if (kind == "number" && key != "DelayModifier" && !IsInteger(value)) {
            MsgBox field[3] " must be a whole number.", "Check settings"
            return
        }
        if (kind == "key" && (value == "" || GetKeyVK(value) == 0)) {
            MsgBox field[3] ": enter one key, such as F8, F5, or 1.", "Check settings"
            return
        }
        if (kind == "text" && key != "PrivateServerLinkCode" && value == "") {
            MsgBox field[3] " cannot be blank.", "Check settings"
            return
        }
        if (kind == "list")
            value := StrReplace(StrReplace(value, Chr(13), ""), Chr(10), "|")
        pending[key] := value
    }
    usedKeys := Map()
    for key in ["PauseMacroKey", "ExitMacroKey", "SupercomputerKey", "CometKey", "CoinJarKey", "FruitKey", "SprinklerKey"] {
        vk := GetKeyVK(pending[key])
        if usedKeys.Has(vk) {
            MsgBox "Each macro/game key must be different: " key, "Check settings"
            return
        }
        usedKeys[vk] := true
    }
    for value in StrSplit(pending["ExtraFruitKeys"], "|") {
        key := Trim(value)
        if key == ""
            continue
        vk := GetKeyVK(key)
        if !vk || usedKeys.Has(vk) {
            MsgBox "Choose a different single key for each extra fruit: " key, "Check settings"
            return
        }
        usedKeys[vk] := true
    }
    ; Stage a complete file before replacing the saved answers.
    target := localSettingsPath()
    temp := target ".tmp"
    try {
        if FileExist(temp)
            FileDelete temp
        FileAppend "; Personal answers - do not upload this file." Chr(13) Chr(10), temp, "UTF-16"
        for key, value in pending
            IniWrite value, temp, "Settings", key
        IniWrite "true", temp, "Setup", "Complete"
        IniWrite "3", temp, "Setup", "Version"
        FileMove temp, target, 1
    } catch as err {
        MsgBox "Could not save settings: " err.Message, "Save failed"
        return
    }
    state.saved := true
    closeSetup(form, state)
}

; Clear and enter literal text slowly so Roblox can process every character.
enterSearchText(value) {
    SendEvent "^a"
    Sleep 150
    SendEvent "{Backspace}"
    Sleep 150
    Loop Parse value {
        SendEvent "{Text}" A_LoopField
        Sleep Integer(getSetting("SearchCharacterDelayMs"))
    }
    Sleep 500
}
