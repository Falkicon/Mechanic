-- Generated APIDefinitions for namespace: C_PlayerInfo
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_PlayerInfo.CanPlayerEnterChromieTime"] = {
    key = "C_PlayerInfo.CanPlayerEnterChromieTime",
    name = "CanPlayerEnterChromieTime",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.CanPlayerEnterChromieTime",
    params = {  },
    returns = { { name = "canEnter", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.CanPlayerUseAreaLoot"] = {
    key = "C_PlayerInfo.CanPlayerUseAreaLoot",
    name = "CanPlayerUseAreaLoot",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.CanPlayerUseAreaLoot",
    params = {  },
    returns = { { name = "canUseAreaLoot", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.CanPlayerUseMountEquipment"] = {
    key = "C_PlayerInfo.CanPlayerUseMountEquipment",
    name = "CanPlayerUseMountEquipment",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.CanPlayerUseMountEquipment",
    params = {  },
    returns = { { name = "canUseMountEquipment", type = "bool", canBeSecret = false }, { name = "failureReason", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.CanUseItem"] = {
    key = "C_PlayerInfo.CanUseItem",
    name = "CanUseItem",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.CanUseItem",
    params = { { name = "itemID", type = "number", default = nil } },
    returns = { { name = "isUseable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GUIDIsPlayer"] = {
    key = "C_PlayerInfo.GUIDIsPlayer",
    name = "GUIDIsPlayer",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GUIDIsPlayer",
    params = { { name = "guid", type = "WOWGUID", default = nil } },
    returns = { { name = "isPlayer", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetAlternateFormInfo"] = {
    key = "C_PlayerInfo.GetAlternateFormInfo",
    name = "GetAlternateFormInfo",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetAlternateFormInfo",
    params = {  },
    returns = { { name = "hasAlternateForm", type = "bool", canBeSecret = false }, { name = "inAlternateForm", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.GetClass"] = {
    key = "C_PlayerInfo.GetClass",
    name = "GetClass",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetClass",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "className", type = "cstring", canBeSecret = false }, { name = "classFilename", type = "cstring", canBeSecret = false }, { name = "classID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetContentDifficultyCreatureForPlayer"] = {
    key = "C_PlayerInfo.GetContentDifficultyCreatureForPlayer",
    name = "GetContentDifficultyCreatureForPlayer",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetContentDifficultyCreatureForPlayer",
    params = { { name = "unitToken", type = "UnitToken", default = "player" } },
    returns = { { name = "difficulty", type = "RelativeContentDifficulty", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetContentDifficultyQuestForPlayer"] = {
    key = "C_PlayerInfo.GetContentDifficultyQuestForPlayer",
    name = "GetContentDifficultyQuestForPlayer",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetContentDifficultyQuestForPlayer",
    params = { { name = "questID", type = "number", default = nil } },
    returns = { { name = "difficulty", type = "RelativeContentDifficulty", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetDisplayID"] = {
    key = "C_PlayerInfo.GetDisplayID",
    name = "GetDisplayID",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetDisplayID",
    params = {  },
    returns = { { name = "displayID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.GetGlidingInfo"] = {
    key = "C_PlayerInfo.GetGlidingInfo",
    name = "GetGlidingInfo",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetGlidingInfo",
    params = {  },
    returns = { { name = "isGliding", type = "bool", canBeSecret = false }, { name = "canGlide", type = "bool", canBeSecret = false }, { name = "forwardSpeed", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.GetInstancesUnlockedAtLevel"] = {
    key = "C_PlayerInfo.GetInstancesUnlockedAtLevel",
    name = "GetInstancesUnlockedAtLevel",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetInstancesUnlockedAtLevel",
    params = { { name = "level", type = "number", default = nil }, { name = "isRaid", type = "bool", default = nil } },
    returns = { { name = "dungeonID", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetName"] = {
    key = "C_PlayerInfo.GetName",
    name = "GetName",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetName",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "name", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetNativeDisplayID"] = {
    key = "C_PlayerInfo.GetNativeDisplayID",
    name = "GetNativeDisplayID",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetNativeDisplayID",
    params = {  },
    returns = { { name = "nativeDisplayID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.GetPetStableCreatureDisplayInfoID"] = {
    key = "C_PlayerInfo.GetPetStableCreatureDisplayInfoID",
    name = "GetPetStableCreatureDisplayInfoID",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetPetStableCreatureDisplayInfoID",
    params = { { name = "index", type = "number", default = nil } },
    returns = { { name = "creatureDisplayInfoID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetPlayerCharacterData"] = {
    key = "C_PlayerInfo.GetPlayerCharacterData",
    name = "GetPlayerCharacterData",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetPlayerCharacterData",
    params = {  },
    returns = { { name = "characterData", type = "PlayerInfoCharacterData", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.GetPlayerMythicPlusRatingSummary"] = {
    key = "C_PlayerInfo.GetPlayerMythicPlusRatingSummary",
    name = "GetPlayerMythicPlusRatingSummary",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetPlayerMythicPlusRatingSummary",
    params = { { name = "playerToken", type = "UnitToken", default = "player" } },
    returns = { { name = "ratingSummary", type = "MythicPlusRatingSummary", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetRace"] = {
    key = "C_PlayerInfo.GetRace",
    name = "GetRace",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetRace",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "raceID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.GetSex"] = {
    key = "C_PlayerInfo.GetSex",
    name = "GetSex",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.GetSex",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "sex", type = "UnitSex", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.HasAccountInventoryLock"] = {
    key = "C_PlayerInfo.HasAccountInventoryLock",
    name = "HasAccountInventoryLock",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.HasAccountInventoryLock",
    params = {  },
    returns = { { name = "hasAccountInventoryLock", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.HasVisibleInvSlot"] = {
    key = "C_PlayerInfo.HasVisibleInvSlot",
    name = "HasVisibleInvSlot",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.HasVisibleInvSlot",
    params = { { name = "slot", type = "luaIndex", default = nil } },
    returns = { { name = "isVisible", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.IsAccountBankEnabled"] = {
    key = "C_PlayerInfo.IsAccountBankEnabled",
    name = "IsAccountBankEnabled",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsAccountBankEnabled",
    params = {  },
    returns = { { name = "isAccountBankEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsCharacterBankEnabled"] = {
    key = "C_PlayerInfo.IsCharacterBankEnabled",
    name = "IsCharacterBankEnabled",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsCharacterBankEnabled",
    params = {  },
    returns = { { name = "isCharacterBankEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsConnected"] = {
    key = "C_PlayerInfo.IsConnected",
    name = "IsConnected",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsConnected",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "isConnected", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.IsDisplayRaceNative"] = {
    key = "C_PlayerInfo.IsDisplayRaceNative",
    name = "IsDisplayRaceNative",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsDisplayRaceNative",
    params = {  },
    returns = { { name = "isDisplayRaceNative", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsExpansionLandingPageUnlockedForPlayer"] = {
    key = "C_PlayerInfo.IsExpansionLandingPageUnlockedForPlayer",
    name = "IsExpansionLandingPageUnlockedForPlayer",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsExpansionLandingPageUnlockedForPlayer",
    params = { { name = "expansionID", type = "number", default = nil } },
    returns = { { name = "isUnlocked", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_PlayerInfo.IsMirrorImage"] = {
    key = "C_PlayerInfo.IsMirrorImage",
    name = "IsMirrorImage",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsMirrorImage",
    params = {  },
    returns = { { name = "isMirrorImage", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerEligibleForNPE"] = {
    key = "C_PlayerInfo.IsPlayerEligibleForNPE",
    name = "IsPlayerEligibleForNPE",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerEligibleForNPE",
    params = {  },
    returns = { { name = "isEligible", type = "bool", canBeSecret = false }, { name = "failureReason", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerEligibleForNPEv2"] = {
    key = "C_PlayerInfo.IsPlayerEligibleForNPEv2",
    name = "IsPlayerEligibleForNPEv2",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerEligibleForNPEv2",
    params = {  },
    returns = { { name = "isEligible", type = "bool", canBeSecret = false }, { name = "failureReason", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerInChromieTime"] = {
    key = "C_PlayerInfo.IsPlayerInChromieTime",
    name = "IsPlayerInChromieTime",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerInChromieTime",
    params = {  },
    returns = { { name = "inChromieTime", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerInRPE"] = {
    key = "C_PlayerInfo.IsPlayerInRPE",
    name = "IsPlayerInRPE",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerInRPE",
    params = {  },
    returns = { { name = "isInRPE", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerInTimerunningHeroicWorldTier"] = {
    key = "C_PlayerInfo.IsPlayerInTimerunningHeroicWorldTier",
    name = "IsPlayerInTimerunningHeroicWorldTier",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerInTimerunningHeroicWorldTier",
    params = {  },
    returns = { { name = "inTimerunningHeroicWorldTier", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsPlayerNPERestricted"] = {
    key = "C_PlayerInfo.IsPlayerNPERestricted",
    name = "IsPlayerNPERestricted",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsPlayerNPERestricted",
    params = {  },
    returns = { { name = "isRestricted", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsReturningCharacter"] = {
    key = "C_PlayerInfo.IsReturningCharacter",
    name = "IsReturningCharacter",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsReturningCharacter",
    params = {  },
    returns = { { name = "isReturning", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsSelfFoundActive"] = {
    key = "C_PlayerInfo.IsSelfFoundActive",
    name = "IsSelfFoundActive",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsSelfFoundActive",
    params = {  },
    returns = { { name = "active", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsTradingPostAvailable"] = {
    key = "C_PlayerInfo.IsTradingPostAvailable",
    name = "IsTradingPostAvailable",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsTradingPostAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsTravelersLogAvailable"] = {
    key = "C_PlayerInfo.IsTravelersLogAvailable",
    name = "IsTravelersLogAvailable",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsTravelersLogAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.IsTutorialsTabAvailable"] = {
    key = "C_PlayerInfo.IsTutorialsTabAvailable",
    name = "IsTutorialsTabAvailable",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.IsTutorialsTabAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.ShouldDisplaySurname"] = {
    key = "C_PlayerInfo.ShouldDisplaySurname",
    name = "ShouldDisplaySurname",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.ShouldDisplaySurname",
    params = {  },
    returns = { { name = "display", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_PlayerInfo.UnitIsSameServer"] = {
    key = "C_PlayerInfo.UnitIsSameServer",
    name = "UnitIsSameServer",
    category = "unit",
    subcategory = "c_playerinfo",
    funcPath = "C_PlayerInfo.UnitIsSameServer",
    params = { { name = "playerLocation", type = "PlayerLocation", default = nil } },
    returns = { { name = "unitIsSameServer", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
