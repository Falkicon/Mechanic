-- Generated APIDefinitions for namespace: C_EncounterJournal
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_EncounterJournal.GetBaseDifficultyID"] = {
    key = "C_EncounterJournal.GetBaseDifficultyID",
    name = "GetBaseDifficultyID",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetBaseDifficultyID",
    params = { { name = "difficultyID", type = "number", default = nil } },
    returns = { { name = "baseDifficultyID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetDungeonEntrancesForMap"] = {
    key = "C_EncounterJournal.GetDungeonEntrancesForMap",
    name = "GetDungeonEntrancesForMap",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetDungeonEntrancesForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "dungeonEntrances", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetEncounterJournalLink"] = {
    key = "C_EncounterJournal.GetEncounterJournalLink",
    name = "GetEncounterJournalLink",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetEncounterJournalLink",
    params = { { name = "linkType", type = "JournalLinkTypes", default = nil }, { name = "ID", type = "number", default = nil }, { name = "displayText", type = "string", default = nil }, { name = "difficultyID", type = "number", default = nil } },
    returns = { { name = "link", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetEncountersOnMap"] = {
    key = "C_EncounterJournal.GetEncountersOnMap",
    name = "GetEncountersOnMap",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetEncountersOnMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "encounters", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetInstanceForGameMap"] = {
    key = "C_EncounterJournal.GetInstanceForGameMap",
    name = "GetInstanceForGameMap",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetInstanceForGameMap",
    params = { { name = "mapID", type = "number", default = nil } },
    returns = { { name = "journalInstanceID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetLootInfo"] = {
    key = "C_EncounterJournal.GetLootInfo",
    name = "GetLootInfo",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetLootInfo",
    params = { { name = "id", type = "number", default = nil } },
    returns = { { name = "itemInfo", type = "EncounterJournalItemInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetLootInfoByIndex"] = {
    key = "C_EncounterJournal.GetLootInfoByIndex",
    name = "GetLootInfoByIndex",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetLootInfoByIndex",
    params = { { name = "index", type = "luaIndex", default = nil }, { name = "encounterIndex", type = "luaIndex", default = nil } },
    returns = { { name = "itemInfo", type = "EncounterJournalItemInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetSectionIconFlags"] = {
    key = "C_EncounterJournal.GetSectionIconFlags",
    name = "GetSectionIconFlags",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetSectionIconFlags",
    params = { { name = "sectionID", type = "number", default = nil } },
    returns = { { name = "iconFlags", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetSectionInfo"] = {
    key = "C_EncounterJournal.GetSectionInfo",
    name = "GetSectionInfo",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetSectionInfo",
    params = { { name = "sectionID", type = "number", default = nil } },
    returns = { { name = "info", type = "EncounterJournalSectionInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.GetSlotFilter"] = {
    key = "C_EncounterJournal.GetSlotFilter",
    name = "GetSlotFilter",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.GetSlotFilter",
    params = {  },
    returns = { { name = "filter", type = "ItemSlotFilterType", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterJournal.InitalizeSelectedTier"] = {
    key = "C_EncounterJournal.InitalizeSelectedTier",
    name = "InitalizeSelectedTier",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.InitalizeSelectedTier",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterJournal.InstanceHasDifficultyID"] = {
    key = "C_EncounterJournal.InstanceHasDifficultyID",
    name = "InstanceHasDifficultyID",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.InstanceHasDifficultyID",
    params = { { name = "difficultyID", type = "number", default = nil } },
    returns = { { name = "hasDifficultyID", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.InstanceHasLoot"] = {
    key = "C_EncounterJournal.InstanceHasLoot",
    name = "InstanceHasLoot",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.InstanceHasLoot",
    params = { { name = "instanceID", type = "number", default = nil } },
    returns = { { name = "hasLoot", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.IsEncounterComplete"] = {
    key = "C_EncounterJournal.IsEncounterComplete",
    name = "IsEncounterComplete",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.IsEncounterComplete",
    params = { { name = "journalEncounterID", type = "number", default = nil } },
    returns = { { name = "isEncounterComplete", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.OnClose"] = {
    key = "C_EncounterJournal.OnClose",
    name = "OnClose",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.OnClose",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterJournal.OnOpen"] = {
    key = "C_EncounterJournal.OnOpen",
    name = "OnOpen",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.OnOpen",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterJournal.ResetSlotFilter"] = {
    key = "C_EncounterJournal.ResetSlotFilter",
    name = "ResetSlotFilter",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.ResetSlotFilter",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_EncounterJournal.SetPreviewMythicPlusLevel"] = {
    key = "C_EncounterJournal.SetPreviewMythicPlusLevel",
    name = "SetPreviewMythicPlusLevel",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.SetPreviewMythicPlusLevel",
    params = { { name = "level", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.SetPreviewPvpTier"] = {
    key = "C_EncounterJournal.SetPreviewPvpTier",
    name = "SetPreviewPvpTier",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.SetPreviewPvpTier",
    params = { { name = "tier", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.SetSlotFilter"] = {
    key = "C_EncounterJournal.SetSlotFilter",
    name = "SetSlotFilter",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.SetSlotFilter",
    params = { { name = "filterSlot", type = "ItemSlotFilterType", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.SetTab"] = {
    key = "C_EncounterJournal.SetTab",
    name = "SetTab",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.SetTab",
    params = { { name = "tabIdx", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_EncounterJournal.StartArathiRPE"] = {
    key = "C_EncounterJournal.StartArathiRPE",
    name = "StartArathiRPE",
    category = "general",
    subcategory = "c_encounterjournal",
    funcPath = "C_EncounterJournal.StartArathiRPE",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}
