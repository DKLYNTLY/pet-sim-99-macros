#Requires AutoHotkey v2.0  ; Ensures the script runs only on AutoHotkey version 2.0, which supports the syntax and functions used in this script.

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; TREE HOUSE - AutoHotKey 2.0 Macro for Pet Simulator 99
; Written by waktool
; Version: v2
; Copyright © 2026 Dnydd (formerly dklyntly) for original v2 contributions.
; All Rights Reserved. See the repository-root LICENSE for distribution terms.
; The v2 edition was revived and is maintained by Dnydd Studios.
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; DIRECTIVES & CONFIGURATIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

#SingleInstance Force  ; Forces the script to run only in a single instance. If this script is executed again, the new instance will replace the old one.
CoordMode "Mouse", "Client"  ; Sets the coordinate mode for mouse functions (like Click, MouseMove) to be relative to the active window's client area, ensuring consistent mouse positioning across different window states.
CoordMode "Pixel", "Client"  ; Sets the coordinate mode for pixel functions (like PixelSearch, PixelGetColor) to be relative to the active window's client area, improving accuracy in color detection and manipulation.
SetMouseDelay 10  ; Sets the delay between mouse events to 10 milliseconds, balancing speed and reliability of automated mouse actions.


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; LIBRARIES
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; Third-party Libraries:
#Include <OCR>
#Include <JXON>

; Macro Related Libraries:
#Include "%A_ScriptDir%\Modules"
#Include "Maps.ahk"
#Include "Database.ahk"
#Include "TooltipRap.ahk"
#Include "SettingsUI.ahk"

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; GLOBAL VARIABLES
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; Macro details.
MACRO_TITLE := "Dnydd Studios | Treehouse"  ; The title displayed in main GUI elements.
MACRO_VERSION := "2"  ; Script version, helpful for user support and debugging.

; API settings.
TREEHOUSE_DATABASE_API := "https://ps99.biggamesapi.io/api/"
TREEHOUSE_DATABASE_CACHE := EnvGet("LOCALAPPDATA") "\Dnydd\Treehouse\Database"
TREEHOUSE_CATALOG_OFFERS := Map()
databaseRefreshRequested := false

; File settings.
RAP_JSON := A_ScriptDir "\Assets\rap.json"
LOG_FOLDER := A_ScriptDir "\..\..\Logs\treehouse\"
PRIORITY_TXT := A_ScriptDir "\priority.cfg"
SETTINGS_INI := A_ScriptDir "\Settings.ini"
TREEHOUSE_LOCAL_SETTINGS := A_ScriptDir "\Settings.local.ini"

; Replacement fonts.
FREDOKA_ONE_REGULAR := A_ScriptDir "\Assets\FredokaOne-Regular.ttf"  ; Path to Fredoka One Regular font.

; Other settings.
LOG_DATE := FormatTime(A_Now, "yyyyMMdd")
ONE_SECOND := 1000

TREEHOUSE_SETTINGS := loadTreehouseSettings()
TREEHOUSE_PREFERRED_ORDER := treehousePreferredOrder(TREEHOUSE_SETTINGS["PreferredRewards"])


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; MACRO
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

DirCreate LOG_FOLDER
heldTreehouseKey := ""
OnExit releaseTreehouseKey
Loop {
    try runMacro()
    catch as err {
        writeToErrorLog("Retrying startup: " err.Message)
        Sleep 1500
    }
}

; Start next to the Area 15 Treehouse door with the camera positioned for A, E and S.
runMacro() {
    global databaseRefreshRequested
    activateRoblox()
    completeInitialisationTasks()
    loadTreehouseCatalog()
    secretKeyRap := refreshTreehouseTradingData()
    lastTradingRefresh := A_TickCount
    updatePriority()
    displayMainGui()

    stage := "door"
    doorTaps := 0
    lastMessage := ""
    lastLogged := 0
    Loop {
        try {
            if databaseRefreshRequested {
                databaseRefreshRequested := false
                latestKeyRap := refreshTreehouseDatabase()
                if latestKeyRap
                    secretKeyRap := latestKeyRap
                lastTradingRefresh := A_TickCount
                if stage = "claim" && !clicked
                    bestIndex := showTreehouseRanking()
            }
            activateRoblox()
            switch stage {
                case "door":
                    if A_TickCount - lastTradingRefresh >= 300000 {
                        setTreehouseAction("Refreshing BIG Games trading data")
                        latestKeyRap := refreshTreehouseTradingData()
                        if latestKeyRap
                            secretKeyRap := latestKeyRap
                        lastTradingRefresh := A_TickCount
                    }
                    setTreehouseAction("Opening the Treehouse")
                    if isMerchantPanelVisible() {
                        stage := "scan"
                    } else {
                        openTreehouseDoor(&doorTaps)
                        entryTaps := 0
                        stage := "enter"
                    }
                case "enter":
                    setTreehouseAction("Tapping A " TREEHOUSE_SETTINGS["EntryTaps"] " times")
                    tapTreehouseA(&entryTaps, TREEHOUSE_SETTINGS["EntryTaps"])
                    stage := "merchant"
                case "merchant":
                    setTreehouseAction("Walking to the merchant")
                    walkToMerchant()
                    stage := "scan"
                case "scan":
                    if !scanItems() {
                        Sleep 750
                        continue
                    }
                    bestIndex := showTreehouseRanking()
                    clicked := false
                    stage := "claim"
                case "claim":
                    setTreehouseAction("Claiming slot " bestIndex)
                    clickBestItem(bestIndex, &clicked)
                    stage := "home"
                    homeClickedAt := 0
                    selected := CHOICE_MAP[bestIndex]
                    STATS_MAP["Total RAP (~)"].value += selected.rap
                    STATS_MAP["Total XP (~)"].value += selected.xp
                    STATS_MAP["Keys RAP (~)"].value := STATS_MAP["Keys used"].value * secretKeyRap
                    STATS_MAP["Balance (~)"].value := STATS_MAP["Total RAP (~)"].value - STATS_MAP["Keys RAP (~)"].value
                    writeToActivityLog("Selected slot " bestIndex ": " selected.itemName " (" selected.rarity ").")
                    showTreehouseOffer(bestIndex, "Claimed", 1)
                    populateStatsGui()
                case "home":
                    setTreehouseAction("Returning home")
                    exitTreeHouse(&homeClickedAt)
                    setTreehouseAction("Waiting after Home")
                    while (remaining := homeClickedAt + 1000 * TREEHOUSE_SETTINGS["HomeDelaySeconds"] - A_TickCount) > 0
                        Sleep remaining
                    doorTaps := 0
                    stage := "door"
            }
        } catch as err {
            setTreehouseAction("Retrying " stage " · " err.Message)
            if err.Message != lastMessage || A_TickCount - lastLogged >= 5000 {
                writeToErrorLog("Retrying " stage ": " err.Message)
                lastMessage := err.Message
                lastLogged := A_TickCount
            }
            Sleep 750
        }
    }
}


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; GUI INITIALISATION
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

displayMainGui() {
    global mainGui := Gui("+AlwaysOnTop", MACRO_TITLE " v" MACRO_VERSION " | Area 15")
    mainGui.SetFont(, "Segoe UI")

    global offerList := mainGui.AddListView("r3 w620 NoSortHdr", ["★", "Slot", "Reward", "Rarity", "RAP", "Exists", "Rank", "Status"])
    for index, width in [28, 40, 170, 77, 78, 82, 43, 88]
        offerList.ModifyCol(index, width)
    Loop 3
        offerList.Add(, "", A_Index, "", "", "", "", "", "Waiting")

    global activityList := mainGui.AddListView("xs r1 w620 NoSortHdr", ["Key", "Area", "Action"])
    for index, width in [45, 56, 505]
        activityList.ModifyCol(index, width)
    activityList.Add(, 0, 15, "Waiting for the Treehouse")

    mainGui.AddButton("xs", "&Settings").OnEvent("Click", editTreehouseSettings)
    global pauseButton := mainGui.AddButton("yp", "⏸ &Pause (" TREEHOUSE_SETTINGS["PauseMacroKey"] ")")
    pauseButton.OnEvent("Click", pauseMacro)
    mainGui.AddButton("yp", "🌐 &Guide").OnEvent("Click", openGuide)
    mainGui.AddButton("yp", "🔁 &Reconnect").OnEvent("Click", reconnectClient)
    mainGui.AddButton("yp", "𝔄 &Default Font").OnEvent("Click", changeToDefaultFont)
    global databaseRefreshButton := mainGui.AddButton("yp", "&Refresh data")
    databaseRefreshButton.OnEvent("Click", requestTreehouseDatabaseRefresh)
    global databaseRefreshStatus := mainGui.AddText("yp+4 w140", "")

    offerList.GetPos(&offerX, &offerY, &offerWidth)
    statsPosition := "x" (offerX + offerWidth + 10) " y" offerY
    global statsList := mainGui.AddListView(statsPosition " r" STATS_MAP.Count " w250 Sort NoSortHdr ReadOnly",
        ["#", "Statistic", "Value"])
    statsList.ModifyCol(1, "20 Integer")
    statsList.ModifyCol(2, 135)
    statsList.ModifyCol(3, "80 Integer")
    populateStatsGui()

    mainGui.Show("Hide")
    mainGui.GetPos(, , &width)
    mainGui.Show("NA x" Max(0, A_ScreenWidth - width + 8) " y0")
}

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; TREE HOUSE FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; The supplied 1919 x 1079 screenshots use a height-scaled, centered Roblox UI.
treehousePoint(x, y) {
    WinGetClientPos , , &width, &height, "ahk_exe RobloxPlayerBeta.exe"
    scale := height / 1079
    return [Round(width / 2 + (x - 960) * scale), Round(y * scale)]
}

treehousePixel(x, y, color, tolerance := 20) {
    point := treehousePoint(x, y)
    return PixelSearch(&foundX, &foundY, point[1] - 2, point[2] - 2,
        point[1] + 2, point[2] + 2, color, tolerance)
}



clickTreehouseClientPoint(point, settleMs := 0) {
    window := WinActive("ahk_exe RobloxPlayerBeta.exe")
    if !window
        throw Error("Roblox lost focus before clicking a Treehouse button.")

    ; Send one positioned click in Window mode, as Rank Quest does.
    WinGetClientPos &clientX, &clientY, , , window
    WinGetPos &windowX, &windowY, , , window
    clickX := point[1] + clientX - windowX
    clickY := point[2] + clientY - windowY
    previousMode := A_CoordModeMouse
    CoordMode "Mouse", "Window"
    try SendEvent "{Click, " clickX ", " clickY ", 1}"
    finally CoordMode "Mouse", previousMode
    if settleMs > 0
        Sleep settleMs
}

moveTreehouseCursor(point) {
    if !WinActive("ahk_exe RobloxPlayerBeta.exe")
        throw Error("Roblox lost focus before moving the pointer.")
    MouseMove point[1], point[2], 0
}

openTreehouseDoor(&doorTaps) {
    writeToActivityLog("Opening the Treehouse door.")
    if !isUseKeyWindowOpen() {
        tapTreehouseA(&doorTaps, TREEHOUSE_SETTINGS["DoorTaps"])
        SendEvent "{e}"
    }

    Loop 20 {
        button := findSecretKeyYes()
        if button
            break
        Sleep 150
    }
    if !button
        throw Error("Could not confirm the Secret Key prompt and its Yes button.")

    Loop 4 {
        clickTreehouseClientPoint(button, 450)
        if !isUseKeyWindowOpen() {
            Sleep 180
            if !isUseKeyWindowOpen() {
                STATS_MAP["Times opened"].value++
                if !isSecretKeyNotConsumed()
                    STATS_MAP["Keys used"].value++
                return
            }
        }
        button := findSecretKeyYes()
        if !button
            break
    }
    throw Error("The Secret Key prompt stayed open after clicking Yes.")
}

tapTreehouseA(&taps, target) {
    while taps < target {
        if !WinActive("ahk_exe RobloxPlayerBeta.exe")
            throw Error("Roblox lost focus during Treehouse movement.")
        moveDirection("a", TREEHOUSE_SETTINGS["TapHoldMs"])
        taps++
        Sleep TREEHOUSE_SETTINGS["TapGapMs"]
    }
}

walkToMerchant() {
    writeToActivityLog("Holding S until the Treehouse merchant opens.")
    holdTreehouseKeyUntil("s", isMerchantPanelVisible,
        "The merchant did not open while holding S. Check the camera and starting position.")
}

holdTreehouseKeyUntil(key, ready, timeoutMessage) {
    global heldTreehouseKey
    try {
        Loop 150 {
            if !WinActive("ahk_exe RobloxPlayerBeta.exe")
                throw Error("Roblox lost focus during Treehouse movement.")
            if ready.Call()
                return
            if heldTreehouseKey = "" {
                heldTreehouseKey := key
                SendEvent "{" key " down}"
            }
            Sleep 80
        }
        throw Error(timeoutMessage)
    } finally {
        releaseTreehouseKey()
    }
}

releaseTreehouseKey(*) {
    global heldTreehouseKey
    if heldTreehouseKey != "" {
        SendEvent "{" heldTreehouseKey " up}"
        heldTreehouseKey := ""
    }
}

clickBestItem(bestIndex, &everClicked) {
    ; Move off the reward icon before searching for the green claim button.
    neutral := treehousePoint(960, 850)
    moveTreehouseCursor(neutral)
    Sleep 250

    Loop 8 {
        if !isMerchantPanelVisible() {
            Sleep 180
            if !isMerchantPanelVisible() {
                if everClicked
                    return
                throw Error("The merchant closed before the reward could be claimed.")
            }
        }

        button := findMerchantFreeButton(bestIndex)
        if button {
            clickTreehouseClientPoint(button)
            everClicked := true
            Sleep 500
        } else {
            Sleep 180
        }
    }

    if everClicked && !isMerchantPanelVisible()
        return
    if !everClicked
        throw Error("Could not find a visible green claim button for reward slot " bestIndex ".")
    throw Error("The merchant stayed open after clicking the green claim button for slot " bestIndex ".")
}

findMerchantFreeButton(index) {
    center := 600 + (index - 1) * 360

    ; Search the winning card only. A tooltip can hide the label or one side of the button.
    for y in [665, 622, 645] {
        for offset in [-75, 75, -88, 88, -50, 50, -25, 25, 0] {
            x := center + offset
            if isGreenMerchantButtonPixel(x, y)
                && isGreenMerchantButtonPixel(x - 8, y)
                && isGreenMerchantButtonPixel(x + 8, y)
                && isGreenMerchantButtonPixel(x, y - 4)
                && isGreenMerchantButtonPixel(x, y + 4)
                return treehousePoint(x, y)
        }
    }
    return false
}

isGreenMerchantButtonPixel(x, y) {
    point := treehousePoint(x, y)
    color := PixelGetColor(point[1], point[2])
    red := (color >> 16) & 255
    green := (color >> 8) & 255
    blue := color & 255
    return green >= 175 && green > red + 20 && green > blue + 55
        && red >= 45 && blue < 150
}

exitTreeHouse(&clickedAt) {
    writeToActivityLog("Returning through the Home icon.")
    Loop 30 {
        homeButton := findTreehouseHomeButton()
        if homeButton
            break
        Sleep 100
    }
    if !homeButton {
        if clickedAt && !isTransitionScreen()
            return
        throw Error("Waiting for the Home icon or the return teleport.")
    }

    Loop 6 {
        clickTreehouseClientPoint(homeButton)
        clickedAt := A_TickCount
        Sleep 450
        homeButton := findTreehouseHomeButton()
        if !homeButton {
            Sleep 900
            homeButton := findTreehouseHomeButton()
            if !homeButton {
                if !isTransitionScreen()
                    return
                throw Error("Waiting for the return teleport.")
            }
        }
    }
    throw Error("The Home icon stayed visible after clicking it.")
}

scanItems() {
    CHOICE_MAP.Clear()
    Loop 3
        showTreehouseOffer(A_Index, "Waiting")
    complete := true
    Loop 3 {
        index := A_Index
        showTreehouseOffer(index, "Reading")
        setTreehouseAction("Reading reward slot " index " of 3")
        x := 600 + (index - 1) * 360
        y := 455
        point := treehousePoint(x, y)
        choice := false
        Loop 3 {
            if !WinActive("ahk_exe RobloxPlayerBeta.exe")
                throw Error("Roblox lost focus while reading the Treehouse rewards.")
            moveTreehouseCursor(treehousePoint(960, 850))
            clickTreehouseClientPoint(point)
            Sleep 220 * A_Index
            choice := readTreehouseOffer(x, y, index)
            if choice
                break
        }
        if !choice {
            showTreehouseOffer(index, "Retrying OCR")
            writeToErrorLog("Could not read the rarity of offer " index ".")
            complete := false
            continue
        }
        CHOICE_MAP[index] := choice
        showTreehouseOffer(index, "Read")
        writeToActivityLog("Slot " index ": " choice.itemName " (" choice.rarity ", RAP " choice.rap ").")
    }
    return complete
}

readTreehouseOffer(x, y, index) {
    start := treehousePoint(x + 6, y + 8)
    end := treehousePoint(x + 293, y + 123)
    result := getOcrResult(start, [end[1] - start[1], end[2] - start[2]], 3)
    if !result.Lines.Length
        return false

    name := Trim(result.Lines[1].Text)
    fullName := result.Lines.Length >= 2 ? name " " Trim(result.Lines[2].Text) : name
    rarity := ""
    for line in result.Lines {
        text := Trim(line.Text, " .*|")
        for label in COLOR_RARITY_MAP {
            if text = label {
                rarity := label
                break
            }
        }
        if rarity != ""
            break
    }

    for candidate in [fullName, name] {
        item := ITEM_MAP.Get(candidate, TREEHOUSE_CATALOG_OFFERS.Get(candidate, ""))
        if item {
            if rarity = "" || rarity = item.rarity
                return treehouseCatalogOffer(candidate, item, readTreehouseTooltipRap(x, y))
        }
    }

    if rarity = ""
        return false
    details := getDetailsFromItemMap(fullName, rarity)
    if !details || details.properties.rarity != rarity
        details := getDetailsFromItemMap(name, rarity)
    if details && details.properties.rarity = rarity
        return treehouseCatalogOffer(details.name, details.properties, readTreehouseTooltipRap(x, y))

    tooltipRap := readTreehouseTooltipRap(x, y)
    title := name != rarity ? name : "Offer " index
    return {itemName: title, rarity: rarity, xp: COLOR_RARITY_MAP[rarity].xp,
        rap: tooltipRap, tooltipRap: tooltipRap, exists: 0, priority: 0}
}

treehouseCatalogOffer(name, item, tooltipRap := 0) {
    return {itemName: name, rarity: item.rarity, xp: COLOR_RARITY_MAP[item.rarity].xp,
        rap: tooltipRap > 0 ? tooltipRap : item.value, tooltipRap: tooltipRap,
        exists: item.HasOwnProp("exists") ? item.exists : 0, priority: item.priority}
}

rankTreehouseOffers() {
    ranked := []
    for slot, offer in CHOICE_MAP {
        position := ranked.Length + 1
        for index, otherSlot in ranked {
            if treehouseOfferOutranks(offer, CHOICE_MAP[otherSlot]) {
                position := index
                break
            }
        }
        ranked.InsertAt(position, slot)
    }
    return ranked
}

treehouseOfferOutranks(offer, other) {
    preferredOrder := TREEHOUSE_PREFERRED_ORDER
    rarity := COLOR_RARITY_MAP[offer.rarity].rank
    otherRarity := COLOR_RARITY_MAP[other.rarity].rank
    if rarity != otherRarity
        return rarity > otherRarity

    preferred := preferredOrder.Get(offer.itemName, preferredOrder.Count + 1)
    otherPreferred := preferredOrder.Get(other.itemName, preferredOrder.Count + 1)
    if preferred != otherPreferred
        return preferred < otherPreferred
    if offer.rap != other.rap
        return offer.rap > other.rap

    priority := offer.priority > 0 ? offer.priority : ITEM_MAP.Count + 1
    otherPriority := other.priority > 0 ? other.priority : ITEM_MAP.Count + 1
    return priority < otherPriority
}

; ----------------------------------------------------------------------------------------
; getDetailsFromItemMap Function
; Description: Retrieves item details from ITEM_MAP based on the OCR item name and rarity.
; Operation:
;   - Checks if ITEM_MAP has an entry matching the OCR item name and returns its details if found.
;   - If not found, iterates through ITEM_MAP to match based on regex and rarity.
;   - Returns the item details if a match is found.
; Dependencies:
;   - ITEM_MAP: A map containing item details including regex patterns and rarity.
;   - RegExMatch: Function that matches a string against a regular expression pattern.
; Parameters:
;   - ocrItemName: The name of the item obtained from OCR.
;   - rarity: The rarity of the item.
; Return: A map containing the item name and properties if a match is found; otherwise, returns nothing.
; ----------------------------------------------------------------------------------------
getDetailsFromItemMap(ocrItemName, rarity) {
    ; Match based on the item name.
    if ITEM_MAP.Has(ocrItemName)
        return {name: ocrItemName, properties: ITEM_MAP[ocrItemName]}  ; Return the item details if the name matches.

    ; Match based on the regex and rarity.
    for item, properties in ITEM_MAP {
        if RegExMatch(ocrItemName, properties.regex) && properties.rarity == rarity {
            return {name: item, properties: properties}  ; Return the item details if the regex and rarity match.
        }
    }

    return ""
}

; ----------------------------------------------------------------------------------------
; getOcrResult Function
; Description: Captures and processes OCR (Optical Character Recognition) results from a specified area of the Roblox window.
; Operation:
;   - Retrieves the top-left coordinates of the Roblox window client area.
;   - Adjusts the OCR start coordinates based on the window position.
;   - Performs OCR on the specified rectangular area.
;   - Returns the OCR result object.
; Dependencies:
;   - WinGetClientPos: Retrieves the position of the client area of the specified window.
;   - OCR.FromRect: Performs OCR on a specified rectangular area.
; Parameters:
;   - ocrStart: Array containing the starting coordinates [x, y] for the OCR area.
;   - ocrSize: Array containing the size [width, height] of the OCR area.
;   - ocrScale: Scale factor for the OCR process.
; Return: OCR result object containing the recognized text and other information.
; ----------------------------------------------------------------------------------------
getOcrResult(ocrStart, ocrSize, ocrScale) {
    WinGetClientPos &windowTopLeftX, &windowTopLeftY, , , "ahk_exe RobloxPlayerBeta.exe"  ; Retrieve the position of the client area of the Roblox window.
    ocrStart := [ocrStart[1] + windowTopLeftX, ocrStart[2] + windowTopLeftY]  ; Adjust the OCR start coordinates based on the window position.

    ; Perform OCR on the specified rectangular area.
    ocrObjectResult := OCR.FromRect(ocrStart[1], ocrStart[2], ocrSize[1], ocrSize[2], , ocrScale)

    return ocrObjectResult  ; Return the OCR result object.
}

; ----------------------------------------------------------------------------------------
; activateMouseHover Function
; Description: Simulates a mouse hover by briefly moving the cursor. Useful for triggering hover-sensitive UI elements.
; Operation:
;   - Pauses for 50 ms, moves the cursor by 1 pixel right and down, pauses again, moves back by 1 pixel, and final pause.
; Return: None (affects the mouse's position only)
; ----------------------------------------------------------------------------------------
activateMouseHover() {
    Sleep 50  ; Stabilizes mouse context.
    MouseMove 1, 1,, "R"  ; Move cursor right and down by 1 pixel.
    Sleep 50  ; Allows UI to react.
    MouseMove -1, -1,, "R"  ; Return cursor to original position.
    Sleep 50  ; Ensures UI updates.
}

; ----------------------------------------------------------------------------------------
; writeToActivityLog Function
; Description: Writes a log message to the activity log with a timestamp in ISO 8601 format.
; Operation:
;   - Formats the current date and time as per ISO 8601 standard.
;   - Constructs the log message with a timestamp.
;   - Appends the log message to the log file.
; Dependencies:
;   - LOG_FOLDER: Global variable defining the directory for log files.
;   - LOG_DATE: Global variable defining the current date for log file naming.
; Parameters:
;   - logMessage: The message to be logged.
; Return: None
; ----------------------------------------------------------------------------------------
writeToActivityLog(logMessage) {
    ; Format the current date and time in ISO 8601 format.
    logDateTime := FormatTime(A_Now, "yyyy-MM-ddTHH:mm:ssZ")

    ; Construct the log message by prefixing it with the timestamp and enclosing it in brackets.
    formattedMessage := "[" logDateTime "]   " logMessage "`n"

    ; Define the log file path using the global log directory and current date, appending ".log" to make it a log file.
    logFile := LOG_FOLDER LOG_DATE ".log"

    try {
        ; Append the formatted message to the log file, automatically creating the file if it doesn't exist.
        FileAppend formattedMessage, logFile
    }
}

; ----------------------------------------------------------------------------------------
; writeToErrorLog Function
; Description: Writes an error message to the error log with a timestamp in ISO 8601 format.
; Operation:
;   - Formats the current date and time as per ISO 8601 standard.
;   - Constructs the log message with a timestamp.
;   - Appends the log message to the error log file.
; Dependencies:
;   - LOG_FOLDER: Global variable defining the directory for log files.
; Parameters:
;   - logMessage: The error message to be logged.
; Return: None
; ----------------------------------------------------------------------------------------
writeToErrorLog(logMessage) {
    ; Format the current date and time in ISO 8601 format.
    logDateTime := FormatTime(A_Now, "yyyy-MM-ddTHH:mm:ssZ")

    ; Construct the log message by prefixing it with the timestamp and enclosing it in brackets.
    formattedMessage := "[" logDateTime "]   " logMessage "`n"

    ; Define the log file path using the global log directory and "error.log" as the filename.
    logFile := LOG_FOLDER "error.log"

    try {
        ; Append the formatted message to the log file, automatically creating the file if it doesn't exist.
        FileAppend formattedMessage, logFile
    }
}

; ----------------------------------------------------------------------------------------
; writeToDebugLog Function
; Description: Writes a debug message to the debug log with a timestamp in ISO 8601 format.
; Operation:
;   - Formats the current date and time as per ISO 8601 standard.
;   - Constructs the log message with a timestamp.
;   - Appends the log message to the debug log file.
; Dependencies:
;   - LOG_FOLDER: Global variable defining the directory for log files.
; Parameters:
;   - logMessage: The debug message to be logged.
; Return: None
; ----------------------------------------------------------------------------------------
writeToDebugLog(logMessage) {
    ; Format the current date and time in ISO 8601 format.
    logDateTime := FormatTime(A_Now, "yyyy-MM-ddTHH:mm:ssZ")

    ; Construct the log message by prefixing it with the timestamp and enclosing it in brackets.
    formattedMessage := "[" logDateTime "]   " logMessage "`n"

    ; Define the log file path using the global log directory and "debug.log" as the filename.
    logFile := LOG_FOLDER "debug.log"

    try {
        ; Append the formatted message to the log file, automatically creating the file if it doesn't exist.
        FileAppend formattedMessage, logFile
    }
}


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; GUI FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; ----------------------------------------------------------------------------------------
; populateStatsGui Function
; Description: Populates the stats GUI ListView with data from the STATS_MAP.
; Operation:
;   - Clears the existing entries in the ListView.
;   - Iterates through the STATS_MAP and adds each statistic to the ListView.
; Dependencies:
;   - STATS_MAP: A global map containing statistics data.
; Parameters: None
; Return: None
; ----------------------------------------------------------------------------------------
populateStatsGui() {
    statsList.Delete()  ; Clear all existing entries in the ListView.

    ; Iterate through the STATS_MAP and add each statistic to the ListView.
    for index, properties in STATS_MAP {
        statsList.Add(, properties.order, index, properties.value)  ; Add the statistic to the ListView.
    }
}

requestTreehouseDatabaseRefresh(*) {
    global databaseRefreshRequested := true
    databaseRefreshButton.Enabled := false
    databaseRefreshStatus.Text := "Refresh queued"
}

refreshTreehouseDatabase() {
    report := {fetched: 0, total: 0}
    databaseRefreshStatus.Text := "Refreshing…"
    setTreehouseAction("Refreshing BIG Games item data")
    try {
        loadTreehouseCatalog(report)
        keyRap := refreshTreehouseTradingData(report)
        for slot, offer in CHOICE_MAP {
            item := ITEM_MAP.Get(offer.itemName, TREEHOUSE_CATALOG_OFFERS.Get(offer.itemName, ""))
            if item {
                status := offerList.GetText(slot, 8)
                rank := offerList.GetText(slot, 7)
                tooltipRap := offer.HasOwnProp("tooltipRap") ? offer.tooltipRap : 0
                CHOICE_MAP[slot] := treehouseCatalogOffer(offer.itemName, item, tooltipRap)
                showTreehouseOffer(slot, status, rank)
            }
        }
        databaseRefreshStatus.Text := report.fetched = report.total ? "Updated " FormatTime(, "HH:mm")
            : report.fetched ? "Partly updated" : "Using saved data"
        return keyRap
    } catch as err {
        databaseRefreshStatus.Text := "Refresh failed"
        writeToErrorLog("BIG Games refresh: " err.Message)
        return 0
    } finally {
        databaseRefreshButton.Enabled := true
    }
}

showTreehouseRanking() {
    ranked := rankTreehouseOffers()
    for rank, slot in ranked
        showTreehouseOffer(slot, rank = 1 ? "Best offer" : "Ranked", rank)
    return ranked[1]
}

showTreehouseOffer(slot, status, rank := "") {
    star := rank = 1 ? "★" : ""
    if CHOICE_MAP.Has(slot) {
        offer := CHOICE_MAP[slot]
        rap := offer.rap > 0 ? offer.rap : "—"
        exists := offer.exists > 0 ? offer.exists : "—"
        offerList.Modify(slot, "", star, slot, offer.itemName, offer.rarity, rap, exists, rank, status)
    } else {
        offerList.Modify(slot, "", "", slot, "", "", "", "", "", status)
    }
}

setTreehouseAction(action) {
    activityList.Modify(1, "", STATS_MAP["Times opened"].value, 15, action)
}

; ----------------------------------------------------------------------------------------
; pauseMacro Function
; Description: Toggles the pause state of the macro.
; Operation:
;   - Sends a keystroke to simulate a pause/unpause command.
;   - Toggles the pause state of the script.
; Dependencies:
;   - Send: Function to simulate keystrokes.
; Parameters:
;   - None
; Return: None; toggles the paused state of the macro.
; ----------------------------------------------------------------------------------------
pauseMacro(*) {
    releaseTreehouseKey()
    Pause -1  ; Toggle the pause status of the macro.
}

; ----------------------------------------------------------------------------------------
; exitMacro Function
; Description: Exits the macro application completely.
; Operation:
;   - Terminates the application.
; Dependencies:
;   - ExitApp: Command to exit the application.
; Parameters:
;   - None
; Return: None; closes the application.
; ----------------------------------------------------------------------------------------
exitMacro(*) {
    ExitApp  ; Exit the macro application.
}

; ----------------------------------------------------------------------------------------
; changeToDefaultFont Function
; Description: Copies specific font files to the Roblox font directory to update the default fonts.
; Operation:
;   - Copies the 'FredokaOne-Regular.ttf' font file to the Roblox font path.
;   - Copies the 'SourceSansPro-Bold.ttf' font file to the Roblox font path.
; Parameters:
;   - *: Indicates the function may potentially accept parameters, though not used here.
; Dependencies:
;   - FREDOKA_ONE_REGULAR, SOURCE_SANS_PRO_BOLD: Global variables holding the paths to the font files.
;   - g_robloxFontPath: Global variable holding the path to the Roblox font directory.
;   - FileCopy: Function used to copy files.
; Return: None; modifies the file system by updating font files in Roblox directory.
; ----------------------------------------------------------------------------------------
changeToDefaultFont(*) {
    robloxFontPath := StrReplace(WinGetProcessPath("ahk_exe RobloxPlayerBeta.exe"), "RobloxPlayerBeta.exe", "") "content\fonts\"  ; Path to Roblox fonts directory.
    FileCopy FREDOKA_ONE_REGULAR, robloxFontPath "FredokaOne-Regular.ttf", true  ; Copy Fredoka One font.
}

openGuide(*) {
    Run "https://github.com/DKLYNTLY/pet-sim-99-macros#getting-started"
}


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; SETTINGS.INI FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; INITIALISATION SETTINGS/FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; ----------------------------------------------------------------------------------------
; completeInitialisationTasks Function
; Description: Performs all initial tasks necessary for the macro's setup, such as updating the tray icon, resizing the Roblox window, defining hotkeys, downloading RAP JSON, updating RAP data, and updating priorities.
; Operation:
;   - Updates the tray icon to indicate that the macro is running.
;   - Switches Roblox to fullscreen before sending gameplay inputs.
;   - Defines hotkeys for various macro functions.

; Dependencies:
;   - updateTrayIcon: Updates the tray icon to indicate the macro status.
;   - changeToFullscreen: Switches the Roblox window to fullscreen when needed.
;   - defineHotKeys: Defines hotkeys for various macro functions.
; Parameters: None
; Return: None
; ----------------------------------------------------------------------------------------
completeInitialisationTasks() {
    changeToFullscreen()
    updateTrayIcon()  ; Update the tray icon to indicate that the macro is running.
    defineHotKeys(TREEHOUSE_SETTINGS)
}

; ----------------------------------------------------------------------------------------
; updateTrayIcon Function
; Description: Sets a custom icon for the application in the system tray.
; Operation:
;   - Composes the file path for the icon and sets it as the tray icon.
; Dependencies: None.
; Return: None; changes the tray icon appearance.
; ----------------------------------------------------------------------------------------
updateTrayIcon() {
    iconFile := A_ScriptDir . "\Assets\Secret_Key.ico"  ; Set the tray icon file path.
    TraySetIcon iconFile  ; Apply the new tray icon.
}

; ----------------------------------------------------------------------------------------
; defineHotKeys Function
; Description: Sets up hotkeys for controlling macros based on user settings.
; Operation:
;   - Retrieves hotkey settings and binds them to macro control functions.
; Dependencies: getSetting: Retrieves user-configured hotkey preferences.
; Return: None; configures hotkeys for runtime use.
; ----------------------------------------------------------------------------------------
defineHotKeys(settings) {
    static previous := []
    pauseKey := settings["PauseMacroKey"]
    exitKey := settings["ExitMacroKey"]
    HotKey pauseKey, pauseMacro, "On"
    HotKey exitKey, exitMacro, "On"
    for key in previous {
        if key != pauseKey && key != exitKey
            HotKey key, "Off"
    }
    previous := [pauseKey, exitKey]
}

; ----------------------------------------------------------------------------------------
; updatePriority Function
; Description: Updates the priority of items in the ITEM_MAP based on the priorities read from a text file.
; Operation:
;   - Reads the priorities from the specified text file.
;   - Iterates through the priority list and updates the corresponding item's priority in ITEM_MAP.
; Dependencies:
;   - readPrioritiesFromFile: Function that reads priorities from a specified text file.
;   - StrReplace: Function that replaces substrings within a string.
; Parameters: None
; Return: None
; ----------------------------------------------------------------------------------------
updatePriority() {
    priorityArray := readPrioritiesFromFile(PRIORITY_TXT)  ; Read the priorities from the specified text file.

    ; Iterate through each item in the priority array.
    for index, item in priorityArray {
        strippedContent := StrReplace(item, "`r", "")  ; Remove carriage return characters from the item string.
        strippedContent := StrReplace(strippedContent, "`n", "")  ; Remove newline characters from the item string.

        ; Check if the ITEM_MAP contains the stripped item string.
        if ITEM_MAP.Has(strippedContent)
            ITEM_MAP[strippedContent].priority := index  ; Update the priority of the item in ITEM_MAP.
    }
}

; ----------------------------------------------------------------------------------------
; readPrioritiesFromFile Function
; Description: Reads priorities from a specified text file and returns them as an array.
; Operation:
;   - Reads the content of the specified file.
;   - Splits the content by line breaks into an array.
;   - Trims any leading or trailing whitespace from each line.
;   - Pushes non-empty lines into the array.
; Dependencies:
;   - FileRead: Function that reads the content of a specified file.
;   - StrSplit: Function that splits a string into an array based on a delimiter.
;   - Trim: Function that removes leading and trailing whitespace from a string.
; Parameters:
;   - filePath: The path to the text file containing the priorities.
; Return: Array of priorities read from the file.
; ----------------------------------------------------------------------------------------
readPrioritiesFromFile(filePath) {
    array := []  ; Initialize an empty array to store the priorities.
    content := FileRead(filePath)  ; Read the content of the specified file.

    ; Split the file content by line breaks into an array.
    for line in StrSplit(content, "`n") {
        line := Trim(line)  ; Trim any leading or trailing whitespace.
        if (line != "") {  ; Check if the line is not empty.
            array.Push(line)  ; Push the non-empty line into the array.
        }
    }

    return array  ; Return the array of priorities.
}



; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; ROBLOX CLIENT FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

changeToFullscreen() {
    window := "ahk_exe RobloxPlayerBeta.exe"
    if isRobloxFullscreen(window)
        return

    SendEvent "{F11}"
    Loop 30 {
        Sleep 100
        if isRobloxFullscreen(window)
            return
    }
    throw Error("Waiting for Roblox to enter fullscreen.")
}

isRobloxFullscreen(window) {
    if WinGetStyle(window) & 0xC00000
        return false

    WinGetClientPos &x, &y, &width, &height, window
    Loop MonitorGetCount() {
        MonitorGet A_Index, &left, &top, &right, &bottom
        if x = left && y = top && width = right - left && height = bottom - top
            return true
    }
    return false
}

; ----------------------------------------------------------------------------------------
; activateRoblox Function
; Description: Activates the Roblox game window. If the window is not found, displays an error message and exits the application.
; Operation:
;   - Tries to activate the Roblox game window.
;   - If the window is not found, catches the error, displays an error message, and exits the application.
;   - Pauses briefly to ensure the window is activated.
; Dependencies:
;   - WinActivate: Function that activates the specified window.
;   - MsgBox: Function that displays a message box.
;   - ExitApp: Function that exits the application.
; Parameters: None
; Return: None
; ----------------------------------------------------------------------------------------
activateRoblox() {
    window := "ahk_exe RobloxPlayerBeta.exe"
    if !WinActive(window) {
        WinActivate window
        if !WinWaitActive(window, , 2)
            throw Error("Waiting for the Roblox window.")
    }
}


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; PIXEL SEARCHES
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; ----------------------------------------------------------------------------------------
; isSecretKeyNotConsumed Function
; Description: Checks if the secret key has not been consumed by performing a pixel search.
; Operation:
;   - Uses PixelSearch to detect a specific color at a given coordinate.
; Dependencies:
;   - PixelSearch: Searches a rectangular area of the screen for a pixel of the specified color.
; Parameters: None
; Return: Boolean value (true if the specific color is found, indicating the key is not consumed, false otherwise)
; ----------------------------------------------------------------------------------------
isSecretKeyNotConsumed() {
    return treehousePixel(1046, 753, 0x00FFFF, 10)
}

; ----------------------------------------------------------------------------------------
; isMerchantWindowOpen Function
; Description: Checks if the merchant window is open by searching for a specific pixel color at a given coordinate.
; Operation:
;   - Uses PixelSearch to check for the presence of a specific color at coordinate (52, 101).
; Dependencies:
;   - PixelSearch: Function that searches a rectangular area of the screen for a pixel of the specified color.
; Parameters: None
; Return: Boolean indicating whether the merchant window is open.
; ----------------------------------------------------------------------------------------
isMerchantPanelVisible() {
    start := treehousePoint(468, 222)
    end := treehousePoint(900, 288)
    title := getOcrResult(start, [end[1] - start[1], end[2] - start[2]], 2)
    return InStr(RegExReplace(title.Text, "[^a-zA-Z]"), "TreehouseMerchant")
}

; ----------------------------------------------------------------------------------------
; isTransitionScreen Function
; Description: Checks if the transition screen is active by searching for a specific pixel color at a given coordinate.
; Operation:
;   - Uses PixelSearch to check for the presence of a specific color at coordinate (604, 63).
; Dependencies:
;   - PixelSearch: Function that searches a rectangular area of the screen for a pixel of the specified color.
; Parameters: None
; Return: Boolean indicating whether the transition screen is active.
; ----------------------------------------------------------------------------------------
isTransitionScreen() {
    return treehousePixel(420, 120, 0x090913, 14)
        && treehousePixel(1500, 120, 0x090913, 14)
        && treehousePixel(960, 900, 0x090913, 14)
}

; ----------------------------------------------------------------------------------------
; isUseKeyWindowOpen Function
; Description: Checks if the "Use Key" window is open by searching for a specific pixel color at given coordinates.
; Operation:
;   - Uses PixelSearch to check for the presence of a specific color at coordinates (406, 316) and (406, 314).
; Dependencies:
;   - PixelSearch: Function that searches a rectangular area of the screen for a pixel of the specified color.
; Parameters: None
; Return: Boolean indicating whether the "Use Key" window is open.
; ----------------------------------------------------------------------------------------
isTreehouseHomeVisible() {
    return !!findTreehouseHomeButton()
}

findTreehouseHomeButton() {
    ; Match the roof, front wall, and door of the unlabeled house near the hotbar.
    for dy in [0, -8, 8, -16, 16] {
        for dx in [0, -8, 8, -16, 16] {
            if treehousePixel(955 + dx, 944 + dy, 0xD71203, 32)
                && treehousePixel(938 + dx, 968 + dy, 0xCA0C01, 32)
                && treehousePixel(948 + dx, 978 + dy, 0xD2C2C8, 32)
                && treehousePixel(975 + dx, 971 + dy, 0xFCA901, 30)
                && treehousePixel(980 + dx, 975 + dy, 0xFCA901, 30)
                return treehousePoint(960 + dx, 970 + dy)
        }
    }
    return false
}

isUseKeyWindowOpen() {
    if isSecretKeyPromptVisible()
        return true

    start := treehousePoint(630, 345)
    end := treehousePoint(1290, 500)
    prompt := getOcrResult(start, [end[1] - start[1], end[2] - start[2]], 2)
    if RegExMatch(prompt.Text, "i)\bneed\s+(?:a\s+)?secret\s+key\s+to\s+unlock\s+(?:this|the)\s+door\b") {
        writeToActivityLog("Stopped: Roblox reported that a Secret Key is required.")
        ExitApp
    }

    return RegExMatch(prompt.Text, "i)\bunlock\s+the\s+door\b")
        && RegExMatch(prompt.Text, "i)\bsecret\s+key\b")
}

isSecretKeyPromptVisible() {
    ; Match the header, both buttons, and the purple Secret Key artwork.
    return treehousePixel(650, 320, 0x42CDFF, 26)
        && treehousePixel(690, 720, 0x8CF715, 50)
        && treehousePixel(1220, 720, 0xFF1E69, 40)
        && treehousePixel(1004, 558, 0x8101AF, 34)
        && treehousePixel(909, 604, 0x8D00BD, 34)
}

findSecretKeyYes() {
    if !isUseKeyWindowOpen()
        return false
    button := findTreehouseButton(640, 684, 937, 786, "i)^yes[!|l1]?$")
    if button
        return button
    if isSecretKeyPromptVisible()
        return treehousePoint(788, 734)
    return false
}

findTreehouseButton(left, top, right, bottom, pattern) {
    start := treehousePoint(left, top)
    end := treehousePoint(right, bottom)
    result := getOcrResult(start, [end[1] - start[1], end[2] - start[2]], 2)
    for word in result.Words {
        if RegExMatch(word.Text, pattern)
            return [Round(start[1] + word.x + word.w / 2), Round(start[2] + word.y + word.h / 2)]
    }
    return false
}


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; AUTO-RECONNECT FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

; ----------------------------------------------------------------------------------------
; checkForDisconnection Function
; Description: Monitors the game to detect if a disconnection has occurred and attempts to reconnect.
; Operation:
;   - Updates the current action status to reflect the connection check.
;   - Determines if a disconnection has occurred.
;   - Initiates a reconnection process if disconnected.
;   - Resets the action status after checking.
; Dependencies:
;   - setCurrentAction, checkForDisconnect, Reconnect: Functions to update UI, check connection, and handle reconnection.
; Return: None; primarily controls game connectivity status.
; ----------------------------------------------------------------------------------------
checkForDisconnection() {
    ;setCurrentAction("Checking Connection")  ; Indicate checking connection status.

    isDisconnected := checkForDisconnect()  ; Check for any disconnection.
    if (isDisconnected == true) {
        reconnectClient()  ; Reconnect if disconnected.
        Reload  ; Reload the script to refresh all settings and start fresh.
    }

    ;setCurrentAction("-")  ; Reset action status.
}

; ----------------------------------------------------------------------------------------
; Reconnect Function
; Description: Handles the reconnection process by attempting to reconnect to a Roblox game, optionally using a private server.
; Operation:
;   - Retrieves the necessary reconnection settings (time and private server code).
;   - Initiates a connection to Roblox using the appropriate URL scheme.
;   - Displays the reconnect progress in the system tray icon.
; Dependencies:
;   - getSetting, setCurrentAction: Functions to retrieve settings and update UI.
; Return: None; attempts to reconnect to the game.
; ----------------------------------------------------------------------------------------
reconnectClient(*) {
    writeToActivityLog("*** RECONNECTING ***")
    reconnectTime := getSetting("ReconnectTimeSeconds", 15)  ; Get the reconnect duration.

    privateServerLinkCode := getSetting("PrivateServerLinkCode")  ; Get the private server code.
    if (privateServerLinkCode == "") {
        try Run "roblox://placeID=8737899170"  ; Default reconnect without private server.
    }
    else {
        try Run "roblox://placeID=8737899170&linkCode=" privateServerLinkCode  ; Reconnect using private server link.
    }

    Loop reconnectTime {
        ;setCurrentAction("Reconnecting " A_Index "/" reconnectTime)  ; Update reconnecting progress.
        Sleep ONE_SECOND  ; Wait for 1 second.
    }
}

; ----------------------------------------------------------------------------------------
; checkForDisconnect Function
; Description: Checks if the Roblox game has been disconnected by searching for specific phrases within a designated window area.
; Operation:
;   - Activates the Roblox window to ensure it is in focus.
;   - Uses OCR to scan a specific window area for text.
;   - Matches the OCR result against known disconnection phrases.
; Dependencies:
;   - activateRoblox: Function to bring the Roblox window into focus.
;   - getOcrResult: Function to perform OCR on a specified area of the screen.
; Parameters: None
; Return: Boolean value indicating if disconnection phrases are detected (true) or not (false).
; ----------------------------------------------------------------------------------------
checkForDisconnect() {
    disconnectedWindowStart := [201, 175]  ; Define the start coordinates for the disconnection window.
    disconnectedWindowSize := [398, 248]   ; Define the size of the disconnection window.

    activateRoblox()  ; Focus the Roblox window.

    ; Perform OCR on the specified window area with a scaling factor of 20.
    ocrTextResult := getOcrResult(disconnectedWindowStart, disconnectedWindowSize, 20)

    ; Check for disconnection phrases in the OCR result.
    return (regexMatch(ocrTextResult, "Disconnected|Reconnect|Leave"))
}

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; MOVEMENT FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰





; ----------------------------------------------------------------------------------------
; moveDirection Function
; Description: Simulates pressing a directional key for a specified duration to move the character in a game.
; Operation:
;   - Sends a key down event for the specified key to initiate movement.
;   - Waits for the specified number of milliseconds to continue the movement.
;   - Sends a key up event to stop the movement.
; Dependencies: None
; Parameters:
;   - key: The directional key to be pressed (e.g., "w", "a", "s", "d").
;   - milliseconds: The duration in milliseconds to hold the key down.
; Return: None
; ----------------------------------------------------------------------------------------
moveDirection(key, milliseconds) {
    Send "{" key " down}"  ; Send the key down event to initiate movement.
    Sleep milliseconds  ; Wait for the specified duration to continue movement.
    Send "{" key " up}"  ; Send the key up event to stop movement.
}

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; WINDOW FUNCTIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
