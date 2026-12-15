-- Generated APIDefinitions for namespace: C_MawBuffs
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_MawBuffs.GetMawBuff"] = {
    key = "C_MawBuffs.GetMawBuff",
    name = "GetMawBuff",
    category = "unit",
    subcategory = "c_mawbuffs",
    funcPath = "C_MawBuffs.GetMawBuff",
    params = { { name = "index", type = "luaIndex", default = nil } },
    returns = { { name = "aura", type = "AuraData", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_MawBuffs.HasAnyMawBuffs"] = {
    key = "C_MawBuffs.HasAnyMawBuffs",
    name = "HasAnyMawBuffs",
    category = "unit",
    subcategory = "c_mawbuffs",
    funcPath = "C_MawBuffs.HasAnyMawBuffs",
    params = {  },
    returns = { { name = "hasAny", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
