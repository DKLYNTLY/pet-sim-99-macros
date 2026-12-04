#Requires AutoHotkey v2.0
; Read the HUD rank/stars only, never the 2x Stars banner.
rankIsReadyToClaim(text) {
    if !RegExMatch(text, "i)rank\s*(\d+)", &rank)
        return false
    if !RegExMatch(text, "(\d[\d,]*)\s*/\s*(\d[\d,]*)", &progress)
        return false
    current := Integer(StrReplace(progress[1], ","))
    required := Integer(StrReplace(progress[2], ","))
    return required > 0 && current >= required
}

readRankProgressText() {
    progress := readClientRegion([730, 45, 455, 52]).ocr.Text
    level := readRankLevelText()
    ; Windows OCR often reads numeric 11 as II in this outlined font.
    if RegExMatch(level, "i)rank\s*([0-9IlO ]+)", &match) {
        digits := StrReplace(StrReplace(StrReplace(StrReplace(match[1], "I", "1"), "l", "1"), "O", "0"), " ", "")
        level := "Rank " digits
    }
    return level " " progress
}

claimAvailableScanRewards(reader := readRankProgressText, finder := findClaimAllButton, clicker := leftClickMouseAndWait) {
    static lastRank := "", lastAttempt := -60000
    try {
        text := reader.Call()
        writeToLogFile("Rank progress: " text)
        if !rankIsReadyToClaim(text)
            return
        RegExMatch(text, "i)rank\s*(\d+)", &rank)
        if (lastRank == rank[1] && A_TickCount - lastAttempt < 60000)
            return
        button := finder.Call()
        if !button
            return
        lastRank := rank[1], lastAttempt := A_TickCount
        setCurrentAction("Claiming completed rank")
        clicker.Call(button, 1000)
        writeToLogFile("Clicked Claim All after full star progress for rank " rank[1])
    } catch as err {
        writeToLogFile("Rank claim skipped: " err.Message)
    }
}

findClaimAllButton() {
    ; Only the left panel's button; excludes the pass advertisement and reward grid.
    crop := readClientRegion([445, 650, 330, 75])
    try match := crop.ocr.FindString("Claim All")
    catch
        return false
    return screenPointToWindow(crop.x + match.X + match.W / 2, crop.y + match.Y + match.H / 2)
}
