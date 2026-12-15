-- Generated APIDefinitions for namespace: C_Spell
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_Spell.CancelAutoRepeatSpell"] = {
    key = "C_Spell.CancelAutoRepeatSpell",
    name = "CancelAutoRepeatSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.CancelAutoRepeatSpell",
    params = {  },
    returns = { { name = "wasCancelled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.CancelItemTempEnchantment"] = {
    key = "C_Spell.CancelItemTempEnchantment",
    name = "CancelItemTempEnchantment",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.CancelItemTempEnchantment",
    params = { { name = "weaponSlot", type = "WeaponSlot", default = nil }, { name = "enchantmentType", type = "ItemEnchantType", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.CancelSpellByID"] = {
    key = "C_Spell.CancelSpellByID",
    name = "CancelSpellByID",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.CancelSpellByID",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.DoesSpellExist"] = {
    key = "C_Spell.DoesSpellExist",
    name = "DoesSpellExist",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.DoesSpellExist",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "spellExists", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.EnableSpellRangeCheck"] = {
    key = "C_Spell.EnableSpellRangeCheck",
    name = "EnableSpellRangeCheck",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.EnableSpellRangeCheck",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "enable", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetAuraStatChanges"] = {
    key = "C_Spell.GetAuraStatChanges",
    name = "GetAuraStatChanges",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetAuraStatChanges",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "healthChange", type = "number", canBeSecret = false }, { name = "powerTypeChanges", type = "table", canBeSecret = false }, { name = "statAuraChanges", type = "StatAuraChangeInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetBaseSpell"] = {
    key = "C_Spell.GetBaseSpell",
    name = "GetBaseSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetBaseSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "spec", type = "number", default = 0 } },
    returns = { { name = "baseSpellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetConfirmationPromptHideOnEscape"] = {
    key = "C_Spell.GetConfirmationPromptHideOnEscape",
    name = "GetConfirmationPromptHideOnEscape",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetConfirmationPromptHideOnEscape",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "hideOnEscape", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetDeadlyDebuffInfo"] = {
    key = "C_Spell.GetDeadlyDebuffInfo",
    name = "GetDeadlyDebuffInfo",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetDeadlyDebuffInfo",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "deadlyDebuffInfo", type = "DeadlyDebuffInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetItemCooldown"] = {
    key = "C_Spell.GetItemCooldown",
    name = "GetItemCooldown",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetItemCooldown",
    params = { { name = "itemID", type = "number", default = nil } },
    returns = { { name = "spellCooldownInfo", type = "SpellCooldownInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetItemModifiedAppearancesApplied"] = {
    key = "C_Spell.GetItemModifiedAppearancesApplied",
    name = "GetItemModifiedAppearancesApplied",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetItemModifiedAppearancesApplied",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "itemModifiedAppearanceIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetLastCategoryCooldownSource"] = {
    key = "C_Spell.GetLastCategoryCooldownSource",
    name = "GetLastCategoryCooldownSource",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetLastCategoryCooldownSource",
    params = { { name = "spellCategory", type = "number", default = nil } },
    returns = { { name = "spellID", type = "number", canBeSecret = false }, { name = "itemID", type = "number", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetMawPowerLinkBySpellID"] = {
    key = "C_Spell.GetMawPowerLinkBySpellID",
    name = "GetMawPowerLinkBySpellID",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetMawPowerLinkBySpellID",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil } },
    returns = { { name = "link", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetMawPowerRarityInfoBySpellID"] = {
    key = "C_Spell.GetMawPowerRarityInfoBySpellID",
    name = "GetMawPowerRarityInfoBySpellID",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetMawPowerRarityInfoBySpellID",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil } },
    returns = { { name = "rarityID", type = "number", canBeSecret = false }, { name = "rarityBorderAtlas", type = "textureAtlas", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetOverrideSpell"] = {
    key = "C_Spell.GetOverrideSpell",
    name = "GetOverrideSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetOverrideSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "spec", type = "number", default = 0 }, { name = "onlyKnown", type = "bool", default = true }, { name = "ignoreOverrideSpellID", type = "number", default = 0 } },
    returns = { { name = "overrideSpellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetSchoolString"] = {
    key = "C_Spell.GetSchoolString",
    name = "GetSchoolString",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSchoolString",
    params = { { name = "schoolMask", type = "number", default = nil } },
    returns = { { name = "result", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellAutoCast"] = {
    key = "C_Spell.GetSpellAutoCast",
    name = "GetSpellAutoCast",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellAutoCast",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "autoCastAllowed", type = "bool", canBeSecret = false }, { name = "autoCastEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellCastCount"] = {
    key = "C_Spell.GetSpellCastCount",
    name = "GetSpellCastCount",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellCastCount",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "castCount", type = "number", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellChargeDuration"] = {
    key = "C_Spell.GetSpellChargeDuration",
    name = "GetSpellChargeDuration",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellChargeDuration",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellCharges"] = {
    key = "C_Spell.GetSpellCharges",
    name = "GetSpellCharges",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellCharges",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "chargeInfo", type = "SpellChargeInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellCooldown"] = {
    key = "C_Spell.GetSpellCooldown",
    name = "GetSpellCooldown",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellCooldown",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "spellCooldownInfo", type = "SpellCooldownInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellCooldownDuration"] = {
    key = "C_Spell.GetSpellCooldownDuration",
    name = "GetSpellCooldownDuration",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellCooldownDuration",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "ignoreGCD", type = "bool", default = false } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellDescription"] = {
    key = "C_Spell.GetSpellDescription",
    name = "GetSpellDescription",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellDescription",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "description", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellDescriptionForItemLocation"] = {
    key = "C_Spell.GetSpellDescriptionForItemLocation",
    name = "GetSpellDescriptionForItemLocation",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellDescriptionForItemLocation",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "itemLocation", type = "ItemLocation", default = nil } },
    returns = { { name = "description", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellDisplayCount"] = {
    key = "C_Spell.GetSpellDisplayCount",
    name = "GetSpellDisplayCount",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellDisplayCount",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "maxDisplayCount", type = "number", default = 9999 }, { name = "replacementString", type = "cstring", default = "*" } },
    returns = { { name = "displayCount", type = "string", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.GetSpellIDForSpellIdentifier"] = {
    key = "C_Spell.GetSpellIDForSpellIdentifier",
    name = "GetSpellIDForSpellIdentifier",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellIDForSpellIdentifier",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "spellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellInfo"] = {
    key = "C_Spell.GetSpellInfo",
    name = "GetSpellInfo",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellInfo",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "spellInfo", type = "SpellInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellLevelLearned"] = {
    key = "C_Spell.GetSpellLevelLearned",
    name = "GetSpellLevelLearned",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellLevelLearned",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "levelLearned", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellLink"] = {
    key = "C_Spell.GetSpellLink",
    name = "GetSpellLink",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellLink",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "glyphID", type = "number", default = nil } },
    returns = { { name = "spellLink", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellLossOfControlCooldownDuration"] = {
    key = "C_Spell.GetSpellLossOfControlCooldownDuration",
    name = "GetSpellLossOfControlCooldownDuration",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellLossOfControlCooldownDuration",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "duration", type = "LuaDurationObject", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellLossOfControlCooldownInfo"] = {
    key = "C_Spell.GetSpellLossOfControlCooldownInfo",
    name = "GetSpellLossOfControlCooldownInfo",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellLossOfControlCooldownInfo",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "lossOfControlInfo", type = "SpellLossOfControlInfo", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenCooldownsRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellMaxCumulativeAuraApplications"] = {
    key = "C_Spell.GetSpellMaxCumulativeAuraApplications",
    name = "GetSpellMaxCumulativeAuraApplications",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellMaxCumulativeAuraApplications",
    params = { { name = "spellID", type = "SpellIdentifier", default = nil } },
    returns = { { name = "cumulativeAura", type = "number", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenUnitAuraRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellName"] = {
    key = "C_Spell.GetSpellName",
    name = "GetSpellName",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellName",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "name", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellPowerCost"] = {
    key = "C_Spell.GetSpellPowerCost",
    name = "GetSpellPowerCost",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellPowerCost",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "powerCosts", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellQueueWindow"] = {
    key = "C_Spell.GetSpellQueueWindow",
    name = "GetSpellQueueWindow",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellQueueWindow",
    params = {  },
    returns = { { name = "result", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.GetSpellSkillLineAbilityRank"] = {
    key = "C_Spell.GetSpellSkillLineAbilityRank",
    name = "GetSpellSkillLineAbilityRank",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellSkillLineAbilityRank",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "rank", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellSubtext"] = {
    key = "C_Spell.GetSpellSubtext",
    name = "GetSpellSubtext",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellSubtext",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "subtext", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellTexture"] = {
    key = "C_Spell.GetSpellTexture",
    name = "GetSpellTexture",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellTexture",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "iconID", type = "fileID", canBeSecret = false }, { name = "originalIconID", type = "fileID", canBeSecret = false }, { name = "conditionalIconID", type = "fileID", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetSpellTradeSkillLink"] = {
    key = "C_Spell.GetSpellTradeSkillLink",
    name = "GetSpellTradeSkillLink",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetSpellTradeSkillLink",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "spellLink", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.GetTargetSpellID"] = {
    key = "C_Spell.GetTargetSpellID",
    name = "GetTargetSpellID",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetTargetSpellID",
    params = {  },
    returns = { { name = "spellID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.GetVisibilityInfo"] = {
    key = "C_Spell.GetVisibilityInfo",
    name = "GetVisibilityInfo",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.GetVisibilityInfo",
    params = { { name = "spellID", type = "number", default = nil }, { name = "visibilityType", type = "SpellAuraVisibilityType", default = nil } },
    returns = { { name = "hasCustom", type = "bool", canBeSecret = false }, { name = "alwaysShowMine", type = "bool", canBeSecret = false }, { name = "showForMySpec", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsActiveSpell"] = {
    key = "C_Spell.IsActiveSpell",
    name = "IsActiveSpell",
    category = "combat_midnight",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsActiveSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "targetUnit", type = "UnitToken", default = "player" } },
    returns = { { name = "isActiveSpell", type = "bool", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenUnitAuraRestricted, SecretWhenUnitIdentityRestricted, SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsAutoAttackSpell"] = {
    key = "C_Spell.IsAutoAttackSpell",
    name = "IsAutoAttackSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsAutoAttackSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isAutoAttack", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsAutoRepeatSpell"] = {
    key = "C_Spell.IsAutoRepeatSpell",
    name = "IsAutoRepeatSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsAutoRepeatSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isAutoRepeat", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsClassTalentSpell"] = {
    key = "C_Spell.IsClassTalentSpell",
    name = "IsClassTalentSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsClassTalentSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isAutoRepeat", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsConsumableSpell"] = {
    key = "C_Spell.IsConsumableSpell",
    name = "IsConsumableSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsConsumableSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "consumable", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsCurrentSpell"] = {
    key = "C_Spell.IsCurrentSpell",
    name = "IsCurrentSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsCurrentSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isCurrentSpell", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsExternalDefensive"] = {
    key = "C_Spell.IsExternalDefensive",
    name = "IsExternalDefensive",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsExternalDefensive",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "isExternalDefensive", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsPressHoldReleaseSpell"] = {
    key = "C_Spell.IsPressHoldReleaseSpell",
    name = "IsPressHoldReleaseSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsPressHoldReleaseSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isPressHoldRelease", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsPriorityAura"] = {
    key = "C_Spell.IsPriorityAura",
    name = "IsPriorityAura",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsPriorityAura",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "isHighPriority", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsPvPTalentSpell"] = {
    key = "C_Spell.IsPvPTalentSpell",
    name = "IsPvPTalentSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsPvPTalentSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isAutoRepeat", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsRangedAutoAttackSpell"] = {
    key = "C_Spell.IsRangedAutoAttackSpell",
    name = "IsRangedAutoAttackSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsRangedAutoAttackSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isRangedAutoAttack", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSelfBuff"] = {
    key = "C_Spell.IsSelfBuff",
    name = "IsSelfBuff",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSelfBuff",
    params = { { name = "spellID", type = "number", default = nil } },
    returns = { { name = "hasSelfEffectsOnly", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsSpellCrowdControl"] = {
    key = "C_Spell.IsSpellCrowdControl",
    name = "IsSpellCrowdControl",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellCrowdControl",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isCrowdControl", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsSpellDataCached"] = {
    key = "C_Spell.IsSpellDataCached",
    name = "IsSpellDataCached",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellDataCached",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isCached", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.IsSpellDisabled"] = {
    key = "C_Spell.IsSpellDisabled",
    name = "IsSpellDisabled",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellDisabled",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "disabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellHarmful"] = {
    key = "C_Spell.IsSpellHarmful",
    name = "IsSpellHarmful",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellHarmful",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isHarmful", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellHelpful"] = {
    key = "C_Spell.IsSpellHelpful",
    name = "IsSpellHelpful",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellHelpful",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isHelpful", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellImportant"] = {
    key = "C_Spell.IsSpellImportant",
    name = "IsSpellImportant",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellImportant",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isImportant", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellInRange"] = {
    key = "C_Spell.IsSpellInRange",
    name = "IsSpellInRange",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellInRange",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "targetUnit", type = "UnitToken", default = "player" } },
    returns = { { name = "inRange", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellPassive"] = {
    key = "C_Spell.IsSpellPassive",
    name = "IsSpellPassive",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellPassive",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isPassive", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.IsSpellUsable"] = {
    key = "C_Spell.IsSpellUsable",
    name = "IsSpellUsable",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.IsSpellUsable",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "isUsable", type = "bool", canBeSecret = false }, { name = "insufficientPower", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.PickupSpell"] = {
    key = "C_Spell.PickupSpell",
    name = "PickupSpell",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.PickupSpell",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.PlaceTargetingSpellAtCursor"] = {
    key = "C_Spell.PlaceTargetingSpellAtCursor",
    name = "PlaceTargetingSpellAtCursor",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.PlaceTargetingSpellAtCursor",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.RequestLoadSpellData"] = {
    key = "C_Spell.RequestLoadSpellData",
    name = "RequestLoadSpellData",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.RequestLoadSpellData",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.SetSpellAutoCastEnabled"] = {
    key = "C_Spell.SetSpellAutoCastEnabled",
    name = "SetSpellAutoCastEnabled",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.SetSpellAutoCastEnabled",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil }, { name = "enabled", type = "bool", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Spell.SpellHasRange"] = {
    key = "C_Spell.SpellHasRange",
    name = "SpellHasRange",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.SpellHasRange",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = { { name = "hasRange", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenTainted",
}

APIDefs["C_Spell.TargetSpellChecksItemCondition"] = {
    key = "C_Spell.TargetSpellChecksItemCondition",
    name = "TargetSpellChecksItemCondition",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.TargetSpellChecksItemCondition",
    params = {  },
    returns = { { name = "result", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.TargetSpellIsEnchanting"] = {
    key = "C_Spell.TargetSpellIsEnchanting",
    name = "TargetSpellIsEnchanting",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.TargetSpellIsEnchanting",
    params = {  },
    returns = { { name = "isEnchanting", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.TargetSpellJumpsUpgradeTrack"] = {
    key = "C_Spell.TargetSpellJumpsUpgradeTrack",
    name = "TargetSpellJumpsUpgradeTrack",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.TargetSpellJumpsUpgradeTrack",
    params = {  },
    returns = { { name = "jumpsUpgradeTrack", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.TargetSpellReplacesBonusTree"] = {
    key = "C_Spell.TargetSpellReplacesBonusTree",
    name = "TargetSpellReplacesBonusTree",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.TargetSpellReplacesBonusTree",
    params = {  },
    returns = { { name = "result", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Spell.ToggleSpellAutoCast"] = {
    key = "C_Spell.ToggleSpellAutoCast",
    name = "ToggleSpellAutoCast",
    category = "spell",
    subcategory = "c_spell",
    funcPath = "C_Spell.ToggleSpellAutoCast",
    params = { { name = "spellIdentifier", type = "SpellIdentifier", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
