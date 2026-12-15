-- Generated APIDefinitions for namespace: C_WoWHackCharacterStats
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_WoWHackCharacterStats.AddPendingStatPointsFromConfig"] = {
    key = "C_WoWHackCharacterStats.AddPendingStatPointsFromConfig",
    name = "AddPendingStatPointsFromConfig",
    category = "general",
    subcategory = "c_wowhackcharacterstats",
    funcPath = "C_WoWHackCharacterStats.AddPendingStatPointsFromConfig",
    params = { { name = "configID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_WoWHackCharacterStats.ClearPendingStatPoints"] = {
    key = "C_WoWHackCharacterStats.ClearPendingStatPoints",
    name = "ClearPendingStatPoints",
    category = "general",
    subcategory = "c_wowhackcharacterstats",
    funcPath = "C_WoWHackCharacterStats.ClearPendingStatPoints",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_WoWHackCharacterStats.GetStatPointsBySpellID"] = {
    key = "C_WoWHackCharacterStats.GetStatPointsBySpellID",
    name = "GetStatPointsBySpellID",
    category = "general",
    subcategory = "c_wowhackcharacterstats",
    funcPath = "C_WoWHackCharacterStats.GetStatPointsBySpellID",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "estimatedPoints", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_WoWHackCharacterStats.GetStatPointsChangeBySpellID"] = {
    key = "C_WoWHackCharacterStats.GetStatPointsChangeBySpellID",
    name = "GetStatPointsChangeBySpellID",
    category = "general",
    subcategory = "c_wowhackcharacterstats",
    funcPath = "C_WoWHackCharacterStats.GetStatPointsChangeBySpellID",
    params = { { name = "statSpellID", type = "number", default = nil }, { name = "increaseSpellID", type = "number", default = nil } },
    returns = { { name = "estimatedPointsChange", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
