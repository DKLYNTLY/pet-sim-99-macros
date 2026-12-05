treehouseTimingFields() {
    return [
        ["DoorTaps", "A taps before pressing E", 2, 0, 30],
        ["EntryTaps", "A taps after key confirmation", 6, 0, 30],
        ["TapHoldMs", "A tap duration (ms)", 60, 20, 500],
        ["TapGapMs", "Gap between A taps (ms)", 120, 0, 2000],
        ["HomeDelaySeconds", "Wait after Home (seconds)", 15, 0, 120]
    ]
}

getSetting(keyName, fallback := "") {
    templateValue := IniRead(SETTINGS_INI, "Settings", keyName, fallback)
    return IniRead(TREEHOUSE_LOCAL_SETTINGS, "Settings", keyName, templateValue)
}

loadTreehouseSettings() {
    values := Map()
    for field in treehouseTimingFields() {
        raw := getSetting(field[1], field[3])
        values[field[1]] := IsInteger(raw) && raw >= field[4] && raw <= field[5] ? Integer(raw) : field[3]
    }
    values["PauseMacroKey"] := getSetting("PauseMacroKey", "F8")
    values["ExitMacroKey"] := getSetting("ExitMacroKey", "F5")
    values["PreferredRewards"] := getSetting("PreferredRewards", "Huge Lumi Axolotl|Overload Charm|XP Charm|Glittering Charm")
    return values
}

treehousePreferredOrder(text) {
    order := Map()
    for name in StrSplit(text, "|", " " Chr(9) Chr(13) Chr(10)) {
        if name = ""
            continue
        if !ITEM_MAP.Has(name)
            throw Error("Unknown reward: " name)
        if order.Has(name)
            throw Error("Enter each preferred reward once: " name)
        order[name] := order.Count + 1
    }
    return order
}

editTreehouseSettings(*) {
    releaseTreehouseKey()
    form := Gui("+AlwaysOnTop +Owner" mainGui.Hwnd, "Dnydd Studios | Treehouse Settings")
    form.SetFont("s10", "Segoe UI")
    tabs := form.AddTab3("x16 y16 w500 h255", ["Timing", "Rewards", "Keys"])
    controls := Map()
    tabs.UseTab("Timing")
    for index, field in treehouseTimingFields() {
        y := 56 + (index - 1) * 36
        form.AddText("x34 y" (y + 4) " w310", field[2])
        controls[field[1]] := form.AddEdit("x360 y" y " w118 Number", TREEHOUSE_SETTINGS[field[1]])
    }

    tabs.UseTab("Rewards")
    form.AddText("x34 y52 w450 h42", "Rarity comes first. For equal rarity, put preferred rewards in order, one per line.")
    controls["PreferredRewards"] := form.AddEdit("x34 y100 w450 h146 Multi",
        StrReplace(TREEHOUSE_SETTINGS["PreferredRewards"], "|", Chr(10)))

    tabs.UseTab("Keys")
    form.AddText("x34 y60 w290", "Pause or resume")
    controls["PauseMacroKey"] := form.AddEdit("x360 y56 w118", TREEHOUSE_SETTINGS["PauseMacroKey"])
    form.AddText("x34 y96 w290", "Stop the macro")
    controls["ExitMacroKey"] := form.AddEdit("x360 y92 w118", TREEHOUSE_SETTINGS["ExitMacroKey"])
    form.AddText("x34 y139 w450 h44", "Enter one keyboard key for each action, such as F8 or F5.")
    tabs.UseTab()

    feedback := form.AddText("x16 y281 w500 h40", "")
    save := form.AddButton("x290 y328 w130 Default", "Save and continue")
    cancel := form.AddButton("x430 yp w86", "Cancel")
    state := {done: false}
    save.OnEvent("Click", (*) => saveTreehouseSettings(form, controls, feedback, state))
    cancel.OnEvent("Click", (*) => closeTreehouseSettings(form, state))
    form.OnEvent("Close", (*) => closeTreehouseSettings(form, state))
    form.OnEvent("Escape", (*) => closeTreehouseSettings(form, state))
    form.Show("w532 h372")
    while !state.done
        Sleep 50
    try activateRoblox()
}

closeTreehouseSettings(form, state) {
    state.done := true
    form.Destroy()
}

saveTreehouseSettings(form, controls, feedback, state) {
    global TREEHOUSE_SETTINGS, TREEHOUSE_PREFERRED_ORDER
    pending := Map()
    try {
        for field in treehouseTimingFields() {
            raw := Trim(controls[field[1]].Value)
            if !IsInteger(raw) || raw < field[4] || raw > field[5]
                throw Error(field[2] " must be a whole number from " field[4] " to " field[5] ".")
            pending[field[1]] := Integer(raw)
        }

        keys := Map()
        for field in ["PauseMacroKey", "ExitMacroKey"] {
            key := Trim(controls[field].Value)
            code := GetKeyVK(key)
            if !code || !GetKeySC(key) || code = GetKeyVK("A") || code = GetKeyVK("E")
                || code = GetKeyVK("S") || code = GetKeyVK("F11")
                throw Error("Choose a single keyboard key other than A, E, S, or F11.")
            if keys.Has(code)
                throw Error("The pause and stop keys must be different.")
            keys[code] := true
            pending[field] := GetKeyName(key)
        }

        pending["PreferredRewards"] := ""
        for line in StrSplit(controls["PreferredRewards"].Value, Chr(10), " " Chr(9) Chr(13)) {
            if line != ""
                pending["PreferredRewards"] .= (pending["PreferredRewards"] = "" ? "" : "|") line
        }
        order := treehousePreferredOrder(pending["PreferredRewards"])
        writeTreehouseSettings(pending)
        defineHotKeys(pending)
    } catch as err {
        feedback.Text := err.Message
        return
    }
    TREEHOUSE_SETTINGS := pending
    TREEHOUSE_PREFERRED_ORDER := order
    pauseButton.Text := "⏸ &Pause (" pending["PauseMacroKey"] ")"
    closeTreehouseSettings(form, state)
}

writeTreehouseSettings(values) {
    pending := TREEHOUSE_LOCAL_SETTINGS ".tmp"
    try {
        if FileExist(TREEHOUSE_LOCAL_SETTINGS)
            FileCopy TREEHOUSE_LOCAL_SETTINGS, pending, true
        else {
            if FileExist(pending)
                FileDelete pending
            FileAppend "; Treehouse settings on this PC." Chr(13) Chr(10), pending, "UTF-16"
        }
        for key, value in values
            IniWrite value, pending, "Settings", key
        FileMove pending, TREEHOUSE_LOCAL_SETTINGS, true
    } finally {
        if FileExist(pending)
            FileDelete pending
    }
}
