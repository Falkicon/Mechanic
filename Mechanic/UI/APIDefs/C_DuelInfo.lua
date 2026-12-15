-- Generated APIDefinitions for namespace: C_DuelInfo
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_DuelInfo.GetDuelerInfo"] = {
    key = "C_DuelInfo.GetDuelerInfo",
    name = "GetDuelerInfo",
    category = "general",
    subcategory = "c_duelinfo",
    funcPath = "C_DuelInfo.GetDuelerInfo",
    params = {  },
    returns = { { name = "duelerGuid", type = "WOWGUID", canBeSecret = false }, { name = "realLevel", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
