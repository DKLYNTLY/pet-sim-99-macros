#Requires AutoHotkey v2.0

localSettingsPath() {
    SplitPath SETTINGS_INI, , &settingsDir
    return settingsDir "\Settings.local.ini"
}

getSetting(keyName) {
    for field in settingsCatalog() {
        if (StrLower(field[2]) = StrLower(keyName)) {
            keyName := field[2]  ; Use the catalog spelling for INI reads.
            defaultValue := IniRead(SETTINGS_INI, "Settings", keyName, field[5])
            return IniRead(localSettingsPath(), "Settings", keyName, defaultValue)
        }
    }
    throw Error("Unknown setting: " keyName)
}
