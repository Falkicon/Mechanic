-- Generated APIDefinitions for namespace: C_DamageMeter
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_DamageMeter.GetAvailableCombatSessions"] = {
    key = "C_DamageMeter.GetAvailableCombatSessions",
    name = "GetAvailableCombatSessions",
    category = "general",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetAvailableCombatSessions",
    params = {  },
    returns = { { name = "availableSessions", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_DamageMeter.GetCombatSessionFromID"] = {
    key = "C_DamageMeter.GetCombatSessionFromID",
    name = "GetCombatSessionFromID",
    category = "combat_midnight",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetCombatSessionFromID",
    params = { { name = "sessionID", type = "number", default = nil }, { name = "type", type = "DamageMeterType", default = nil } },
    returns = { { name = "session", type = "DamageMeterCombatSession", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenInCombat, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_DamageMeter.GetCombatSessionFromType"] = {
    key = "C_DamageMeter.GetCombatSessionFromType",
    name = "GetCombatSessionFromType",
    category = "combat_midnight",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetCombatSessionFromType",
    params = { { name = "sessionType", type = "DamageMeterSessionType", default = nil }, { name = "type", type = "DamageMeterType", default = nil } },
    returns = { { name = "session", type = "DamageMeterCombatSession", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenInCombat, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_DamageMeter.GetCombatSessionSourceFromID"] = {
    key = "C_DamageMeter.GetCombatSessionSourceFromID",
    name = "GetCombatSessionSourceFromID",
    category = "combat_midnight",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetCombatSessionSourceFromID",
    params = { { name = "sessionID", type = "number", default = nil }, { name = "type", type = "DamageMeterType", default = nil }, { name = "sourceGUID", type = "WOWGUID", default = nil }, { name = "sourceCreatureID", type = "number", default = nil } },
    returns = { { name = "sessionSource", type = "DamageMeterCombatSessionSource", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenInCombat, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_DamageMeter.GetCombatSessionSourceFromType"] = {
    key = "C_DamageMeter.GetCombatSessionSourceFromType",
    name = "GetCombatSessionSourceFromType",
    category = "combat_midnight",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetCombatSessionSourceFromType",
    params = { { name = "sessionType", type = "DamageMeterSessionType", default = nil }, { name = "type", type = "DamageMeterType", default = nil }, { name = "sourceGUID", type = "WOWGUID", default = nil }, { name = "sourceCreatureID", type = "number", default = nil } },
    returns = { { name = "sessionSource", type = "DamageMeterCombatSessionSource", canBeSecret = false } },
    midnightImpact = "CONDITIONAL",
    midnightNote = "Secret behavior: SecretWhenInCombat, SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_DamageMeter.GetSessionDurationSeconds"] = {
    key = "C_DamageMeter.GetSessionDurationSeconds",
    name = "GetSessionDurationSeconds",
    category = "general",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.GetSessionDurationSeconds",
    params = { { name = "sessionType", type = "DamageMeterSessionType", default = nil } },
    returns = { { name = "durationSeconds", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_DamageMeter.IsDamageMeterAvailable"] = {
    key = "C_DamageMeter.IsDamageMeterAvailable",
    name = "IsDamageMeterAvailable",
    category = "general",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.IsDamageMeterAvailable",
    params = {  },
    returns = { { name = "isAvailable", type = "bool", canBeSecret = false }, { name = "failureReason", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_DamageMeter.ResetAllCombatSessions"] = {
    key = "C_DamageMeter.ResetAllCombatSessions",
    name = "ResetAllCombatSessions",
    category = "general",
    subcategory = "c_damagemeter",
    funcPath = "C_DamageMeter.ResetAllCombatSessions",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}
