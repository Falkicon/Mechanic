-- Generated APIDefinitions for namespace: C_ActionBar
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_ActionBar.EnableActionCombatActionRangeCheck"] = {
    key = "C_ActionBar.EnableActionCombatActionRangeCheck",
    name = "EnableActionCombatActionRangeCheck",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.EnableActionCombatActionRangeCheck",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "enable", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.EnableActionRangeCheck"] = {
    key = "C_ActionBar.EnableActionRangeCheck",
    name = "EnableActionRangeCheck",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.EnableActionRangeCheck",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "enable", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.EnterActionButton"] = {
    key = "C_ActionBar.EnterActionButton",
    name = "EnterActionButton",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.EnterActionButton",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.FindAssistedCombatActionButtons"] = {
    key = "C_ActionBar.FindAssistedCombatActionButtons",
    name = "FindAssistedCombatActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.FindAssistedCombatActionButtons",
    params = { { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "slots", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.FindFlyoutActionButtons"] = {
    key = "C_ActionBar.FindFlyoutActionButtons",
    name = "FindFlyoutActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.FindFlyoutActionButtons",
    params = { { name = "flyoutID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "slots", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.FindPetActionButtons"] = {
    key = "C_ActionBar.FindPetActionButtons",
    name = "FindPetActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.FindPetActionButtons",
    params = { { name = "petActionID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "slots", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.FindSpellActionButtons"] = {
    key = "C_ActionBar.FindSpellActionButtons",
    name = "FindSpellActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.FindSpellActionButtons",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "slots", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_ActionBar.ForceUpdateAction"] = {
    key = "C_ActionBar.ForceUpdateAction",
    name = "ForceUpdateAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.ForceUpdateAction",
    params = { { name = "slotID", type = "luaIndex", default = nil }, { name = "suppressEvents", type = "bool", default = false } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionAutocast"] = {
    key = "C_ActionBar.GetActionAutocast",
    name = "GetActionAutocast",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionAutocast",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "autocastAllowed", type = "bool", canBeSecret = false }, { name = "autocastEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionBarPage"] = {
    key = "C_ActionBar.GetActionBarPage",
    name = "GetActionBarPage",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionBarPage",
    params = {  },
    returns = { { name = "currentPage", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetActionChargeDuration"] = {
    key = "C_ActionBar.GetActionChargeDuration",
    name = "GetActionChargeDuration",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionChargeDuration",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionCharges"] = {
    key = "C_ActionBar.GetActionCharges",
    name = "GetActionCharges",
    category = "combat_midnight",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionCharges",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "chargeInfo", type = "SpellChargeInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionCooldown"] = {
    key = "C_ActionBar.GetActionCooldown",
    name = "GetActionCooldown",
    category = "combat_midnight",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionCooldown",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "cooldownInfo", type = "SpellCooldownInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionCooldownDuration"] = {
    key = "C_ActionBar.GetActionCooldownDuration",
    name = "GetActionCooldownDuration",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionCooldownDuration",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "ignoreGCD", type = "bool", default = false } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionDisplayCount"] = {
    key = "C_ActionBar.GetActionDisplayCount",
    name = "GetActionDisplayCount",
    category = "combat_midnight",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionDisplayCount",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "maxDisplayCount", type = "number", default = 9999 }, { name = "replacementString", type = "cstring", default = "*" } },
    returns = { { name = "displayCount", type = "string", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionLossOfControlCooldownDuration"] = {
    key = "C_ActionBar.GetActionLossOfControlCooldownDuration",
    name = "GetActionLossOfControlCooldownDuration",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionLossOfControlCooldownDuration",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionLossOfControlCooldownInfo"] = {
    key = "C_ActionBar.GetActionLossOfControlCooldownInfo",
    name = "GetActionLossOfControlCooldownInfo",
    category = "combat_midnight",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionLossOfControlCooldownInfo",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "lossOfControlInfo", type = "SpellLossOfControlInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionText"] = {
    key = "C_ActionBar.GetActionText",
    name = "GetActionText",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionText",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "text", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionTexture"] = {
    key = "C_ActionBar.GetActionTexture",
    name = "GetActionTexture",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionTexture",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "textureFileID", type = "fileID", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetActionUseCount"] = {
    key = "C_ActionBar.GetActionUseCount",
    name = "GetActionUseCount",
    category = "combat_midnight",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetActionUseCount",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "count", type = "number", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetBonusBarIndex"] = {
    key = "C_ActionBar.GetBonusBarIndex",
    name = "GetBonusBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetBonusBarIndex",
    params = {  },
    returns = { { name = "bonusBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetBonusBarIndexForSlot"] = {
    key = "C_ActionBar.GetBonusBarIndexForSlot",
    name = "GetBonusBarIndexForSlot",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetBonusBarIndexForSlot",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "bonusBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetBonusBarOffset"] = {
    key = "C_ActionBar.GetBonusBarOffset",
    name = "GetBonusBarOffset",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetBonusBarOffset",
    params = {  },
    returns = { { name = "bonusBarOffset", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetExtraBarIndex"] = {
    key = "C_ActionBar.GetExtraBarIndex",
    name = "GetExtraBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetExtraBarIndex",
    params = {  },
    returns = { { name = "extraBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetItemActionOnEquipSpellID"] = {
    key = "C_ActionBar.GetItemActionOnEquipSpellID",
    name = "GetItemActionOnEquipSpellID",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetItemActionOnEquipSpellID",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "onEquipSpellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetMultiCastBarIndex"] = {
    key = "C_ActionBar.GetMultiCastBarIndex",
    name = "GetMultiCastBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetMultiCastBarIndex",
    params = {  },
    returns = { { name = "multiCastBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetOverrideBarIndex"] = {
    key = "C_ActionBar.GetOverrideBarIndex",
    name = "GetOverrideBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetOverrideBarIndex",
    params = {  },
    returns = { { name = "overrideBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetOverrideBarSkin"] = {
    key = "C_ActionBar.GetOverrideBarSkin",
    name = "GetOverrideBarSkin",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetOverrideBarSkin",
    params = {  },
    returns = { { name = "textureFileID", type = "fileID", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetPetActionPetBarIndices"] = {
    key = "C_ActionBar.GetPetActionPetBarIndices",
    name = "GetPetActionPetBarIndices",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetPetActionPetBarIndices",
    params = { { name = "petActionID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "slots", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetProfessionQuality"] = {
    key = "C_ActionBar.GetProfessionQuality",
    name = "GetProfessionQuality",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetProfessionQuality",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "quality", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetProfessionQualityInfo"] = {
    key = "C_ActionBar.GetProfessionQualityInfo",
    name = "GetProfessionQualityInfo",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetProfessionQualityInfo",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "info", type = "CraftingQualityInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetSpell"] = {
    key = "C_ActionBar.GetSpell",
    name = "GetSpell",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetSpell",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "spellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetSpellTypeRestrictionForAction"] = {
    key = "C_ActionBar.GetSpellTypeRestrictionForAction",
    name = "GetSpellTypeRestrictionForAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetSpellTypeRestrictionForAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "restrictionType", type = "ActionBarSpellTypeRestriction", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.GetTempShapeshiftBarIndex"] = {
    key = "C_ActionBar.GetTempShapeshiftBarIndex",
    name = "GetTempShapeshiftBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetTempShapeshiftBarIndex",
    params = {  },
    returns = { { name = "tempShapeshiftBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetVehicleBarIndex"] = {
    key = "C_ActionBar.GetVehicleBarIndex",
    name = "GetVehicleBarIndex",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetVehicleBarIndex",
    params = {  },
    returns = { { name = "vehicleBarIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.GetWoWHackUltimateProgressPercent"] = {
    key = "C_ActionBar.GetWoWHackUltimateProgressPercent",
    name = "GetWoWHackUltimateProgressPercent",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.GetWoWHackUltimateProgressPercent",
    params = {  },
    returns = { { name = "percent", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.HasAction"] = {
    key = "C_ActionBar.HasAction",
    name = "HasAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "hasAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasAssistedCombatActionButtons"] = {
    key = "C_ActionBar.HasAssistedCombatActionButtons",
    name = "HasAssistedCombatActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasAssistedCombatActionButtons",
    params = { { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "hasButtons", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasBonusActionBar"] = {
    key = "C_ActionBar.HasBonusActionBar",
    name = "HasBonusActionBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasBonusActionBar",
    params = {  },
    returns = { { name = "hasBonusActionBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.HasExtraActionBar"] = {
    key = "C_ActionBar.HasExtraActionBar",
    name = "HasExtraActionBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasExtraActionBar",
    params = {  },
    returns = { { name = "hasExtraActionBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.HasFlyoutActionButtons"] = {
    key = "C_ActionBar.HasFlyoutActionButtons",
    name = "HasFlyoutActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasFlyoutActionButtons",
    params = { { name = "flyoutID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "hasFlyoutActionButtons", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasOverrideActionBar"] = {
    key = "C_ActionBar.HasOverrideActionBar",
    name = "HasOverrideActionBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasOverrideActionBar",
    params = {  },
    returns = { { name = "hasOverrideActionBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.HasPetActionButtons"] = {
    key = "C_ActionBar.HasPetActionButtons",
    name = "HasPetActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasPetActionButtons",
    params = { { name = "petActionID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "hasPetActionButtons", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasPetActionPetBarIndices"] = {
    key = "C_ActionBar.HasPetActionPetBarIndices",
    name = "HasPetActionPetBarIndices",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasPetActionPetBarIndices",
    params = { { name = "petActionID", type = "number", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "hasPetActionPetBarIndices", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasRangeRequirements"] = {
    key = "C_ActionBar.HasRangeRequirements",
    name = "HasRangeRequirements",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasRangeRequirements",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "hasRangeRequirements", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.HasSpellActionButtons"] = {
    key = "C_ActionBar.HasSpellActionButtons",
    name = "HasSpellActionButtons",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasSpellActionButtons",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "hasSpellActionButtons", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_ActionBar.HasTempShapeshiftActionBar"] = {
    key = "C_ActionBar.HasTempShapeshiftActionBar",
    name = "HasTempShapeshiftActionBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasTempShapeshiftActionBar",
    params = {  },
    returns = { { name = "hasTempShapeshiftActionBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.HasVehicleActionBar"] = {
    key = "C_ActionBar.HasVehicleActionBar",
    name = "HasVehicleActionBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.HasVehicleActionBar",
    params = {  },
    returns = { { name = "hasVehicleActionBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.IsActionInRange"] = {
    key = "C_ActionBar.IsActionInRange",
    name = "IsActionInRange",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsActionInRange",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "target", type = "UnitToken", default = "player" } },
    returns = { { name = "isInRange", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsAssistedCombatAction"] = {
    key = "C_ActionBar.IsAssistedCombatAction",
    name = "IsAssistedCombatAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsAssistedCombatAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "isAssistedCombatAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsAttackAction"] = {
    key = "C_ActionBar.IsAttackAction",
    name = "IsAttackAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsAttackAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isAttackAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsAutoCastPetAction"] = {
    key = "C_ActionBar.IsAutoCastPetAction",
    name = "IsAutoCastPetAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsAutoCastPetAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "isAutoCastPetAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsAutoRepeatAction"] = {
    key = "C_ActionBar.IsAutoRepeatAction",
    name = "IsAutoRepeatAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsAutoRepeatAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isAutoRepeatAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsConsumableAction"] = {
    key = "C_ActionBar.IsConsumableAction",
    name = "IsConsumableAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsConsumableAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isConsumableAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsCurrentAction"] = {
    key = "C_ActionBar.IsCurrentAction",
    name = "IsCurrentAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsCurrentAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isCurrentAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsEnabledAutoCastPetAction"] = {
    key = "C_ActionBar.IsEnabledAutoCastPetAction",
    name = "IsEnabledAutoCastPetAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsEnabledAutoCastPetAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "isEnabledAutoCastPetAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsEquippedAction"] = {
    key = "C_ActionBar.IsEquippedAction",
    name = "IsEquippedAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsEquippedAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isEquippedAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsEquippedGearOutfitAction"] = {
    key = "C_ActionBar.IsEquippedGearOutfitAction",
    name = "IsEquippedGearOutfitAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsEquippedGearOutfitAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "isEquippedGearOutfitAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsHarmfulAction"] = {
    key = "C_ActionBar.IsHarmfulAction",
    name = "IsHarmfulAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsHarmfulAction",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "useNeutral", type = "bool", default = nil } },
    returns = { { name = "isHarmful", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsHelpfulAction"] = {
    key = "C_ActionBar.IsHelpfulAction",
    name = "IsHelpfulAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsHelpfulAction",
    params = { { name = "actionID", type = "luaIndex", default = nil }, { name = "useNeutral", type = "bool", default = nil } },
    returns = { { name = "isHelpful", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsHighestSpellRank"] = {
    key = "C_ActionBar.IsHighestSpellRank",
    name = "IsHighestSpellRank",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsHighestSpellRank",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isHighestRank", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsInterruptAction"] = {
    key = "C_ActionBar.IsInterruptAction",
    name = "IsInterruptAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsInterruptAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = { { name = "isInterruptAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsItemAction"] = {
    key = "C_ActionBar.IsItemAction",
    name = "IsItemAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsItemAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isItemAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsMacroActionWithShowTooltip"] = {
    key = "C_ActionBar.IsMacroActionWithShowTooltip",
    name = "IsMacroActionWithShowTooltip",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsMacroActionWithShowTooltip",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isMacroActionWithShowTooltip", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsOnBarOrSpecialBar"] = {
    key = "C_ActionBar.IsOnBarOrSpecialBar",
    name = "IsOnBarOrSpecialBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsOnBarOrSpecialBar",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil }, { name = "setToSearch", type = "ActionBarSet", default = "All" } },
    returns = { { name = "isOnBarOrSpecialBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_ActionBar.IsPossessBarVisible"] = {
    key = "C_ActionBar.IsPossessBarVisible",
    name = "IsPossessBarVisible",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsPossessBarVisible",
    params = {  },
    returns = { { name = "isPossessBarVisible", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.IsStackableAction"] = {
    key = "C_ActionBar.IsStackableAction",
    name = "IsStackableAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsStackableAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isStackableAction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.IsUsableAction"] = {
    key = "C_ActionBar.IsUsableAction",
    name = "IsUsableAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.IsUsableAction",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "isUsable", type = "bool", canBeSecret = false }, { name = "isLackingResources", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.LeaveActionButton"] = {
    key = "C_ActionBar.LeaveActionButton",
    name = "LeaveActionButton",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.LeaveActionButton",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.PutActionInSlot"] = {
    key = "C_ActionBar.PutActionInSlot",
    name = "PutActionInSlot",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.PutActionInSlot",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.RegisterActionUIButton"] = {
    key = "C_ActionBar.RegisterActionUIButton",
    name = "RegisterActionUIButton",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.RegisterActionUIButton",
    params = { { name = "checkboxFrame", type = "SimpleCheckbox", default = nil }, { name = "actionID", type = "luaIndex", default = nil }, { name = "cooldownFrame", type = "CooldownFrame", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.SetActionBarPage"] = {
    key = "C_ActionBar.SetActionBarPage",
    name = "SetActionBarPage",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.SetActionBarPage",
    params = { { name = "pageIndex", type = "luaIndex", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.ShouldOverrideBarShowHealthBar"] = {
    key = "C_ActionBar.ShouldOverrideBarShowHealthBar",
    name = "ShouldOverrideBarShowHealthBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.ShouldOverrideBarShowHealthBar",
    params = {  },
    returns = { { name = "showHealthBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.ShouldOverrideBarShowManaBar"] = {
    key = "C_ActionBar.ShouldOverrideBarShowManaBar",
    name = "ShouldOverrideBarShowManaBar",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.ShouldOverrideBarShowManaBar",
    params = {  },
    returns = { { name = "showManaBar", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.ShouldShowKeyring"] = {
    key = "C_ActionBar.ShouldShowKeyring",
    name = "ShouldShowKeyring",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.ShouldShowKeyring",
    params = {  },
    returns = { { name = "isKeyringEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ActionBar.SpellMatchesActionSpellTypeRestriction"] = {
    key = "C_ActionBar.SpellMatchesActionSpellTypeRestriction",
    name = "SpellMatchesActionSpellTypeRestriction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.SpellMatchesActionSpellTypeRestriction",
    params = { { name = "spellID", type = "number", default = nil }, { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "actionMatchesSpellTypeRestriction", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.ToggleAutoCastPetAction"] = {
    key = "C_ActionBar.ToggleAutoCastPetAction",
    name = "ToggleAutoCastPetAction",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.ToggleAutoCastPetAction",
    params = { { name = "slotID", type = "luaIndex", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.UnregisterActionUIButton"] = {
    key = "C_ActionBar.UnregisterActionUIButton",
    name = "UnregisterActionUIButton",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.UnregisterActionUIButton",
    params = { { name = "checkboxFrame", type = "SimpleCheckbox", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ActionBar.UsesActionText"] = {
    key = "C_ActionBar.UsesActionText",
    name = "UsesActionText",
    category = "spell",
    subcategory = "c_actionbar",
    funcPath = "C_ActionBar.UsesActionText",
    params = { { name = "actionID", type = "luaIndex", default = nil } },
    returns = { { name = "usesActionText", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
