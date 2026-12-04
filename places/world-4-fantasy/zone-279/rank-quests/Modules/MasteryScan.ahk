#Requires AutoHotkey v2.0

parseMasteryLevels(lines) {
    levels := Map(), conflicts := Map()
    for index, line in lines {
        if !RegExMatch(line, "i)^\s*(pets?|potions?|enchants?)\b(?:\s+mastery)?(.*)$", &label)
            continue
        kind := SubStr(StrLower(label[1]), 1, 3)
        value := Trim(label[2])
        if value == "" && index < lines.Length
            value := Trim(lines[index + 1])
        if !RegExMatch(value, "i)^\W*(?:level\s*|lv\.?\s*)?(\d{1,2})(?:\s*/\s*99)?\s*$", &levelMatch)
            continue
        level := Integer(levelMatch[1])
        if level < 1 || level > 99
            continue
        key := kind == "pet" ? "RecipePetsMastery" : kind == "pot" ? "RecipePotionsMastery" : "RecipeEnchantsMastery"
        if levels.Has(key) && levels[key] != level
            conflicts[key] := true
        levels[key] := level
    }
    for key in conflicts
        levels.Delete(key)
    return levels
}

masteryRecipeDiscount(kind, level, rainbow := false) {
    if kind == "Pet"
        return level >= 99 ? 2 : level >= (rainbow ? 90 : 60) ? 1 : 0
    if kind == "Enchant" && level >= 90
        return 2
    return level >= 60 ? 1 : 0
}

scanMasterySettings(form, controls, status) {
    global guiMain
    ; Start only from the panel the player opened. Never click the game to locate it.
    form.Hide()
    hiddenMain := false
    try {
        if IsSet(guiMain) {
            guiMain.Hide()
            hiddenMain := true
        }
        if !WinExist("ahk_exe RobloxPlayerBeta.exe")
            throw Error("Open Roblox and show the Masteries panel first.")
        WinActivate "ahk_exe RobloxPlayerBeta.exe"
        if !WinWaitActive("ahk_exe RobloxPlayerBeta.exe", , 2)
            throw Error("Roblox did not come to the front.")
        Sleep 300
        crop := readClientRegion([320, 155, 1280, 690]).ocr
        if !RegExMatch(crop.Text, "i)\bmaster(?:y|ies)\b")
            throw Error("Open the Masteries panel in Roblox first.")
        lines := []
        for line in crop.Lines
            lines.Push(line.Text)
        values := parseMasteryLevels(lines)
        if !values.Count
            throw Error("No clear levels found. You can enter them here.")
        for key, level in values
            controls[key].Value := level
        status.Text := "Read " values.Count " mastery level(s). Review them, then Save."
    } catch as err {
        status.Text := err.Message
    } finally {
        if hiddenMain
            guiMain.Show("NA")
        form.Show()
    }
}
