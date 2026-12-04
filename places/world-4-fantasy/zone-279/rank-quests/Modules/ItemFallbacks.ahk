#Requires AutoHotkey v2.0
; Lists accept exact names separated by |. No fixed catalog limits custom names.
splitItemList(text) {
    items := []
    for value in StrSplit(StrReplace(text, Chr(10), "|"), "|") {
        value := Trim(value, " " Chr(13) Chr(9))
        if (value != "")
            items.Push(value)
    }
    return items
}

itemIsExcluded(name, exclusions) {
    for excluded in splitItemList(exclusions) {
        if InStr(StrLower(name), StrLower(excluded))
            return true
    }
    return false
}

normalizeItemName(text) {
    return Trim(RegExReplace(StrLower(text), "[^a-z0-9]+", " "))
}

tooltipMatchesItem(itemDetails, name) {
    ; Whole name + tier boundary: Potion V must never match Potion VI/VII/VIII.
    return InStr(" " normalizeItemName(itemDetails) " ", " " normalizeItemName(name) " ") > 0
}

itemCandidates(primary, backups, exclusions, tier := "") {
    values := [], seen := Map()
    ; Generic legacy search values are expanded to explicit fallback names.
    generic := RegExMatch(Trim(primary), "i)^(?:potion|enchant)\s+[IVX]+$")
    source := (generic ? "" : primary "|") backups
    for name in splitItemList(source) {
        name := StrReplace(name, "{tier}", tier)
        if (InStr(name, "{") || itemIsExcluded(name, exclusions))
            continue
        if (tier != "" && !RegExMatch(name, "i)\s" tier "$"))
            continue
        candidateId := StrLower(name)
        if !seen.Has(candidateId) {
            seen[candidateId] := true
            values.Push(name)
        }
    }
    return values
}

readTooltipAt(point, expectedName := "") {
    MouseMove point[1], point[2]
    Sleep 500
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := A_TickCount + 5000
    try result := OCR.FromRect(wx + point[1] + 10, wy + point[2] + 10, 420, 230, , 2).Text
    finally OCR.AsyncDeadline := oldDeadline
    if (expectedName != "" && !tooltipMatchesItem(result, expectedName)) {
        bitmap := OCR.CreateBitmap(wx + point[1] + 10, wy + point[2] + 10, 420, 230, , 2)
        result .= " " readOutlinedBitmap(bitmap)
    }
    return result
}

capturePotionQuantityBadge(point) {
    ; Compare the visible badge rather than OCR's unreliable tiny outlined digits.
    ; Point is the verified first potion icon. Sample its quantity area only.
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    dc := DllCall("GetDC", "ptr", 0, "ptr")
    pixels := []
    try {
        Loop 24 {
            row := A_Index
            Loop 60 {
                color := DllCall("GetPixel", "ptr", dc, "int", wx + point[1] + 8 + A_Index,
                    "int", wy + point[2] - 48 + row, "uint")
                if (color == 0xFFFFFFFF)
                    throw Error("Potion badge could not be captured")
                pixels.Push(color)
            }
        }
    } finally {
        DllCall("ReleaseDC", "ptr", 0, "ptr", dc)
    }
    return pixels
}

quantityBadgeChanged(before, after) {
    if before.Length != after.Length
        return false
    changed := 0
    for index, value in before {
        if value != after[index]
            changed++
    }
    ; Require more than minor raster noise, and reject a wholesale menu change.
    return changed >= 4 && changed < before.Length * 0.75
}

consumePotionWithFallback(primary, tier, amount) {
    exclusions := getSetting("PotionExclusions")
    candidates := itemCandidates(primary, getSetting("PotionFallbacks"), exclusions, tier)
    openInventoryMenu()
    clickInventoryTab(3)
    try {
        for name in candidates {
            clickInventorySearchBox()
            enterSearchText(name)
            Sleep 500
            point := COORDS["Inventory"]["Potion1"]
            itemDetails := readTooltipAt(point, name)
            if (!tooltipMatchesItem(itemDetails, name) || itemIsExcluded(itemDetails, exclusions)) {
                writeToLogFile("Potion skipped: exact name/tier not verified for " name)
                continue
            }
            Loop Min(Max(1, Ceil(amount)), 10) {
                ; Recheck name each time because an exhausted stack may be replaced.
                itemDetails := readTooltipAt(point, name)
                if !tooltipMatchesItem(itemDetails, name)
                    return true
                moveMouseToCentreOfScreen()
                Sleep 200
                before := capturePotionQuantityBadge(point)
                leftClickMouseAndWait(point, 700)
                moveMouseToCentreOfScreen()
                Sleep 200
                after := capturePotionQuantityBadge(point)
                if !quantityBadgeChanged(before, after) {
                    writeToLogFile("Potion click unconfirmed; quantity badge unchanged: " name)
                    return false
                }
                writeToLogFile("Potion quantity badge changed after use: " name)
            }
            return true
        }
        writeToLogFile("No permitted potion fallback was verified")
        return false
    } catch as err {
        writeToLogFile("Potion use stopped: " err.Message)
        return false
    } finally {
        closeInventoryMenu()
        moveMouseToCentreOfScreen()
    }
}

upgradeWithFallback(kind, amount) {
    potion := kind == "Potion"
    primary := getSetting(potion ? "PotionToUpgrade" : "EnchantToUpgrade")
    backups := getSetting(potion ? "PotionUpgradeFallbacks" : "EnchantUpgradeFallbacks")
    exclusions := getSetting(potion ? "PotionExclusions" : "EnchantExclusions")
    mastery := getSetting(potion ? "PotionMasteryLevel99" : "EnchantMasteryLevel99") == "true"
    multiplier := getSetting(potion ? "PotionsRequiredForUpgrade" : "EnchantsRequiredForUpgrade")
    candidates := itemCandidates(primary, backups, exclusions)
    goToSupercomputer()
    clickMachineButton(COORDS["Supercomputer"][potion ? "UpgradePotions" : "UpgradeEnchants"])
    try {
        for name in candidates {
            selectSupercomputerSearchBox()
            enterSearchText(name)
            Sleep 500
            point := COORDS["Supercomputer"][mastery ? "Item1Mastery" : "Item1"]
            itemDetails := readTooltipAt(point, name)
            if (!tooltipMatchesItem(itemDetails, name) || itemIsExcluded(itemDetails, exclusions)) {
                writeToLogFile(kind " upgrade fallback unavailable/unverified: " name)
                continue
            }
            writeToLogFile(kind " upgrade selected: " name)
            findAngle(amount, multiplier, mastery, "")
            clickMachineOkButton()
            clickMachineSuccessButton()
            return true
        }
        writeToLogFile("No permitted " kind " upgrade fallback was verified")
        return false
    } catch as err {
        writeToLogFile(kind " upgrade stopped: " err.Message)
        return false
    } finally {
        closeSuperComputerMenu()
    }
}

deferQuestIds(ids) {
    global QUEST_RETRY_AFTER
    for deferredId in ids
        QUEST_RETRY_AFTER[deferredId] := A_TickCount + 120000
    writeToLogFile("Unavailable item quest deferred for two minutes so other quests can run")
}
