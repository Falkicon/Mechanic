-- Generated APIDefinitions for namespace: C_CVar
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_CVar.AreCVarsLoaded"] = {
    key = "C_CVar.AreCVarsLoaded",
    name = "AreCVarsLoaded",
    category = "general",
    subcategory = "c_cvar",
    funcPath = "C_CVar.AreCVarsLoaded",
    params = {  },
    returns = { { name = "loaded", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CVar.GetCVar"] = {
    key = "C_CVar.GetCVar",
    name = "GetCVar",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.GetCVar",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "value", type = "string", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.GetCVarBitfield"] = {
    key = "C_CVar.GetCVarBitfield",
    name = "GetCVarBitfield",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.GetCVarBitfield",
    params = { { name = "name", type = "cstring", default = nil }, { name = "index", type = "luaIndex", default = nil } },
    returns = { { name = "value", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.GetCVarBool"] = {
    key = "C_CVar.GetCVarBool",
    name = "GetCVarBool",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.GetCVarBool",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "value", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.GetCVarDefault"] = {
    key = "C_CVar.GetCVarDefault",
    name = "GetCVarDefault",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.GetCVarDefault",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "defaultValue", type = "string", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.GetCVarInfo"] = {
    key = "C_CVar.GetCVarInfo",
    name = "GetCVarInfo",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.GetCVarInfo",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = { { name = "value", type = "cstring", canBeSecret = false }, { name = "defaultValue", type = "cstring", canBeSecret = false }, { name = "isStoredServerAccount", type = "bool", canBeSecret = false }, { name = "isStoredServerCharacter", type = "bool", canBeSecret = false }, { name = "isLockedFromUser", type = "bool", canBeSecret = false }, { name = "isSecure", type = "bool", canBeSecret = false }, { name = "isReadOnly", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.RegisterCVar"] = {
    key = "C_CVar.RegisterCVar",
    name = "RegisterCVar",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.RegisterCVar",
    params = { { name = "name", type = "cstring", default = nil }, { name = "value", type = "cstring", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.RemoveTempCVar"] = {
    key = "C_CVar.RemoveTempCVar",
    name = "RemoveTempCVar",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.RemoveTempCVar",
    params = { { name = "name", type = "cstring", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.ResetTestCVars"] = {
    key = "C_CVar.ResetTestCVars",
    name = "ResetTestCVars",
    category = "general",
    subcategory = "c_cvar",
    funcPath = "C_CVar.ResetTestCVars",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_CVar.SetCVar"] = {
    key = "C_CVar.SetCVar",
    name = "SetCVar",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.SetCVar",
    params = { { name = "name", type = "cstring", default = nil }, { name = "value", type = "cstring", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.SetCVarBitfield"] = {
    key = "C_CVar.SetCVarBitfield",
    name = "SetCVarBitfield",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.SetCVarBitfield",
    params = { { name = "name", type = "cstring", default = nil }, { name = "index", type = "luaIndex", default = nil }, { name = "value", type = "bool", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}

APIDefs["C_CVar.SetTempCVar"] = {
    key = "C_CVar.SetTempCVar",
    name = "SetTempCVar",
    category = "combat_midnight",
    subcategory = "c_cvar",
    funcPath = "C_CVar.SetTempCVar",
    params = { { name = "name", type = "cstring", default = nil }, { name = "value", type = "cstring", default = nil } },
    returns = {  },
    midnightImpact = "RESTRICTED",
    protected = true,
    midnightNote = "Secret behavior: SecretArguments=NotAllowed",
}
