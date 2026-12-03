#Requires AutoHotkey v2.0
; Called with the rank menu open, before each quest OCR pass.
claimAvailableScanRewards(finder := findClaimAllButton, clicker := leftClickMouseAndWait) {
    ; Bounded retries allow an updated reward page without getting stuck.
    Loop 3 {
        try button := finder.Call()
        catch as err {
            writeToLogFile("Reward scan could not read Claim All: " err.Message)
            return
        }
        if !button
            return
        setCurrentAction("Claiming available rewards")
        clicker.Call(button, 1000)
        writeToLogFile("Reward scan: clicked visible Claim All")
    }
}

findClaimAllButton() {
    activateRoblox()
    start := COORDS["OCR"]["ClaimAllStart"]
    size := COORDS["OCR"]["ClaimAllSize"]
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    result := OCR.FromRect(wx + start[1], wy + start[2], size[1], size[2], , 2)
    ; A zero counter explicitly means nothing is available.
    if RegExMatch(result.Text, "i)claim\s+all\s*\(\s*0\s*\)")
        return false
    try match := result.FindString("Claim All")
    catch
        return false
    return [start[1] + match.X + match.W / 2, start[2] + match.Y + match.H / 2]
}
