-- Generated APIDefinitions for namespace: C_GameRules
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_GameRules.AccountHasSDEnabled"] = {
    key = "C_GameRules.AccountHasSDEnabled",
    name = "AccountHasSDEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.AccountHasSDEnabled",
    params = {  },
    returns = { { name = "isSDEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.AlreadyShownOnce"] = {
    key = "C_GameRules.AlreadyShownOnce",
    name = "AlreadyShownOnce",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.AlreadyShownOnce",
    params = {  },
    returns = { { name = "alreadyShownOnce", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.AutoConnectToGameModeRealm"] = {
    key = "C_GameRules.AutoConnectToGameModeRealm",
    name = "AutoConnectToGameModeRealm",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.AutoConnectToGameModeRealm",
    params = { { name = "gameModeRecordID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.DoesGameModeHavePromo"] = {
    key = "C_GameRules.DoesGameModeHavePromo",
    name = "DoesGameModeHavePromo",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.DoesGameModeHavePromo",
    params = { { name = "gameModeRecordID", type = "number", default = nil } },
    returns = { { name = "hasPromo", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetActiveGameMode"] = {
    key = "C_GameRules.GetActiveGameMode",
    name = "GetActiveGameMode",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetActiveGameMode",
    params = {  },
    returns = { { name = "gameMode", type = "GameMode", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetActiveGameModeForSplashScreen"] = {
    key = "C_GameRules.GetActiveGameModeForSplashScreen",
    name = "GetActiveGameModeForSplashScreen",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetActiveGameModeForSplashScreen",
    params = {  },
    returns = { { name = "activeGameModeForSplashScreen", type = "GameMode", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetActiveGameModeRecIdForSplashScreen"] = {
    key = "C_GameRules.GetActiveGameModeRecIdForSplashScreen",
    name = "GetActiveGameModeRecIdForSplashScreen",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetActiveGameModeRecIdForSplashScreen",
    params = {  },
    returns = { { name = "activeGameModeRecIdForSplashScreen", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetCurrentEventRealmQueues"] = {
    key = "C_GameRules.GetCurrentEventRealmQueues",
    name = "GetCurrentEventRealmQueues",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetCurrentEventRealmQueues",
    params = {  },
    returns = { { name = "eventRealmQueues", type = "EventRealmQueues", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetCurrentGameModeDisplayInfo"] = {
    key = "C_GameRules.GetCurrentGameModeDisplayInfo",
    name = "GetCurrentGameModeDisplayInfo",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetCurrentGameModeDisplayInfo",
    params = {  },
    returns = { { name = "info", type = "GameModeDisplayInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetCurrentGameModeRecordID"] = {
    key = "C_GameRules.GetCurrentGameModeRecordID",
    name = "GetCurrentGameModeRecordID",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetCurrentGameModeRecordID",
    params = {  },
    returns = { { name = "gameModeRecordID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetDisplayedGameModeRecordIDAtIndex"] = {
    key = "C_GameRules.GetDisplayedGameModeRecordIDAtIndex",
    name = "GetDisplayedGameModeRecordIDAtIndex",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetDisplayedGameModeRecordIDAtIndex",
    params = { { name = "displayIndex", type = "luaIndex", default = nil } },
    returns = { { name = "gameModeRecordID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetForeverExperiencePreset"] = {
    key = "C_GameRules.GetForeverExperiencePreset",
    name = "GetForeverExperiencePreset",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetForeverExperiencePreset",
    params = {  },
    returns = { { name = "preset", type = "ForeverExperiencePreset", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetGameModeDisplayInfoByRecordID"] = {
    key = "C_GameRules.GetGameModeDisplayInfoByRecordID",
    name = "GetGameModeDisplayInfoByRecordID",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetGameModeDisplayInfoByRecordID",
    params = { { name = "gameModeRecordID", type = "number", default = nil } },
    returns = { { name = "info", type = "GameModeDisplayInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetGameModeGlueScreenName"] = {
    key = "C_GameRules.GetGameModeGlueScreenName",
    name = "GetGameModeGlueScreenName",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetGameModeGlueScreenName",
    params = {  },
    returns = { { name = "screenName", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.GetGameModePromoGlobalString"] = {
    key = "C_GameRules.GetGameModePromoGlobalString",
    name = "GetGameModePromoGlobalString",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetGameModePromoGlobalString",
    params = { { name = "gameModeRecordID", type = "number", default = nil } },
    returns = { { name = "promoGlobalString", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetGameRuleAsFloat"] = {
    key = "C_GameRules.GetGameRuleAsFloat",
    name = "GetGameRuleAsFloat",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetGameRuleAsFloat",
    params = { { name = "gameRule", type = "GameRule", default = nil }, { name = "decimalPlaces", type = "number", default = 0 } },
    returns = { { name = "value", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetGameRuleAsFrameStrata"] = {
    key = "C_GameRules.GetGameRuleAsFrameStrata",
    name = "GetGameRuleAsFrameStrata",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetGameRuleAsFrameStrata",
    params = { { name = "gameRule", type = "GameRule", default = nil } },
    returns = { { name = "frameStrata", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.GetNumDisplayedGameModes"] = {
    key = "C_GameRules.GetNumDisplayedGameModes",
    name = "GetNumDisplayedGameModes",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.GetNumDisplayedGameModes",
    params = {  },
    returns = { { name = "numDisplayedGameModes", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsAccountKeyBindingsEnabled"] = {
    key = "C_GameRules.IsAccountKeyBindingsEnabled",
    name = "IsAccountKeyBindingsEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsAccountKeyBindingsEnabled",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsCharacterlessLoginActive"] = {
    key = "C_GameRules.IsCharacterlessLoginActive",
    name = "IsCharacterlessLoginActive",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsCharacterlessLoginActive",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsClassAllowedForGameMode"] = {
    key = "C_GameRules.IsClassAllowedForGameMode",
    name = "IsClassAllowedForGameMode",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsClassAllowedForGameMode",
    params = { { name = "classID", type = "number", default = nil } },
    returns = { { name = "valid", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.IsGameModeEnabled"] = {
    key = "C_GameRules.IsGameModeEnabled",
    name = "IsGameModeEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsGameModeEnabled",
    params = { { name = "gameModeRecordID", type = "number", default = nil } },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.IsGameRuleActive"] = {
    key = "C_GameRules.IsGameRuleActive",
    name = "IsGameRuleActive",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsGameRuleActive",
    params = { { name = "gameRule", type = "GameRule", default = nil } },
    returns = { { name = "isActive", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.IsHardcoreActive"] = {
    key = "C_GameRules.IsHardcoreActive",
    name = "IsHardcoreActive",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsHardcoreActive",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsMultiActionBarVisibilityForced"] = {
    key = "C_GameRules.IsMultiActionBarVisibilityForced",
    name = "IsMultiActionBarVisibilityForced",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsMultiActionBarVisibilityForced",
    params = {  },
    returns = { { name = "valid", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsPersonalResourceDisplayEnabled"] = {
    key = "C_GameRules.IsPersonalResourceDisplayEnabled",
    name = "IsPersonalResourceDisplayEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsPersonalResourceDisplayEnabled",
    params = {  },
    returns = { { name = "isPersonalResourceDisplayEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsPlunderstorm"] = {
    key = "C_GameRules.IsPlunderstorm",
    name = "IsPlunderstorm",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsPlunderstorm",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsRewardsShopEnabled"] = {
    key = "C_GameRules.IsRewardsShopEnabled",
    name = "IsRewardsShopEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsRewardsShopEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsSDHDToggleEnabled"] = {
    key = "C_GameRules.IsSDHDToggleEnabled",
    name = "IsSDHDToggleEnabled",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsSDHDToggleEnabled",
    params = {  },
    returns = { { name = "isEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsSelfFoundAllowed"] = {
    key = "C_GameRules.IsSelfFoundAllowed",
    name = "IsSelfFoundAllowed",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsSelfFoundAllowed",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsStandard"] = {
    key = "C_GameRules.IsStandard",
    name = "IsStandard",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsStandard",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.IsWoWHack"] = {
    key = "C_GameRules.IsWoWHack",
    name = "IsWoWHack",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.IsWoWHack",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GameRules.SetAlreadyShownOnce"] = {
    key = "C_GameRules.SetAlreadyShownOnce",
    name = "SetAlreadyShownOnce",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.SetAlreadyShownOnce",
    params = { { name = "alreadyShownOnce", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.SetForeverExperiencePresetPostLogin"] = {
    key = "C_GameRules.SetForeverExperiencePresetPostLogin",
    name = "SetForeverExperiencePresetPostLogin",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.SetForeverExperiencePresetPostLogin",
    params = { { name = "preset", type = "ForeverExperiencePreset", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.SetForeverExperiencePresetPreLogin"] = {
    key = "C_GameRules.SetForeverExperiencePresetPreLogin",
    name = "SetForeverExperiencePresetPreLogin",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.SetForeverExperiencePresetPreLogin",
    params = { { name = "preset", type = "ForeverExperiencePreset", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.SetSDHDToggleValue"] = {
    key = "C_GameRules.SetSDHDToggleValue",
    name = "SetSDHDToggleValue",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.SetSDHDToggleValue",
    params = { { name = "setToSD", type = "bool", default = nil }, { name = "usageLocation", type = "SdToggleUsageLocationUI", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GameRules.ShouldShowGameModeSplashScreen"] = {
    key = "C_GameRules.ShouldShowGameModeSplashScreen",
    name = "ShouldShowGameModeSplashScreen",
    category = "general",
    subcategory = "c_gamerules",
    funcPath = "C_GameRules.ShouldShowGameModeSplashScreen",
    params = {  },
    returns = { { name = "shouldShowGameModeSplashScreen", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
