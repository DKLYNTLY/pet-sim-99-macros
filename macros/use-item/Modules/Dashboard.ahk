#Requires AutoHotkey v2.0

UseItemTimingFields() {
    return [
        ["TypingMs", "Delay between search characters (ms)", Integer(getSetting("SearchCharacterDelayMs")), 0, 1000],
        ["SearchMs", "Time to verify Search (ms)", 2800, 500, 15000],
        ["MenuMs", "Time to read the item menu (ms)", 2200, 500, 15000],
        ["BatchMs", "Time to verify a batch (ms)", 4500, 1000, 30000]
    ]
}

UseItemSettingsFile() => A_ScriptDir "\Settings.local.ini"

LoadUseItemSettings() {
    file := UseItemSettingsFile()
    settings := Map()
    for field in UseItemTimingFields() {
        value := IniRead(file, "Timing", field[1], field[3])
        settings[field[1]] := IsInteger(value) && value >= field[4] && value <= field[5] ? Integer(value) : field[3]
    }
    maxBatch := IniRead(file, "Batch", "Maximum", 100)
    settings["Maximum"] := RegExMatch(maxBatch, "^(1|5|10|20|30|50|100)$") ? Integer(maxBatch) : 100
    settings["Reopen"] := IniRead(file, "Batch", "Reopen", 1) = 1
    return settings
}

SaveUseItemSettings(settings, name) {
    file := UseItemSettingsFile()
    temp := file ".tmp"
    for field in UseItemTimingFields()
        IniWrite settings[field[1]], temp, "Timing", field[1]
    IniWrite settings["Maximum"], temp, "Batch", "Maximum"
    IniWrite settings["Reopen"] ? 1 : 0, temp, "Batch", "Reopen"
    IniWrite name, temp, "Batch", "SelectedItem"
    FileMove temp, file, 1
}

ShowUseItemDashboard() {
    global UseItemApp
    name := IniRead(UseItemSettingsFile(), "Batch", "SelectedItem", "")
    window := Gui("+AlwaysOnTop", "Dnyd Studios | Use Item")
    window.SetFont(, "Segoe UI")
    status := window.AddListView("r1 w620 NoSortHdr", ["Item", "Remaining", "Used", "Last batch", "Status"])
    for index, width in [230, 82, 70, 80, 150]
        status.ModifyCol(index, width)
    status.Add(, name, "", "", "", "")
    activity := window.AddListView("xs r1 w620 NoSortHdr", ["Action", "Requirement"])
    activity.ModifyCol(1, 295)
    activity.ModifyCol(2, 315)
    activity.Add(, "Ready", "Pinned required in the Roblox Items tab")

    start := window.AddButton("xs w84 Default", "&Start")
    pause := window.AddButton("yp w100", "&Pause (F8)")
    stop := window.AddButton("yp w84", "&End (F5)")
    change := window.AddButton("yp w105", "&Change Item")
    settings := window.AddButton("yp w85", "&Settings")
    UseItemApp := {window: window, status: status, activity: activity, start: start, pause: pause,
        change: change, settings: settings, values: LoadUseItemSettings(), name: name,
        running: false, paused: false, pausedSince: 0, pausedMs: 0, resumeFocus: false,
        used: 0, remaining: "", batch: ""}
    start.OnEvent("Click", StartSelectedItem)
    pause.OnEvent("Click", ToggleUseItemPause)
    stop.OnEvent("Click", (*) => ExitApp())
    change.OnEvent("Click", ChangeSelectedItem)
    settings.OnEvent("Click", EditUseItemSettings)
    window.OnEvent("Close", (*) => ExitApp())
    pause.Enabled := false
    SetUseItemStatus(name = "" ? "Choose an item" : "Ready")
    window.Show("Hide")
    window.GetPos(, , &width)
    window.Show("x" Max(0, A_ScreenWidth - width) " y0")
}

ChangeSelectedItem(*) {
    app := UseItemApp
    if app.running
        return
    name := PickItem(app.window.Hwnd)
    if name = ""
        return
    try SaveUseItemSettings(app.values, name)
    catch as err {
        MsgBox(err.Message, "Could not save the item")
        return
    }
    app.name := name
    app.used := 0, app.remaining := "", app.batch := ""
    SetUseItemStatus("Ready")
}

StartSelectedItem(*) {
    app := UseItemApp
    if app.running
        return
    if app.name = ""
        ChangeSelectedItem()
    if app.name = ""
        return
    app.running := true
    app.paused := false, app.pausedSince := 0, app.pausedMs := 0, app.resumeFocus := false
    app.used := 0, app.remaining := "", app.batch := ""
    app.start.Enabled := app.change.Enabled := app.settings.Enabled := false
    app.pause.Enabled := true
    SetUseItemStatus("Starting")
    SetTimer RunSelectedItem, -1
}

ToggleUseItemPause(*) {
    app := UseItemApp
    if !app.running
        return
    if !app.paused {
        PauseUseItem("Press F8 to resume")
        return
    }
    app.pausedMs += A_TickCount - app.pausedSince
    app.paused := false
    app.resumeFocus := true
    app.pause.Text := "&Pause (F8)"
    SetUseItemStatus("Running", "Resuming the current action")
}

PauseUseItem(action) {
    app := UseItemApp
    if !app.paused {
        app.pausedSince := A_TickCount
        app.paused := true
        app.pause.Text := "&Resume (F8)"
    }
    SetUseItemStatus("Paused", action)
}

ActiveUseItemTick() {
    app := UseItemApp
    now := app.paused ? app.pausedSince : A_TickCount
    return now - app.pausedMs
}

SetUseItemStatus(status, action := "") {
    app := UseItemApp
    name := app.name = "" ? "Choose an item" : app.name
    app.status.Modify(1, , name, app.remaining, app.used, app.batch, status)
    if !app.paused || status = "Paused"
        app.activity.Modify(1, , action = "" ? status : action)
}

EditUseItemSettings(*) {
    app := UseItemApp
    if app.running
        return
    form := Gui("+AlwaysOnTop +Owner" app.window.Hwnd, "Dnyd Studios | Use Item Settings")
    form.SetFont("s10", "Segoe UI")
    tabs := form.AddTab3("xm ym w470 h210", ["Timing", "Batches"])
    controls := Map()
    tabs.UseTab("Timing")
    for index, field in UseItemTimingFields() {
        y := 54 + (index - 1) * 34
        form.AddText("x28 y" (y + 3) " w286", field[2])
        controls[field[1]] := form.AddEdit("x322 y" y " w118 Number", app.values[field[1]])
    }
    tabs.UseTab("Batches")
    form.AddText("x28 y58 w280", "Largest batch the macro can choose")
    maximum := form.AddDropDownList("x322 y53 w118", ["100", "50", "30", "20", "10", "5", "1"])
    for index, count in [100, 50, 30, 20, 10, 5, 1] {
        if app.values["Maximum"] = count {
            maximum.Choose(index)
            break
        }
    }
    reopen := form.AddCheckBox("x28 y96", "Reopen the inventory if Roblox closes it")
    reopen.Value := app.values["Reopen"]
    form.AddText("x28 y136 w400", "Pin the item in Roblox before starting. The macro uses the largest available batch that fits the stack.")
    tabs.UseTab()
    feedback := form.AddText("xm w470 h34", "")
    form.AddButton("xm w100 Default", "Save").OnEvent("Click", SaveSettings)
    form.AddButton("yp w90", "Cancel").OnEvent("Click", (*) => form.Destroy())
    form.OnEvent("Close", (*) => form.Destroy())
    form.OnEvent("Escape", (*) => form.Destroy())
    form.Show()

    SaveSettings(*) {
        try {
            values := Map()
            for field in UseItemTimingFields() {
                value := Trim(controls[field[1]].Value)
                if !IsInteger(value) || value < field[4] || value > field[5]
                    throw Error(field[2] " must be between " field[4] " and " field[5] ".")
                values[field[1]] := Integer(value)
            }
            values["Maximum"] := Integer(maximum.Text)
            values["Reopen"] := reopen.Value
            SaveUseItemSettings(values, app.name)
            app.values := values
            form.Destroy()
        } catch as err {
            feedback.Text := err.Message
        }
    }
}
