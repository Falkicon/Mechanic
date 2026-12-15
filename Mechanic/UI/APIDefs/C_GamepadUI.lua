-- Generated APIDefinitions for namespace: C_GamepadUI
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_GamepadUI.GetFirstGamepadActionBarStorageSlotIndexForActiveStance"] = {
    key = "C_GamepadUI.GetFirstGamepadActionBarStorageSlotIndexForActiveStance",
    name = "GetFirstGamepadActionBarStorageSlotIndexForActiveStance",
    category = "general",
    subcategory = "c_gamepadui",
    funcPath = "C_GamepadUI.GetFirstGamepadActionBarStorageSlotIndexForActiveStance",
    params = {  },
    returns = { { name = "activeStanceFirstGamepadStorageSlotIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GamepadUI.GetFirstGamepadActionStorageSlotIndex"] = {
    key = "C_GamepadUI.GetFirstGamepadActionStorageSlotIndex",
    name = "GetFirstGamepadActionStorageSlotIndex",
    category = "general",
    subcategory = "c_gamepadui",
    funcPath = "C_GamepadUI.GetFirstGamepadActionStorageSlotIndex",
    params = {  },
    returns = { { name = "firstGamepadActionStorageSlotIndex", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GamepadUI.GetFirstGamepadPetActionStorageSlotIndex"] = {
    key = "C_GamepadUI.GetFirstGamepadPetActionStorageSlotIndex",
    name = "GetFirstGamepadPetActionStorageSlotIndex",
    category = "general",
    subcategory = "c_gamepadui",
    funcPath = "C_GamepadUI.GetFirstGamepadPetActionStorageSlotIndex",
    params = {  },
    returns = { { name = "firstGamepadPetActionStorageSlotID", type = "luaIndex", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_GamepadUI.IsValidGamepadActionStorageSlotIndex"] = {
    key = "C_GamepadUI.IsValidGamepadActionStorageSlotIndex",
    name = "IsValidGamepadActionStorageSlotIndex",
    category = "general",
    subcategory = "c_gamepadui",
    funcPath = "C_GamepadUI.IsValidGamepadActionStorageSlotIndex",
    params = { { name = "gamepadActionStorageSlotIndex", type = "luaIndex", default = nil } },
    returns = { { name = "isValid", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_GamepadUI.IsValidGamepadPossessBarStorageSlotIndex"] = {
    key = "C_GamepadUI.IsValidGamepadPossessBarStorageSlotIndex",
    name = "IsValidGamepadPossessBarStorageSlotIndex",
    category = "general",
    subcategory = "c_gamepadui",
    funcPath = "C_GamepadUI.IsValidGamepadPossessBarStorageSlotIndex",
    params = { { name = "gamepadPossessBarStorageSlotIndex", type = "luaIndex", default = nil } },
    returns = { { name = "isValid", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
