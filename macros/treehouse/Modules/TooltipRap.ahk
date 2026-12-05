readTreehouseTooltipRap(x, y) {
    start := treehousePoint(x + 6, y + 8)
    end := treehousePoint(x + 293, y + 390)
    width := end[1] - start[1]
    scale := (end[2] - start[2]) / 382
    tooltip := getOcrResult(start, [width, end[2] - start[2]], 3)
    for line in tooltip.Lines {
        if !RegExMatch(line.Text, "i)\bexists?\b")
            continue

        ; Read the price beneath the Exists count, away from other cards and buttons.
        center := start[1] + line.x + line.w / 2
        left := Max(start[1] + Round(20 * scale), Round(center - 105 * scale))
        right := Min(end[1] - Round(20 * scale), Round(center + 105 * scale))
        top := start[2] + Round(line.y + line.h)
        priceWidth := right - left
        priceHeight := Max(12, Round(34 * scale))
        price := getOcrResult([left, top], [priceWidth, priceHeight], 4)
        rap := parseTreehouseTooltipRap(price.Text)
        if rap
            return rap
        return parseTreehouseTooltipRap(readTreehouseCyanText(left, top, priceWidth, priceHeight))
    }
    return 0
}

parseTreehouseTooltipRap(text) {
    text := Trim(text, " " Chr(9) Chr(10) Chr(13))
    if InStr(text, "(") {
        ; When a stack has a total and a per-item quote, keep comparisons per item.
        if !RegExMatch(text, "i)\(([0-9il,. ]+[kmbt]?)\s*[/l|]\s*ea\b", &match)
            return 0
    } else if !RegExMatch(text, "i)^\W*([0-9il][0-9il,. ]*[kmbt]?)\W*$", &match)
        return 0

    amount := RegExReplace(match[1], "i)[il]", "1")
    amount := RegExReplace(amount, "[,\s]")
    if !RegExMatch(amount, "i)^(\d+(?:\.\d+)?)([kmbt]?)$", &parts)
        return 0
    static units := Map("", 1, "k", 1000, "m", 1000000, "b", 1000000000, "t", 1000000000000)
    return Round(Number(parts[1]) * units[StrLower(parts[2])])
}

readTreehouseCyanText(x, y, width, height) {
    WinGetClientPos &left, &top, , , "ahk_exe RobloxPlayerBeta.exe"
    screen := DllCall("GetDC", "Ptr", 0, "Ptr")
    memory := 0
    bitmap := 0
    previous := 0
    try {
        memory := DllCall("CreateCompatibleDC", "Ptr", screen, "Ptr")
        scaledWidth := width * 4
        scaledHeight := height * 4
        info := Buffer(40, 0)
        NumPut("UInt", 40, "Int", scaledWidth, "Int", -scaledHeight, "UShort", 1, "UShort", 32, info)
        bitmap := DllCall("CreateDIBSection", "Ptr", memory, "Ptr", info, "UInt", 0,
            "Ptr*", &pixels := 0, "Ptr", 0, "UInt", 0, "Ptr")
        if !bitmap || !pixels
            return ""
        previous := DllCall("SelectObject", "Ptr", memory, "Ptr", bitmap, "Ptr")
        if !DllCall("StretchBlt", "Ptr", memory, "Int", 0, "Int", 0, "Int", scaledWidth,
            "Int", scaledHeight, "Ptr", screen, "Int", left + x, "Int", top + y,
            "Int", width, "Int", height, "UInt", 0x00CC0020)
            return ""
        DllCall("GdiFlush")
        Loop scaledWidth * scaledHeight {
            offset := (A_Index - 1) * 4
            pixel := NumGet(pixels, offset, "UInt")
            red := (pixel >> 16) & 255
            green := (pixel >> 8) & 255
            blue := pixel & 255
            cyan := red < 150 && green > 133 && blue > 145 && blue - red > 40
            NumPut("UInt", cyan ? 0 : 0x00FFFFFF, pixels, offset)
        }
        DllCall("SelectObject", "Ptr", memory, "Ptr", previous, "Ptr")
        previous := 0
        return OCR.FromBitmap(bitmap).Text
    } finally {
        if previous
            DllCall("SelectObject", "Ptr", memory, "Ptr", previous, "Ptr")
        if bitmap
            DllCall("DeleteObject", "Ptr", bitmap)
        if memory
            DllCall("DeleteDC", "Ptr", memory)
        if screen
            DllCall("ReleaseDC", "Ptr", 0, "Ptr", screen)
    }
}
