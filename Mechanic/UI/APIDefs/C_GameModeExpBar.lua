-- Generated APIDefinitions for namespace: C_GameModeExpBar
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_GameModeExpBar.GetCurrentLevel"] = {
    key = "C_GameModeExpBar.GetCurrentLevel",
    name = "GetCurrentLevel",
    category = "general",
    subcategory = "c_gamemodeexpbar",
    funcPath = "C_GameModeExpBar.GetCurrentLevel",
    params = {  },
    returns = { { name = "level", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameModeExpBar.GetCurrentXP"] = {
    key = "C_GameModeExpBar.GetCurrentXP",
    name = "GetCurrentXP",
    category = "general",
    subcategory = "c_gamemodeexpbar",
    funcPath = "C_GameModeExpBar.GetCurrentXP",
    params = {  },
    returns = { { name = "xp", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameModeExpBar.GetMaxXPForLevel"] = {
    key = "C_GameModeExpBar.GetMaxXPForLevel",
    name = "GetMaxXPForLevel",
    category = "general",
    subcategory = "c_gamemodeexpbar",
    funcPath = "C_GameModeExpBar.GetMaxXPForLevel",
    params = {  },
    returns = { { name = "maxXP", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
