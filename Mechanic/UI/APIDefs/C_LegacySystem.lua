-- Generated APIDefinitions for namespace: C_LegacySystem
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_LegacySystem.GetCurrentLegacyPoints"] = {
    key = "C_LegacySystem.GetCurrentLegacyPoints",
    name = "GetCurrentLegacyPoints",
    category = "general",
    subcategory = "c_legacysystem",
    funcPath = "C_LegacySystem.GetCurrentLegacyPoints",
    params = {  },
    returns = { { name = "level", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_LegacySystem.GetLegacyRewardTrackData"] = {
    key = "C_LegacySystem.GetLegacyRewardTrackData",
    name = "GetLegacyRewardTrackData",
    category = "general",
    subcategory = "c_legacysystem",
    funcPath = "C_LegacySystem.GetLegacyRewardTrackData",
    params = {  },
    returns = { { name = "data", type = "LegacyRewardTrackData", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_LegacySystem.GetLegacyRewardTrackLevels"] = {
    key = "C_LegacySystem.GetLegacyRewardTrackLevels",
    name = "GetLegacyRewardTrackLevels",
    category = "general",
    subcategory = "c_legacysystem",
    funcPath = "C_LegacySystem.GetLegacyRewardTrackLevels",
    params = {  },
    returns = { { name = "levels", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_LegacySystem.GetLegacyRewardTrackRewardsForLevel"] = {
    key = "C_LegacySystem.GetLegacyRewardTrackRewardsForLevel",
    name = "GetLegacyRewardTrackRewardsForLevel",
    category = "general",
    subcategory = "c_legacysystem",
    funcPath = "C_LegacySystem.GetLegacyRewardTrackRewardsForLevel",
    params = { { name = "level", type = "number", default = nil } },
    returns = { { name = "rewards", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
