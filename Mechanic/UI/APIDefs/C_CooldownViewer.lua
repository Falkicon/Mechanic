-- Generated APIDefinitions for namespace: C_CooldownViewer
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_CooldownViewer.GetCooldownViewerCategorySet"] = {
    key = "C_CooldownViewer.GetCooldownViewerCategorySet",
    name = "GetCooldownViewerCategorySet",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.GetCooldownViewerCategorySet",
    params = { { name = "category", type = "CooldownViewerCategory", default = nil }, { name = "allowUnlearned", type = "bool", default = false } },
    returns = { { name = "cooldownIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CooldownViewer.GetCooldownViewerCooldownInfo"] = {
    key = "C_CooldownViewer.GetCooldownViewerCooldownInfo",
    name = "GetCooldownViewerCooldownInfo",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.GetCooldownViewerCooldownInfo",
    params = { { name = "cooldownID", type = "number", default = nil } },
    returns = { { name = "cooldownInfo", type = "CooldownViewerCooldown", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CooldownViewer.GetGroupBuffItems"] = {
    key = "C_CooldownViewer.GetGroupBuffItems",
    name = "GetGroupBuffItems",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.GetGroupBuffItems",
    params = {  },
    returns = { { name = "groupBuffItems", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CooldownViewer.GetLayoutData"] = {
    key = "C_CooldownViewer.GetLayoutData",
    name = "GetLayoutData",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.GetLayoutData",
    params = {  },
    returns = { { name = "data", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CooldownViewer.GetValidAlertTypes"] = {
    key = "C_CooldownViewer.GetValidAlertTypes",
    name = "GetValidAlertTypes",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.GetValidAlertTypes",
    params = { { name = "cooldownID", type = "number", default = nil } },
    returns = { { name = "validAlertTypes", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CooldownViewer.IsCooldownViewerAvailable"] = {
    key = "C_CooldownViewer.IsCooldownViewerAvailable",
    name = "IsCooldownViewerAvailable",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.IsCooldownViewerAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false }, { name = "failureReason", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CooldownViewer.SetLayoutData"] = {
    key = "C_CooldownViewer.SetLayoutData",
    name = "SetLayoutData",
    category = "spell",
    subcategory = "c_cooldownviewer",
    funcPath = "C_CooldownViewer.SetLayoutData",
    params = { { name = "data", type = "cstring", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
