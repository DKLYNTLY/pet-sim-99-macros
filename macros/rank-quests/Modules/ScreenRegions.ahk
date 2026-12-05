#Requires AutoHotkey v2.0
; Regions use the supplied 1919x1056 Roblox client screenshot, excluding title bar.
readClientRegion(rect) {
    WinGetClientPos &cx, &cy, &cw, &ch, "ahk_exe RobloxPlayerBeta.exe"
    sx := cw / 1919, sy := ch / 1056
    x := cx + Round(rect[1] * sx), y := cy + Round(rect[2] * sy)
    oldDeadline := OCR.AsyncDeadline
    OCR.AsyncDeadline := A_TickCount + 5000
    try result := OCR.FromRect(x, y, Round(rect[3] * sx), Round(rect[4] * sy), , 2)
    finally OCR.AsyncDeadline := oldDeadline
    return {ocr: result, x: x, y: y, sx: sx, sy: sy}
}

screenPointToWindow(x, y) {
    WinGetPos &wx, &wy, , , "ahk_exe RobloxPlayerBeta.exe"
    return [Round(x - wx), Round(y - wy)]
}

clientPointToWindow(x, y) {
    WinGetClientPos &cx, &cy, &cw, &ch, "ahk_exe RobloxPlayerBeta.exe"
    return screenPointToWindow(cx + x * cw / 1919, cy + y * ch / 1056)
}
; Outlined rank labels need a black/white pass; the raw HUD OCR still supplies stars.
readRankLevelText() {
    WinGetClientPos &cx, &cy, &cw, &ch, "ahk_exe RobloxPlayerBeta.exe"
    bitmap := OCR.CreateBitmap(cx + Round(520 * cw / 1919), cy + Round(270 * ch / 1056),
        Round(200 * cw / 1919), Round(45 * ch / 1056), , 2)
    return readOutlinedBitmap(bitmap)
}

readOutlinedBitmap(bitmap) {
    source := IsObject(bitmap) ? bitmap.ptr : bitmap
    info := Buffer(A_PtrSize == 8 ? 32 : 24, 0)
    if !DllCall("GetObject", "ptr", source, "int", info.Size, "ptr", info)
        throw Error("Cannot read OCR bitmap")
    w := NumGet(info, 4, "int"), h := Abs(NumGet(info, 8, "int"))
    header := Buffer(40, 0)
    NumPut("uint", 40, "int", w, "int", -h, "ushort", 1, "ushort", 32, header)
    pixels := Buffer(w * h * 4, 0)
    dc := DllCall("GetDC", "ptr", 0, "ptr")
    output := 0
    oldDeadline := OCR.AsyncDeadline
    try {
        if !DllCall("GetDIBits", "ptr", dc, "ptr", source, "uint", 0, "uint", h,
            "ptr", pixels, "ptr", header, "uint", 0)
            throw Error("Cannot extract OCR bitmap pixels")
        ow := w + 40, oh := h + 40
        NumPut("int", ow, "int", -oh, header, 4)
        output := DllCall("CreateDIBSection", "ptr", dc, "ptr", header, "uint", 0,
            "ptr*", &bits := 0, "ptr", 0, "uint", 0, "ptr")
        if !output
            throw Error("Cannot allocate OCR bitmap")
        DllCall("RtlFillMemory", "ptr", bits, "uptr", ow * oh * 4, "uchar", 255)
        Loop h {
            row := A_Index - 1
            Loop w {
                col := A_Index - 1
                color := NumGet(pixels, (row * w + col) * 4, "uint")
                luminance := ((color >> 16) & 255) * 299 + ((color >> 8) & 255) * 587 + (color & 255) * 114
                NumPut("uint", luminance < 90000 ? 0xFF000000 : 0xFFFFFFFF,
                    bits + ((row + 20) * ow + col + 20) * 4)
            }
        }
        OCR.AsyncDeadline := A_TickCount + 5000
        return OCR.FromBitmap(output).Text
    } finally {
        OCR.AsyncDeadline := oldDeadline
        if output
            DllCall("DeleteObject", "ptr", output)
        DllCall("ReleaseDC", "ptr", 0, "ptr", dc)
    }
}
