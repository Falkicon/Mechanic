-- Generated APIDefinitions for namespace: C_ScribeUI
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_ScribeUI.GetClassInfoFromClassID"] = {
    key = "C_ScribeUI.GetClassInfoFromClassID",
    name = "GetClassInfoFromClassID",
    category = "general",
    subcategory = "c_scribeui",
    funcPath = "C_ScribeUI.GetClassInfoFromClassID",
    params = { { name = "classID", type = "ScribeClassID", default = nil } },
    returns = { { name = "classInfo", type = "ScribeClassInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_ScribeUI.GetCurrClassID"] = {
    key = "C_ScribeUI.GetCurrClassID",
    name = "GetCurrClassID",
    category = "general",
    subcategory = "c_scribeui",
    funcPath = "C_ScribeUI.GetCurrClassID",
    params = {  },
    returns = { { name = "classID", type = "ScribeClassID", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_ScribeUI.SetCurrClassID"] = {
    key = "C_ScribeUI.SetCurrClassID",
    name = "SetCurrClassID",
    category = "general",
    subcategory = "c_scribeui",
    funcPath = "C_ScribeUI.SetCurrClassID",
    params = { { name = "classID", type = "ScribeClassID", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
