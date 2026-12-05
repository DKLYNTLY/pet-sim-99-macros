; BIG Games Index public game data. Game tooltips still identify the three offers.
loadTreehouseCatalog(report := false) {
    global TREEHOUSE_CATALOG_OFFERS
    names := Map()
    names.CaseSense := false
    collections := Map("Charm", "Charms", "Enchant", "Enchants", "Potion", "Potions",
        "Misc", "MiscItems", "Pet", "Pets?configName=Huge%20Lumi%20Axolotl")

    catalog := Map()
    for category, collection in collections {
        path := InStr(collection, "?") ? "pet-lumi" : collection
        records := Map()
        for row in getTreehouseDatabaseRows("collection/" collection, path, 3600, "", report) {
            id := row.Get("configName", "")
            prefix := InStr(id, " | ")
            if prefix
                id := SubStr(id, prefix + 3)
            data := row.Get("configData", "")
            if id = "" || !(data is Map)
                continue
            records[id] := data
            tiers := data.Get("Tiers", "")
            if tiers is Array {
                for tier, metadata in tiers
                    addTreehouseCatalogOffer(names, category, id, tier, metadata)
            } else
                addTreehouseCatalogOffer(names, category, id, "NA", data)
        }
        catalog[category] := records
    }

    for name, item in ITEM_MAP {
        records := catalog[item.category]
        if !records.Has(item.id)
            continue

        data := records[item.id]
        tiers := data.Get("Tiers", "")
        if tiers is Array {
            tier := item.tn = "NA" ? 1 : item.tn
            if !tiers.Has(tier)
                continue
            data := tiers[tier]
        }

        rarity := data.Get("Rarity", data.Get("rarity", ""))
        if rarity is Map && COLOR_RARITY_MAP.Has(rarity.Get("_id", ""))
            item.rarity := rarity["_id"]
    }

    for name, item in TREEHOUSE_CATALOG_OFFERS {
        cached := names.Get(name, "")
        if !cached
            names[name] := item
        else if cached.id = item.id && cached.category = item.category && cached.tn = item.tn {
            cached.value := item.value
            cached.exists := item.exists
        }
    }
    TREEHOUSE_CATALOG_OFFERS := names
}

addTreehouseCatalogOffer(names, category, id, tier, data) {
    if !(data is Map)
        return
    name := data.Get("DisplayName", data.Get("Name", data.Get("name", "")))
    rarity := data.Get("Rarity", data.Get("rarity", ""))
    if name != "" && rarity is Map && COLOR_RARITY_MAP.Has(rarity.Get("_id", ""))
        names[name] := {id: id, category: category, tn: tier, rarity: rarity["_id"],
            value: 0, exists: 0, priority: 0}
}

refreshTreehouseTradingData(report := false) {
    rap := indexTreehouseValues(getTreehouseDatabaseRows("rap", "rap", 300, RAP_JSON, report))
    exists := indexTreehouseValues(getTreehouseDatabaseRows("exists", "exists", 900, "", report))

    for items in [ITEM_MAP, TREEHOUSE_CATALOG_OFFERS] {
        for name, item in items {
            tier := item.tn = "NA" ? (item.category = "Charm" ? 1 : 0) : item.tn
            key := item.category "|" item.id "|" tier
            legacyKey := item.category "|" item.id "|0"
            if rap.Count
                item.value := rap.Get(key, item.category = "Charm" ? rap.Get(legacyKey, 0) : 0)
            if exists.Count
                item.exists := exists.Get(key, item.category = "Charm" ? exists.Get(legacyKey, 0) : 0)
        }
    }
    return rap.Get("Misc|Secret Key|0", 0)
}

indexTreehouseValues(rows) {
    values := Map()
    for row in rows {
        data := row.Get("configData", "")
        if !(data is Map) || !data.Has("id") || data.Get("pt", 0) || data.Get("sh", 0)
            continue
        if row.Has("category") && row.Has("value")
            values[row["category"] "|" data["id"] "|" data.Get("tn", 0)] := row["value"]
    }
    return values
}

getTreehouseDatabaseRows(endpoint, cacheName, maxAge, fallbackFile := "", report := false) {
    if report
        report.total++
    cache := TREEHOUSE_DATABASE_CACHE "" cacheName ".json"
    modified := FileExist(cache) ? FileGetTime(cache, "M") : ""
    if !report && modified != "" && DateDiff(A_Now, modified, "Seconds") < maxAge {
        try return treehouseDatabaseData(FileRead(cache, "UTF-8"))
    }

    try {
        request := ComObject("WinHttp.WinHttpRequest.5.1")
        request.SetTimeouts(2500, 3000, 3000, 5000)
        request.Open("GET", TREEHOUSE_DATABASE_API endpoint, false)
        request.SetRequestHeader("Accept", "application/json")
        request.SetRequestHeader("User-Agent", "Mozilla/5.0 (compatible; TreehouseMacro/2.0)")
        request.Send()
        if request.Status != 200
            throw Error("HTTP " request.Status)

        json := request.ResponseText
        rows := treehouseDatabaseData(json)
        if report
            report.fetched++
    } catch as err {
        writeToErrorLog("BIG Games " endpoint ": " err.Message)
        for saved in [cache, fallbackFile] {
            if saved != "" && FileExist(saved) {
                try return treehouseDatabaseData(FileRead(saved, "UTF-8"))
            }
        }
        return []
    }

    try {
        DirCreate TREEHOUSE_DATABASE_CACHE
        pending := cache "." DllCall("GetCurrentProcessId", "UInt") ".tmp"
        if FileExist(pending)
            FileDelete pending
        FileAppend json, pending, "UTF-8-RAW"
        FileMove pending, cache, true
    } catch as err {
        writeToErrorLog("BIG Games cache " cacheName ": " err.Message)
    }
    return rows
}

treehouseDatabaseData(json) {
    envelope := Jxon_Load(&json)
    rows := envelope.Get("data", "")
    if envelope.Get("status", "") != "ok" || !(rows is Array) || rows.Length = 0
        throw Error("The database did not return any item records.")
    return rows
}
