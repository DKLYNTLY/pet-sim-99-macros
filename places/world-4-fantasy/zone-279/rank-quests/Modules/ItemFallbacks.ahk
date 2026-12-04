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
    ; Some tooltip layouts omit "Potion" or wrap this longer name.
    treasurePotion := RegExMatch(expected, "^treasure hunter potion [ivx]+$")
    if treasurePotion
        itemDetails := RegExReplace(itemDetails, "i)treasure\s+hunter\s+(?:potion\s+)?([ivx1l]+)\b", "Treasure Hunter Potion $1")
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
    deadline := A_TickCount + (InStr(name, "Treasure Hunter", false) ? 7500 : 4500)
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := deadline
    try {
        for point in points {
            if A_TickCount >= deadline
                break
            MouseMove point[1], point[2]
            activateMouseHover()
            Sleep 400
            ; The tooltip starts just beside the cursor. Read it before the noisy inventory.
            cardX := wx + point[1] + 8
            cardY := wy + point[2] + 8
            if cardX + 350 <= cx + width && cardY + 115 <= cy + height {
                card := OCR.FromRect(cardX, cardY, 350, 115, , 2)
                details := ""
                for line in card.Lines
                    details .= line.Text Chr(10)
                if tooltipMatchesItem(details, name) && !itemIsExcluded(name, exclusions)
                    return point
            }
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
            if tooltipMatchesItem(details, name) && !itemIsExcluded(name, exclusions)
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
    Loop 11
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
        Loop 12 {
            row := A_Index * 2
            Loop 30 {
                color := DllCall("GetPixel", "ptr", dc, "int", wx + point[1] + 8 + A_Index * 2,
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
    return changed >= 2 && changed < before.Length * 0.75
}

potionQuestRemaining(text, tier, scannedAmount, capToScan := true) {
    remaining := Max(0, Floor(scannedAmount))
    pattern := "i)\bUse\s+([0-9OIl,]+)\s+Tier\s+" StrReplace(tier, "I", "[I1l]") "\s+Potions?\b"
    if RegExMatch(text, pattern, &match) {
        digits := StrReplace(StrReplace(StrReplace(StrReplace(StrUpper(match[1]), ",", ""), "O", "0"), "I", "1"), "L", "1")
        count := Integer(digits)
        ; The quest wording already reports remaining. Do not append HUD progress digits.
        return capToScan ? Min(remaining, count) : count
    }
    return remaining
}

potionMenuAmount(label) {
    ; Normalize only observed OCR substitutions in the quantity suffix.
    if !RegExMatch(Trim(label), "i)^(?:[>›❯Y3 ]+)?Consume[ .-]*([0-9IOS]*)$", &match)
        return 0
    digits := StrUpper(match[1])
    digits := StrReplace(StrReplace(StrReplace(digits, "I", "1"), "O", "0"), "S", "5")
    if digits == ""
        return 1
    return RegExMatch(digits, "^(5|10|25|50)$") ? Integer(digits) : 0
}

clickPotionAmount(point, remaining) {
    if remaining < 5 {
        leftClickMouseAndWait(point, 700)
        return 1
    }

    setCurrentAction("Reading potion batch menu")
    ; The verifier leaves the cursor on this slot. Open the menu in place.
    SendEvent "{Click Right}"
    Sleep 260
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    WinGetClientPos &cx, &cy, &width, &height, "ahk_exe RobloxPlayerBeta.exe"
    x := Max(cx, wx + point[1] - 310)
    y := Max(cy, wy + point[2] - 370)
    right := Min(cx + width, wx + point[1] + 330)
    bottom := Min(cy + height, wy + point[2] + 420)
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := A_TickCount + 4000
    try {
        ; The menu opens beside the icon. Read that side first to avoid mixing
        ; inventory labels and the right-side quest tracker into menu rows.
        menuX := wx + point[1] + 15
        menuY := Max(cy, wy + point[2] - 100)
        menuRight := Min(cx + width, menuX + 310)
        menuBottom := Min(cy + height, menuY + 430)
        if menuRight - menuX >= 100
            rows := readPotionMenuRows(menuX, menuY, menuRight, menuBottom)
        else
            rows := Map()
        if !rows.Has(5) && !rows.Has(10) && !rows.Has(25) && !rows.Has(50)
            rows := readPotionMenuRows(x, y, right, bottom)
    } catch as err {
        writeToLogFile("Potion menu scan failed: " err.Message)
        rows := Map()
    } finally {
        OCR.AsyncDeadline := oldDeadline
    }

    best := 0
    ; If the 5 is smudged, locate it between three verified rows of the same menu.
    if !rows.Has(5) && rows.Has(1) && rows.Has(10) && rows.Has(25) {
        spacing := rows[25][2] - rows[10][2]
        if spacing >= 25 && spacing <= 75
            && Abs(rows[10][2] - rows[1][2] - 2 * spacing) <= 8
            && Abs(rows[1][1] - rows[10][1]) <= 12
            && Abs(rows[25][1] - rows[10][1]) <= 12
            rows[5] := [rows[10][1], rows[10][2] - spacing]
    }
    for count in [50, 25, 10, 5, 1] {
        if count <= remaining && rows.Has(count) {
            best := count
            target := screenPointToWindow(rows[count][1], rows[count][2])
            break
        }
    }
    if best {
        leftClickMouseAndWait(target, 700)
        return best
    }
    ; Dismiss the context menu in the blank left margin without changing tabs or search.
    leftClickMouseAndWait(clientPointToWindow(430, 755), 250)
    return 0
}

readPotionMenuRows(x, y, right, bottom) {
    result := OCR.FromRect(x, y, right - x, bottom - y, , 2)
    rows := Map()
    for line in result.Lines {
        count := potionMenuAmount(line.Text)
        if !count
            continue
        for menuWord in line.Words {
            if InStr(menuWord.Text, "Consume") {
                rows[count] := [x + menuWord.X + menuWord.W / 2, y + menuWord.Y + menuWord.H / 2]
                break
            }
        }
    }
    return rows
}

consumePotionWithFallback(primary, tier, amount) {
    exclusions := getSetting("PotionExclusions")
    candidates := itemCandidates(primary, getSetting("PotionFallbacks"), exclusions, tier)
    remaining := Max(0, Floor(amount))
    try remaining := potionQuestRemaining(readClientRegion([1530, 380, 388, 317]).ocr.Text, tier, remaining)
    if !remaining
        return true
    global POTION_IN_PROGRESS := true
    try {
        openInventoryMenu()
        clickInventoryTab(3)
        for name in candidates {
            clickInventorySearchBox()
            enterSearchText(name)
            Sleep 500
            point := findVerifiedItem(potionResultPoints(), name, exclusions, true)
            if !point {
                writeToLogFile("Potion result could not be matched: " name)
                continue
            }
            writeToLogFile("Potion stack verified: " name " at " point[1] "," point[2])
            tryBatch := true
            verified := true
            Loop remaining {
                if remaining <= 0
                    return true
                ; Recheck name each time because an exhausted stack may be replaced.
                if !verified && !findVerifiedItem([point], name, exclusions, true)
                    break
                ; The badge sits above the slot and the tooltip opens below it.
                before := capturePotionQuantityBadge(point)
                setCurrentAction("Using " name " | " remaining " left")
                if tryBatch {
                    used := clickPotionAmount(point, remaining)
                } else {
                    leftClickMouseAndWait(point, 700)
                    used := 1
                }
                if !used {
                    tryBatch := false
                    writeToLogFile("Potion batch unreadable: rechecking stack for single use")
                    if !findVerifiedItem([point], name, exclusions, true)
                        break
                    leftClickMouseAndWait(point, 700)
                    used := 1
                }
                after := capturePotionQuantityBadge(point)
                ; Prefer a fresh quest count. The badge is a fallback when the HUD is unreadable.
                live := remaining
                try live := potionQuestRemaining(readClientRegion([1530, 380, 388, 317]).ocr.Text, tier, remaining)
                if live < remaining {
                    remaining := live
                } else if quantityBadgeChanged(before, after) {
                    remaining -= used
                } else {
                    writeToLogFile("Potion use unconfirmed: " name " | trying next stack")
                    break
                }
                verified := false
                writeToLogFile("Potion step confirmed; " remaining " remaining (" name ")")
                if remaining <= 0
                    return true
            }
        }
        writeToLogFile("Potion quest unfinished after checking permitted stacks")
        return false
    } catch as err {
        writeToLogFile("Potion use stopped: " err.Message)
        return false
    } finally {
        try closeInventoryMenu()
        finally POTION_IN_PROGRESS := false
    }
}

upgradeRecipeTier(name) {
    static tiers := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    for index, tier in tiers {
        if RegExMatch(Trim(name), "i)\s" tier "$")
            return index
    }
    return 0
}

nextUpgradeTierName(name) {
    static tiers := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    tier := upgradeRecipeTier(name)
    if tier < 1 || tier >= 10
        return ""
    return RegExReplace(name, "i)\s[IVX]+$", " " tiers[tier + 1])
}

collectionUpgradeCandidates(candidates, exclusions, allowHigherTier) {
    result := [], seen := Map()
    for name in candidates {
        nextName := allowHigherTier ? nextUpgradeTierName(name) : ""
        for candidate in [name, nextName] {
            key := StrLower(candidate)
            if candidate != "" && !seen.Has(key) && !itemIsExcluded(candidate, exclusions) {
                result.Push(candidate)
                seen[key] := true
            }
        }
    }
    return result
}

wikiUpgradeInputs(name) {
    ; PS99 standard machine recipe by input tier (I through X).
    static inputs := [3, 3, 4, 5, 5, 5, 5, 5, 7, 10]
    tier := upgradeRecipeTier(name)
    return tier >= 1 && tier <= inputs.Length ? inputs[tier] : 0
}

readDisplayedRecipeInputs(kind) {
    ; Prefer an explicit recipe quantity, never balances or stack badges.
    text := readClientRegion([450, 270, 1000, 90]).ocr.Text
    unit := kind == "Pet" ? "(?:golden\s+)?pets?" : kind "s?"
    if RegExMatch(text, "i)\b(\d{1,2})\s+" unit "\s*(?:[→➜➡>]\s*|(?:for|to make)\s+)1\b", &recipe)
        return Integer(recipe[1])
    return 0
}

upgradeWithFallback(kind, amount, allowHigherTier := false) {
    potion := kind == "Potion"
    primary := getSetting(potion ? "PotionToUpgrade" : "EnchantToUpgrade")
    backups := getSetting(potion ? "PotionUpgradeFallbacks" : "EnchantUpgradeFallbacks")
    exclusions := getSetting(potion ? "PotionExclusions" : "EnchantExclusions")
    level := Integer(getSetting(potion ? "RecipePotionsMastery" : "RecipeEnchantsMastery"))
    mastery := level > 0 ? level == 99 : getSetting(potion ? "PotionMasteryLevel99" : "EnchantMasteryLevel99") == "true"
    manualKey := potion ? "PotionsRequiredForUpgrade" : "EnchantsRequiredForUpgrade"
    useWiki := getSetting("UseWikiUpgradeRecipes") == "true"
    candidates := collectionUpgradeCandidates(itemCandidates(primary, backups, exclusions), exclusions, allowHigherTier)
    if !candidates.Length
        return false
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
            multiplier := 0
            if useWiki {
                try multiplier := readDisplayedRecipeInputs(kind)
                if !multiplier {
                    baseline := wikiUpgradeInputs(name)
                    if baseline
                        multiplier := Max(1, baseline - masteryRecipeDiscount(kind, level))
                }
            }
            if !multiplier
                multiplier := Integer(getSetting(manualKey))
            writeToLogFile(kind " upgrade selected: " name " | inputs per upgrade: " multiplier)
            if !findAngle(amount, multiplier, mastery, "", selected) {
                writeToLogFile(kind " stack insufficient or unreadable: " name " | trying next fallback")
                continue
            }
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
        QUEST_RETRY_AFTER[deferredId] := A_TickCount + 30000
    writeToLogFile("Unsuccessful quest deferred for 30 seconds")
}
