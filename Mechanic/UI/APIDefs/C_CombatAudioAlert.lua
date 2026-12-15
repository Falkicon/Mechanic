-- Generated APIDefinitions for namespace: C_CombatAudioAlert
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_CombatAudioAlert.AddToKnownTargetingList"] = {
    key = "C_CombatAudioAlert.AddToKnownTargetingList",
    name = "AddToKnownTargetingList",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.AddToKnownTargetingList",
    params = { { name = "unit", type = "UnitToken", default = "player" } },
    returns = { { name = "added", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.GetCategoryVoice"] = {
    key = "C_CombatAudioAlert.GetCategoryVoice",
    name = "GetCategoryVoice",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetCategoryVoice",
    params = { { name = "category", type = "CombatAudioAlertCategory", default = nil } },
    returns = { { name = "voice", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.GetCategoryVolume"] = {
    key = "C_CombatAudioAlert.GetCategoryVolume",
    name = "GetCategoryVolume",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetCategoryVolume",
    params = { { name = "category", type = "CombatAudioAlertCategory", default = nil } },
    returns = { { name = "volume", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.GetFormatSetting"] = {
    key = "C_CombatAudioAlert.GetFormatSetting",
    name = "GetFormatSetting",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetFormatSetting",
    params = { { name = "unit", type = "CombatAudioAlertUnit", default = nil }, { name = "alertType", type = "CombatAudioAlertType", default = nil } },
    returns = { { name = "formatVal", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.GetSpeakerSpeed"] = {
    key = "C_CombatAudioAlert.GetSpeakerSpeed",
    name = "GetSpeakerSpeed",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetSpeakerSpeed",
    params = {  },
    returns = { { name = "speed", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CombatAudioAlert.GetSpecSetting"] = {
    key = "C_CombatAudioAlert.GetSpecSetting",
    name = "GetSpecSetting",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetSpecSetting",
    params = { { name = "setting", type = "CombatAudioAlertSpecSetting", default = nil } },
    returns = { { name = "value", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.GetThrottle"] = {
    key = "C_CombatAudioAlert.GetThrottle",
    name = "GetThrottle",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.GetThrottle",
    params = { { name = "throttleType", type = "CombatAudioAlertThrottle", default = nil } },
    returns = { { name = "throttle", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.IsEnabled"] = {
    key = "C_CombatAudioAlert.IsEnabled",
    name = "IsEnabled",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.IsEnabled",
    params = {  },
    returns = { { name = "isEnabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_CombatAudioAlert.RemoveFromKnownTargetingList"] = {
    key = "C_CombatAudioAlert.RemoveFromKnownTargetingList",
    name = "RemoveFromKnownTargetingList",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.RemoveFromKnownTargetingList",
    params = { { name = "unit", type = "UnitToken", default = "player" } },
    returns = { { name = "removed", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetCategoryVoice"] = {
    key = "C_CombatAudioAlert.SetCategoryVoice",
    name = "SetCategoryVoice",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetCategoryVoice",
    params = { { name = "category", type = "CombatAudioAlertCategory", default = nil }, { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetCategoryVolume"] = {
    key = "C_CombatAudioAlert.SetCategoryVolume",
    name = "SetCategoryVolume",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetCategoryVolume",
    params = { { name = "category", type = "CombatAudioAlertCategory", default = nil }, { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetFormatSetting"] = {
    key = "C_CombatAudioAlert.SetFormatSetting",
    name = "SetFormatSetting",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetFormatSetting",
    params = { { name = "unit", type = "CombatAudioAlertUnit", default = nil }, { name = "alertType", type = "CombatAudioAlertType", default = nil }, { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetSpeakerSpeed"] = {
    key = "C_CombatAudioAlert.SetSpeakerSpeed",
    name = "SetSpeakerSpeed",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetSpeakerSpeed",
    params = { { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetSpecSetting"] = {
    key = "C_CombatAudioAlert.SetSpecSetting",
    name = "SetSpecSetting",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetSpecSetting",
    params = { { name = "setting", type = "CombatAudioAlertSpecSetting", default = nil }, { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SetThrottle"] = {
    key = "C_CombatAudioAlert.SetThrottle",
    name = "SetThrottle",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SetThrottle",
    params = { { name = "throttleType", type = "CombatAudioAlertThrottle", default = nil }, { name = "newVal", type = "number", default = nil } },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_CombatAudioAlert.SpeakText"] = {
    key = "C_CombatAudioAlert.SpeakText",
    name = "SpeakText",
    category = "general",
    subcategory = "c_combataudioalert",
    funcPath = "C_CombatAudioAlert.SpeakText",
    params = { { name = "text", type = "string", default = nil }, { name = "category", type = "CombatAudioAlertCategory", default = nil }, { name = "allowOverlap", type = "bool", default = true } },
    returns = { { name = "utteranceID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
