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
    expected := normalizeItemName(name)
    ; Windows OCR reads the two strokes in the Coins II tooltip as 11.
    if RegExMatch(expected, "^(.* )([ivx]+)$", &tier)
        expected := tier[1] StrReplace(tier[2], "i", "[i1l]")
    for line in StrSplit(itemDetails, Chr(10)) {
        normalized := normalizeItemName(line)
        if RegExMatch(normalized, "^" expected "(?:$| (?:basic|rare|epic|legendary|mythical|exotic|divine|superior|celestial)\b)")
            return true
    }
    return false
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

findVerifiedItem(points, name, exclusions, inventory := false) {
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    WinGetClientPos &cx, &cy, &width, &height, "ahk_exe RobloxPlayerBeta.exe"
    deadline := A_TickCount + 4500
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := deadline
    try {
        for point in points {
            if A_TickCount >= deadline
                break
            MouseMove point[1], point[2]
            activateMouseHover()
            Sleep 250
            x := Max(cx, wx + point[1] - 380)
            y := Max(cy, wy + point[2] - 230)
            right := Min(cx + width, wx + point[1] + 500)
            bottom := Min(cy + height, wy + point[2] + 300)
            result := OCR.FromRect(x, y, right - x, bottom - y, , 2)
            details := ""
            searchY := wy + (inventory ? COORDS["Inventory"]["Search"][2] : COORDS["Supercomputer"]["Search"][2])
            for line in result.Lines {
                if line.Words.Length && Abs(y + line.Words[1].Y - searchY) > 40
                    details .= line.Text Chr(10)
            }
            ; The right-side card can be lost among labels in the wider crop.
            if !tooltipMatchesItem(details, name) && right - (wx + point[1] + 12) >= 80 && bottom - (wy + point[2] + 5) >= 60 {
                cardX := wx + point[1] + 12
                cardY := wy + point[2] + 5
                card := OCR.FromRect(cardX, cardY, Min(390, right - cardX), bottom - cardY, , 2)
                for line in card.Lines
                    details .= line.Text Chr(10)
            }
            ; Require the full name on a tooltip line, below the search field.
            if tooltipMatchesItem(details, name) && !itemIsExcluded(details, exclusions)
                return point
        }
    } catch as err {
        writeToLogFile("Item hover scan ended: " err.Message)
    } finally {
        OCR.AsyncDeadline := oldDeadline
    }
    return false
}

potionResultPoints() {
    points := []
    Loop 6
        points.Push(clientPointToWindow(480 + (A_Index - 1) * 95, 330))
    return points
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

potionQuestRemaining(text, tier, scannedAmount) {
    remaining := Max(0, Floor(scannedAmount))
    pattern := "i)\bUse\s+(\d+)\s+Tier\s+" StrReplace(tier, "I", "[I1l]") "\s+Potions?\b"
    offset := 1
    while RegExMatch(text, pattern, &match, offset) {
        remaining := Min(remaining, Integer(match[1]))
        offset := match.Pos + match.Len
    }
    return remaining
}

potionMenuAmount(label) {
    if RegExMatch(Trim(label), "i)^[>›❯ ]*Consume(?:\s+(5|10|25|50))?$", &match)
        return match[1] == "" ? 1 : Integer(match[1])
    return 0
}

clickPotionAmount(point, remaining) {
    if remaining < 5 {
        leftClickMouseAndWait(point, 700)
        return 1
    }

    rightClickMouseAndWait(point, 350)
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    WinGetClientPos &cx, &cy, &width, &height, "ahk_exe RobloxPlayerBeta.exe"
    x := Max(cx, wx + point[1] - 310)
    y := Max(cy, wy + point[2] - 370)
    right := Min(cx + width, wx + point[1] + 330)
    bottom := Min(cy + height, wy + point[2] + 420)
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := A_TickCount + 4000
    try result := OCR.FromRect(x, y, right - x, bottom - y, , 2)
    finally OCR.AsyncDeadline := oldDeadline

    best := 0
    for line in result.Lines {
        count := potionMenuAmount(line.Text)
        if count <= best || count > remaining
            continue
        best := count
        word := line.Words[1]
        target := screenPointToWindow(x + word.X + word.W / 2, y + word.Y + word.H / 2)
    }
    if best {
        leftClickMouseAndWait(target, 700)
        return best
    }
    return 0
}

consumePotionWithFallback(primary, tier, amount) {
    exclusions := getSetting("PotionExclusions")
    candidates := itemCandidates(primary, getSetting("PotionFallbacks"), exclusions, tier)
    remaining := Max(0, Floor(amount))
    try remaining := potionQuestRemaining(readClientRegion([1530, 380, 388, 317]).ocr.Text, tier, remaining)
    if !remaining
        return true
    openInventoryMenu()
    clickInventoryTab(3)
    try {
        for name in candidates {
            clickInventorySearchBox()
            enterSearchText(name)
            Sleep 500
            point := findVerifiedItem(potionResultPoints(), name, exclusions, true)
            if !point {
                writeToLogFile("Potion result could not be matched: " name)
                continue
            }
            Loop 12 {
                if remaining <= 0
                    break
                ; Recheck name each time because an exhausted stack may be replaced.
                if A_Index > 1 && !findVerifiedItem([point], name, exclusions, true)
                    return true
                moveMouseToCentreOfScreen()
                Sleep 200
                before := capturePotionQuantityBadge(point)
                used := clickPotionAmount(point, remaining)
                if !used {
                    writeToLogFile("No recognized potion quantity at or below " remaining)
                    return false
                }
                moveMouseToCentreOfScreen()
                Sleep 200
                after := capturePotionQuantityBadge(point)
                if !quantityBadgeChanged(before, after) {
                    writeToLogFile("Potion click unconfirmed; quantity badge unchanged: " name)
                    return false
                }
                remaining -= used
                writeToLogFile("Used potion batch " used "; quest estimate remaining: " remaining " (" name ")")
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
            points := [point]
            Loop 3
                points.Push([point[1] + A_Index * COORDS["Supercomputer"]["ItemOffset"][1], point[2]])
            selected := findVerifiedItem(points, name, exclusions)
            if !selected {
                writeToLogFile(kind " upgrade fallback unavailable/unverified: " name)
                continue
            }
            writeToLogFile(kind " upgrade selected: " name)
            findAngle(amount, multiplier, mastery, "", selected)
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
