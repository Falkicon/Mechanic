-- Generated APIDefinitions for namespace: C_TransmogOutfitInfo
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_TransmogOutfitInfo.AddNewOutfit"] = {
    key = "C_TransmogOutfitInfo.AddNewOutfit",
    name = "AddNewOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.AddNewOutfit",
    params = { { name = "name", type = "cstring", default = nil }, { name = "icon", type = "fileID", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.CanPlayerTransmogSlot"] = {
    key = "C_TransmogOutfitInfo.CanPlayerTransmogSlot",
    name = "CanPlayerTransmogSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.CanPlayerTransmogSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "valid", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ChangeDisplayedOutfit"] = {
    key = "C_TransmogOutfitInfo.ChangeDisplayedOutfit",
    name = "ChangeDisplayedOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ChangeDisplayedOutfit",
    params = { { name = "outfitID", type = "number", default = nil }, { name = "trigger", type = "TransmogSituationTrigger", default = nil }, { name = "toggleLock", type = "bool", default = nil }, { name = "allowRemoveOutfit", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ChangeToOutfit"] = {
    key = "C_TransmogOutfitInfo.ChangeToOutfit",
    name = "ChangeToOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ChangeToOutfit",
    params = { { name = "playerFacingOutfitIndex", type = "number", default = nil }, { name = "allowRemoveOutfit", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ChangeViewedOutfit"] = {
    key = "C_TransmogOutfitInfo.ChangeViewedOutfit",
    name = "ChangeViewedOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ChangeViewedOutfit",
    params = { { name = "outfitID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ClearAllPendingSituations"] = {
    key = "C_TransmogOutfitInfo.ClearAllPendingSituations",
    name = "ClearAllPendingSituations",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ClearAllPendingSituations",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.ClearAllPendingTransmogs"] = {
    key = "C_TransmogOutfitInfo.ClearAllPendingTransmogs",
    name = "ClearAllPendingTransmogs",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ClearAllPendingTransmogs",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.ClearDisplayedOutfit"] = {
    key = "C_TransmogOutfitInfo.ClearDisplayedOutfit",
    name = "ClearDisplayedOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ClearDisplayedOutfit",
    params = { { name = "trigger", type = "TransmogSituationTrigger", default = nil }, { name = "toggleLock", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ClearOutfit"] = {
    key = "C_TransmogOutfitInfo.ClearOutfit",
    name = "ClearOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ClearOutfit",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.CommitAndApplyAllPending"] = {
    key = "C_TransmogOutfitInfo.CommitAndApplyAllPending",
    name = "CommitAndApplyAllPending",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.CommitAndApplyAllPending",
    params = { { name = "useAvailableDiscount", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.CommitOutfitInfo"] = {
    key = "C_TransmogOutfitInfo.CommitOutfitInfo",
    name = "CommitOutfitInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.CommitOutfitInfo",
    params = { { name = "outfitID", type = "number", default = nil }, { name = "name", type = "cstring", default = nil }, { name = "icon", type = "fileID", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.CommitPendingSituations"] = {
    key = "C_TransmogOutfitInfo.CommitPendingSituations",
    name = "CommitPendingSituations",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.CommitPendingSituations",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetActiveOutfitID"] = {
    key = "C_TransmogOutfitInfo.GetActiveOutfitID",
    name = "GetActiveOutfitID",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetActiveOutfitID",
    params = {  },
    returns = { { name = "outfitID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetAllSlotLocationInfo"] = {
    key = "C_TransmogOutfitInfo.GetAllSlotLocationInfo",
    name = "GetAllSlotLocationInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetAllSlotLocationInfo",
    params = {  },
    returns = { { name = "appearanceSlotInfo", type = "table", canBeSecret = false }, { name = "illusionSlotInfo", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetAllTransmogOutfitOptionSheatheCategoryInfo"] = {
    key = "C_TransmogOutfitInfo.GetAllTransmogOutfitOptionSheatheCategoryInfo",
    name = "GetAllTransmogOutfitOptionSheatheCategoryInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetAllTransmogOutfitOptionSheatheCategoryInfo",
    params = { { name = "imaID", type = "number", default = nil } },
    returns = { { name = "categoryInfo", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetCollectionInfoForSlotAndOption"] = {
    key = "C_TransmogOutfitInfo.GetCollectionInfoForSlotAndOption",
    name = "GetCollectionInfoForSlotAndOption",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetCollectionInfoForSlotAndOption",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil }, { name = "collectionType", type = "TransmogCollectionType", default = nil } },
    returns = { { name = "collectionInfo", type = "TransmogOutfitCollectionInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID"] = {
    key = "C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID",
    name = "GetCurrentlyViewedOutfitID",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetCurrentlyViewedOutfitID",
    params = {  },
    returns = { { name = "outfitID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetEquippedSlotOptionFromTransmogSlot"] = {
    key = "C_TransmogOutfitInfo.GetEquippedSlotOptionFromTransmogSlot",
    name = "GetEquippedSlotOptionFromTransmogSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetEquippedSlotOptionFromTransmogSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "option", type = "TransmogOutfitSlotOption", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetIllusionDefaultIMAIDForCollectionType"] = {
    key = "C_TransmogOutfitInfo.GetIllusionDefaultIMAIDForCollectionType",
    name = "GetIllusionDefaultIMAIDForCollectionType",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetIllusionDefaultIMAIDForCollectionType",
    params = { { name = "collectionType", type = "TransmogCollectionType", default = nil } },
    returns = { { name = "imaID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetItemModifiedAppearanceEffectiveCategory"] = {
    key = "C_TransmogOutfitInfo.GetItemModifiedAppearanceEffectiveCategory",
    name = "GetItemModifiedAppearanceEffectiveCategory",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetItemModifiedAppearanceEffectiveCategory",
    params = { { name = "imaID", type = "number", default = nil } },
    returns = { { name = "categoryID", type = "TransmogCollectionType", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetLinkedSlotInfo"] = {
    key = "C_TransmogOutfitInfo.GetLinkedSlotInfo",
    name = "GetLinkedSlotInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetLinkedSlotInfo",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "linkedSlotInfo", type = "TransmogOutfitLinkedSlotInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetMaxNumberOfTotalOutfitsForSource"] = {
    key = "C_TransmogOutfitInfo.GetMaxNumberOfTotalOutfitsForSource",
    name = "GetMaxNumberOfTotalOutfitsForSource",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetMaxNumberOfTotalOutfitsForSource",
    params = { { name = "source", type = "TransmogOutfitEntrySource", default = nil } },
    returns = { { name = "maxOutfitCount", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetMaxNumberOfUsableOutfits"] = {
    key = "C_TransmogOutfitInfo.GetMaxNumberOfUsableOutfits",
    name = "GetMaxNumberOfUsableOutfits",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetMaxNumberOfUsableOutfits",
    params = {  },
    returns = { { name = "maxOutfitCount", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetNextOutfitCost"] = {
    key = "C_TransmogOutfitInfo.GetNextOutfitCost",
    name = "GetNextOutfitCost",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetNextOutfitCost",
    params = {  },
    returns = { { name = "outfitCost", type = "BigUInteger", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetNumberOfOutfitsUnlockedForSource"] = {
    key = "C_TransmogOutfitInfo.GetNumberOfOutfitsUnlockedForSource",
    name = "GetNumberOfOutfitsUnlockedForSource",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetNumberOfOutfitsUnlockedForSource",
    params = { { name = "source", type = "TransmogOutfitEntrySource", default = nil } },
    returns = { { name = "unlockedOutfitCount", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOptionsForSlot"] = {
    key = "C_TransmogOutfitInfo.GetOptionsForSlot",
    name = "GetOptionsForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOptionsForSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "options", type = "table", canBeSecret = false }, { name = "artifactOptions", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitInfo"] = {
    key = "C_TransmogOutfitInfo.GetOutfitInfo",
    name = "GetOutfitInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitInfo",
    params = { { name = "outfitID", type = "number", default = nil } },
    returns = { { name = "outfitInfo", type = "TransmogOutfitEntryInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitInfoByName"] = {
    key = "C_TransmogOutfitInfo.GetOutfitInfoByName",
    name = "GetOutfitInfoByName",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitInfoByName",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "outfitInfo", type = "TransmogOutfitEntryInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitInfoByPlayerFacingIndex"] = {
    key = "C_TransmogOutfitInfo.GetOutfitInfoByPlayerFacingIndex",
    name = "GetOutfitInfoByPlayerFacingIndex",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitInfoByPlayerFacingIndex",
    params = { { name = "playerFacingOutfitIndex", type = "number", default = nil } },
    returns = { { name = "outfitInfo", type = "TransmogOutfitEntryInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitSituation"] = {
    key = "C_TransmogOutfitInfo.GetOutfitSituation",
    name = "GetOutfitSituation",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitSituation",
    params = { { name = "option", type = "TransmogSituationOption", default = nil } },
    returns = { { name = "value", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitSituationsEnabled"] = {
    key = "C_TransmogOutfitInfo.GetOutfitSituationsEnabled",
    name = "GetOutfitSituationsEnabled",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitSituationsEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetOutfitsInfo"] = {
    key = "C_TransmogOutfitInfo.GetOutfitsInfo",
    name = "GetOutfitsInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetOutfitsInfo",
    params = {  },
    returns = { { name = "outfitsInfo", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetPendingTransmogCost"] = {
    key = "C_TransmogOutfitInfo.GetPendingTransmogCost",
    name = "GetPendingTransmogCost",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetPendingTransmogCost",
    params = {  },
    returns = { { name = "cost", type = "BigUInteger", canBeSecret = false }, { name = "modifierFlags", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetSecondarySlotState"] = {
    key = "C_TransmogOutfitInfo.GetSecondarySlotState",
    name = "GetSecondarySlotState",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetSecondarySlotState",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil } },
    returns = { { name = "state", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetSetSourcesForSlot"] = {
    key = "C_TransmogOutfitInfo.GetSetSourcesForSlot",
    name = "GetSetSourcesForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetSetSourcesForSlot",
    params = { { name = "transmogSetID", type = "number", default = nil }, { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "sources", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetSlotGroupInfo"] = {
    key = "C_TransmogOutfitInfo.GetSlotGroupInfo",
    name = "GetSlotGroupInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetSlotGroupInfo",
    params = {  },
    returns = { { name = "slotGroups", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetSourceIDsForSlot"] = {
    key = "C_TransmogOutfitInfo.GetSourceIDsForSlot",
    name = "GetSourceIDsForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetSourceIDsForSlot",
    params = { { name = "transmogSetID", type = "number", default = nil }, { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "sources", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType"] = {
    key = "C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType",
    name = "GetTransmogOutfitSlotForInventoryType",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetTransmogOutfitSlotForInventoryType",
    params = { { name = "inventoryType", type = "luaIndex", default = nil } },
    returns = { { name = "slot", type = "TransmogOutfitSlot", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot"] = {
    key = "C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot",
    name = "GetTransmogOutfitSlotFromInventorySlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetTransmogOutfitSlotFromInventorySlot",
    params = { { name = "inventorySlot", type = "InventorySlots", default = nil } },
    returns = { { name = "slot", type = "TransmogOutfitSlot", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions"] = {
    key = "C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions",
    name = "GetUISituationCategoriesAndOptions",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetUISituationCategoriesAndOptions",
    params = {  },
    returns = { { name = "categoryData", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.GetUnassignedAtlasForSlot"] = {
    key = "C_TransmogOutfitInfo.GetUnassignedAtlasForSlot",
    name = "GetUnassignedAtlasForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetUnassignedAtlasForSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "atlas", type = "textureAtlas", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetUnassignedDisplayAtlasForSlot"] = {
    key = "C_TransmogOutfitInfo.GetUnassignedDisplayAtlasForSlot",
    name = "GetUnassignedDisplayAtlasForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetUnassignedDisplayAtlasForSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "atlas", type = "textureAtlas", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.GetViewedOutfitSlotInfo"] = {
    key = "C_TransmogOutfitInfo.GetViewedOutfitSlotInfo",
    name = "GetViewedOutfitSlotInfo",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.GetViewedOutfitSlotInfo",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "type", type = "TransmogType", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil } },
    returns = { { name = "slotInfo", type = "ViewedTransmogOutfitSlotInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.HasPendingOutfitSituations"] = {
    key = "C_TransmogOutfitInfo.HasPendingOutfitSituations",
    name = "HasPendingOutfitSituations",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.HasPendingOutfitSituations",
    params = {  },
    returns = { { name = "hasPending", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.HasPendingOutfitTransmogs"] = {
    key = "C_TransmogOutfitInfo.HasPendingOutfitTransmogs",
    name = "HasPendingOutfitTransmogs",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.HasPendingOutfitTransmogs",
    params = {  },
    returns = { { name = "hasPending", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.InTransmogEvent"] = {
    key = "C_TransmogOutfitInfo.InTransmogEvent",
    name = "InTransmogEvent",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.InTransmogEvent",
    params = {  },
    returns = { { name = "inTransmogEvent", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.IsEquippedGearOutfitDisplayed"] = {
    key = "C_TransmogOutfitInfo.IsEquippedGearOutfitDisplayed",
    name = "IsEquippedGearOutfitDisplayed",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsEquippedGearOutfitDisplayed",
    params = {  },
    returns = { { name = "isDisplayed", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.IsEquippedGearOutfitLocked"] = {
    key = "C_TransmogOutfitInfo.IsEquippedGearOutfitLocked",
    name = "IsEquippedGearOutfitLocked",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsEquippedGearOutfitLocked",
    params = {  },
    returns = { { name = "isLocked", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.IsLockedOutfit"] = {
    key = "C_TransmogOutfitInfo.IsLockedOutfit",
    name = "IsLockedOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsLockedOutfit",
    params = { { name = "outfitID", type = "number", default = nil } },
    returns = { { name = "isLocked", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.IsSlotWeaponSlot"] = {
    key = "C_TransmogOutfitInfo.IsSlotWeaponSlot",
    name = "IsSlotWeaponSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsSlotWeaponSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "isWeaponSlot", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.IsTransmogEnabled"] = {
    key = "C_TransmogOutfitInfo.IsTransmogEnabled",
    name = "IsTransmogEnabled",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsTransmogEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.IsUsableDiscountAvailable"] = {
    key = "C_TransmogOutfitInfo.IsUsableDiscountAvailable",
    name = "IsUsableDiscountAvailable",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsUsableDiscountAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.IsValidTransmogOutfitName"] = {
    key = "C_TransmogOutfitInfo.IsValidTransmogOutfitName",
    name = "IsValidTransmogOutfitName",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.IsValidTransmogOutfitName",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "isApproved", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.PickupOutfit"] = {
    key = "C_TransmogOutfitInfo.PickupOutfit",
    name = "PickupOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.PickupOutfit",
    params = { { name = "outfitID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.ResetOutfitSituations"] = {
    key = "C_TransmogOutfitInfo.ResetOutfitSituations",
    name = "ResetOutfitSituations",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.ResetOutfitSituations",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.RevertPendingTransmog"] = {
    key = "C_TransmogOutfitInfo.RevertPendingTransmog",
    name = "RevertPendingTransmog",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.RevertPendingTransmog",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "type", type = "TransmogType", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetOutfitSituationsEnabled"] = {
    key = "C_TransmogOutfitInfo.SetOutfitSituationsEnabled",
    name = "SetOutfitSituationsEnabled",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetOutfitSituationsEnabled",
    params = { { name = "enabled", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetOutfitToCustomSet"] = {
    key = "C_TransmogOutfitInfo.SetOutfitToCustomSet",
    name = "SetOutfitToCustomSet",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetOutfitToCustomSet",
    params = { { name = "transmogCustomSetID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetOutfitToOutfit"] = {
    key = "C_TransmogOutfitInfo.SetOutfitToOutfit",
    name = "SetOutfitToOutfit",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetOutfitToOutfit",
    params = { { name = "outfitID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetOutfitToSet"] = {
    key = "C_TransmogOutfitInfo.SetOutfitToSet",
    name = "SetOutfitToSet",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetOutfitToSet",
    params = { { name = "transmogSetID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetPendingTransmog"] = {
    key = "C_TransmogOutfitInfo.SetPendingTransmog",
    name = "SetPendingTransmog",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetPendingTransmog",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "type", type = "TransmogType", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil }, { name = "transmogID", type = "number", default = nil }, { name = "displayType", type = "TransmogOutfitDisplayType", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetPendingTransmogSheatheCategory"] = {
    key = "C_TransmogOutfitInfo.SetPendingTransmogSheatheCategory",
    name = "SetPendingTransmogSheatheCategory",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetPendingTransmogSheatheCategory",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil }, { name = "category", type = "TransmogOutfitSlotOptionSheatheCategory", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetSecondarySlotState"] = {
    key = "C_TransmogOutfitInfo.SetSecondarySlotState",
    name = "SetSecondarySlotState",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetSecondarySlotState",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil }, { name = "state", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SetViewedOptionForSlot"] = {
    key = "C_TransmogOutfitInfo.SetViewedOptionForSlot",
    name = "SetViewedOptionForSlot",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SetViewedOptionForSlot",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil }, { name = "option", type = "TransmogOutfitSlotOption", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.SlotHasSecondary"] = {
    key = "C_TransmogOutfitInfo.SlotHasSecondary",
    name = "SlotHasSecondary",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.SlotHasSecondary",
    params = { { name = "slot", type = "TransmogOutfitSlot", default = nil } },
    returns = { { name = "hasSecondary", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_TransmogOutfitInfo.TransmogEventActive"] = {
    key = "C_TransmogOutfitInfo.TransmogEventActive",
    name = "TransmogEventActive",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.TransmogEventActive",
    params = {  },
    returns = { { name = "transmogEventActive", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_TransmogOutfitInfo.UpdatePendingSituation"] = {
    key = "C_TransmogOutfitInfo.UpdatePendingSituation",
    name = "UpdatePendingSituation",
    category = "general",
    subcategory = "c_transmogoutfitinfo",
    funcPath = "C_TransmogOutfitInfo.UpdatePendingSituation",
    params = { { name = "option", type = "TransmogSituationOption", default = nil }, { name = "value", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
