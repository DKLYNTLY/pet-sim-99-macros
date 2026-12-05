#Requires AutoHotkey v2.0
#Warn All, StdOut
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\MasteryScan.ahk"
global guiMain
global lvQuests := 0
global POTION_IN_PROGRESS := false
global NEXT_FRUIT_AT := 0, FRUIT_QUEST_BLOCKED_UNTIL := 0, COORDS := Map(), QUEST_RETRY_AFTER := Map()
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\Fruit.ahk"
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\ItemFallbacks.ahk"
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\RewardsScan.ahk"
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\Quests.ahk"
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\QuestTracker.ahk"
#Include "%A_ScriptDir%\..\..\macros\rank-quests\Modules\EggHatching.ahk"
runRegressionTests()
; Stubs make accidental game interaction fail in this policy-only test.
getSetting(*) => ""
getquestId(text) {
    for id, quest in QUEST_DATA {
        if RegExMatch(text, quest["Regex"])
            return id
    }
    return "-"
}
waitTime(*) => 0
pressGameHotkey(*) => 0
leftClickMouseAndWait(*) => 0
rightClickMouseAndWait(*) => 0
clientPointToWindow(*) => [0, 0]
screenPointToWindow(*) => [0, 0]
readClientRegion(*) => 0
readRankLevelText(*) => ""
readOutlinedBitmap(*) => ""
setCurrentAction(*) => 0
writeToLogFile(*) => 0
activateRoblox(*) => 0
activateMouseHover(*) => 0
openInventoryMenu(*) => 0
closeInventoryMenu(*) => 0
clickInventoryTab(*) => 0
clickInventorySearchBox(*) => 0
enterSearchText(*) => 0
moveMouseToCentreOfScreen(*) => 0
goToSupercomputer(*) => 0
clickMachineButton(*) => 0
selectSupercomputerSearchBox(*) => 0
findAngle(*) => 0
clickMachineOkButton(*) => 0
clickMachineSuccessButton(*) => 0
closeSuperComputerMenu(*) => 0
class OCR {
    static AsyncDeadline := 0
    static FromRect(*) => 0
}
runRegressionTests() {
    try {
        levels := parseMasteryLevels(["Masteries", "Pets", "Level 99", "Potions Mastery 60", "Enchants Lv. 90"])
        if levels.Count != 3 || levels["RecipePetsMastery"] != 99 || levels["RecipePotionsMastery"] != 60 || levels["RecipeEnchantsMastery"] != 90
            throw Error("Wrong mastery levels")
        if parseMasteryLevels(["Potions 60", "Potions 80"]).Count
            throw Error("Accepted conflicting levels")
        if masteryRecipeDiscount("Pet", 60, true) || masteryRecipeDiscount("Pet", 60) != 1 || masteryRecipeDiscount("Pet", 99, true) != 2
            throw Error("Wrong pet mastery discount")
        if masteryRecipeDiscount("Potion", 60) != 1 || masteryRecipeDiscount("Enchant", 90) != 2
            throw Error("Wrong item mastery discount")
        if wikiUpgradeInputs("Diamonds Potion II") != 3 || wikiUpgradeInputs("Diamonds Potion III") != 4
            throw Error("Wrong recipe")
        pool := collectionUpgradeCandidates(["Diamonds Potion II", "Damage Potion II"], "", true)
        if pool.Length != 4 || pool[2] != "Diamonds Potion III" || pool[3] != "Damage Potion II"
            throw Error("Wrong fallback order")
        if collectionUpgradeCandidates(["Diamonds Potion II"], "", false).Length != 1
            throw Error("Unexpected higher-tier fallback")
        if !tooltipMatchesItem("Treasure Hunter" Chr(10) "Potion 11", "Treasure Hunter Potion II")
            throw Error("Wrapped Treasure Hunter title was rejected")
        if tooltipMatchesItem("Treasure Hunter Potion 111", "Treasure Hunter Potion II")
            throw Error("Wrong Treasure Hunter tier")
        egg := parseEggTracker(["Hatch 40 of your best eggs", "60/100", "Break 2 comets", "0/2"], "20")
        if egg.remaining != 40 || egg.total != 100
            throw Error("Egg tracker progress was not associated with the hatch quest")
        egg := parseEggTracker(["Break 2 comets", "0/2", "Use 5 flags"], "20")
        if egg.present || egg.remaining >= 0
            throw Error("Replacement tracker quests were treated as hatch progress")
        counts := trackerQuestCounts(["Break 70 breakables in best area", "1.28k/1.35k",
            "Break 6 comets in best area", "2/8", "Break 2 coin jars", "4/6"])
        if counts.Count != 2 || counts["38"] != 6 || counts["31"] != 2
            throw Error("Tracker counts attached to the wrong quest")
        counts := trackerQuestCounts(["Break 1 comet", "3/3", "Break 2 coin jars", "Break 7 diamond breakables", "3/10"])
        if counts.Count != 1 || counts["32"] != 0
            throw Error("Tracker misread a completed or unrelated quest")
        counts := trackerQuestCounts(["Break 1 comet", "1/2", "Break 2 comets", "2/4"])
        if counts.Count
            throw Error("Duplicate tracker quests produced an ambiguous count")
        if potionQuestRemaining("Use 120 Tier IV Potions 8/128", "IV", 0, false) != 120
            throw Error("Potion OCR merged quest and progress counts")
        if potionQuestRemaining("Use 1ZO Tier IV Potions", "IV", 0, false) != 0
            throw Error("Unreadable quest amount triggered consumption")
        if potionQuestRemaining("Use 6 Tier IV Potions", "IV", 9) != 6
            throw Error("Live remaining count was ignored")
        for count in [5, 10, 25, 50] {
            if potionMenuAmount("Consume " count) != count
                throw Error("Batch choice was not recognized")
        }
        if potionMenuAmount("3 > Consume-IO") != 10 || potionMenuAmount("> Consume.25") != 25 || potionMenuAmount("> ConsumeS0") != 50
            throw Error("Screenshot menu OCR was rejected")
        if potionMenuAmount("> ConsumeJMaS")
            throw Error("Misread Max was accepted")
        if potionMenuAmount("Consume Max") || potionMenuAmount("Consume 500")
            throw Error("Unapproved batch was accepted")
        if !fruitQueueIsFull("You can only have 20 of this fruit active at once!")
            throw Error("Screenshot fruit message missed")
        if rankIsReadyToClaim("Rank 11 - Champion 320/330")
            throw Error("Claimed incomplete rank")
        if !rankIsReadyToClaim("Rank 11 - Champion 330/330")
            throw Error("Full rank not recognized")
        if rankIsReadyToClaim("Earn 2x Stars! 2,160")
            throw Error("Pass banner treated as rank")
        if rankIsReadyToClaim("Champion 44/45")
            throw Error("Reward count treated as star progress")
        if !tooltipMatchesItem("Coins Potion IV Legendary", "Coins Potion IV")
            throw Error("Exact tooltip match failed")
        if !tooltipMatchesItem("Coins 11 Rare", "Coins II")
            throw Error("Screenshot tooltip was rejected")
        if tooltipMatchesItem("Coins 111 Rare", "Coins II")
            throw Error("OCR tier normalization accepted the wrong tier")
        if tooltipMatchesItem("Coins Potion VII", "Coins Potion V")
            throw Error("Roman tier prefix collision")
        values := itemCandidates("Potion IV", "Coins Potion {tier}|Damage Potion {tier}|Huge Potion IV", "Huge|Cocktail", "IV")
        if values.Length != 2 || values[1] != "Coins Potion IV"
            throw Error("Fallback/exclusion expansion failed")
        if !itemIsExcluded("The Cocktail II", "Huge|Cocktail")
            throw Error("Excluded item allowed")
        if !(QUEST_PRIORITY["34-2"] > QUEST_PRIORITY["14"] && QUEST_PRIORITY["14"] > QUEST_PRIORITY["40"] && QUEST_PRIORITY["41"] > QUEST_PRIORITY["40"] && QUEST_PRIORITY["40"] > QUEST_PRIORITY["38"] && QUEST_PRIORITY["38"] > QUEST_PRIORITY["37"] && QUEST_PRIORITY["9"] == 0)
            throw Error("Priority ordering incorrect")
        before := [], after := []
        Loop 100 {
            before.Push(0)
            after.Push(A_Index <= 8 ? 1 : 0)
        }
        if !quantityBadgeChanged(before, after) || quantityBadgeChanged(before, before)
            throw Error("Quantity badge comparison failed")
        FileAppend "PASS: fruit message, rank gate, banner exclusion, exact tiers, fallbacks/exclusions, priorities." Chr(10), "*"
        ExitApp
    } catch as err {
        FileAppend err.Message " line " err.Line, "*"
        ExitApp 1
    }
}

