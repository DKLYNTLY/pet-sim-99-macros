#Requires AutoHotkey v2.0

trackerQuestCounts(lines) {
    counts := Map()
    seen := Map()
    pending := ""
    for line in lines {
        if RegExMatch(line, "i)\bbreak\b") {
            pending := ""
            if RegExMatch(line, "i)\bbreak\b.*\b(comets?|coin\s*jars?)\b", &quest) {
                isBest := InStr(line, "best") > 0
                pending := InStr(quest[1], "comet") ? (isBest ? "38" : "32") : (isBest ? "37" : "31")
                seen[pending] := seen.Has(pending) ? seen[pending] + 1 : 1
            }
        }
        if pending == ""
            continue
        if RegExMatch(line, "i)(?<![0-9.,])\b([0-9][0-9,]*)\s*/\s*([0-9][0-9,]*)(?![0-9.,kmb])", &progress) {
            current := Integer(StrReplace(progress[1], ","))
            total := Integer(StrReplace(progress[2], ","))
            if total > 0 && current <= total
                counts[pending] := total - current
            pending := ""
        } else if !RegExMatch(line, "i)\bbreak\b") {
            ; The count must be on the title line or the next line.
            pending := ""
        }
    }
    for trackerId, sightings in seen {
        if sightings > 1 && counts.Has(trackerId)
            counts.Delete(trackerId)
    }
    return counts
}

updateCountsFromQuestTracker() {
    global lvQuests
    lines := []
    try result := readClientRegion([1540, 360, 379, 330]).ocr
    catch as err {
        writeToLogFile("Quest tracker read skipped: " err.Message)
        return
    }
    for line in result.Lines
        lines.Push(line.Text)
    counts := trackerQuestCounts(lines)
    rowCounts := Map()
    Loop lvQuests.GetCount() {
        trackerId := lvQuests.GetText(A_Index, 2)
        rowCounts[trackerId] := rowCounts.Has(trackerId) ? rowCounts[trackerId] + 1 : 1
    }
    Loop lvQuests.GetCount() {
        trackerId := lvQuests.GetText(A_Index, 2)
        if !counts.Has(trackerId) || rowCounts[trackerId] != 1
            continue
        remaining := counts[trackerId]
        lvQuests.Modify(A_Index, "Col4", remaining)
        if remaining == 0
            lvQuests.Modify(A_Index, "Col5", 0)
        writeToLogFile("Quest tracker: " trackerId " has " remaining " remaining")
    }
}
