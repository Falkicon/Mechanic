-- Generated APIDefinitions for namespace: C_Navigation
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_Navigation.GetDistance"] = {
    key = "C_Navigation.GetDistance",
    name = "GetDistance",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.GetDistance",
    params = {  },
    returns = { { name = "distance", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Navigation.GetFrame"] = {
    key = "C_Navigation.GetFrame",
    name = "GetFrame",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.GetFrame",
    params = {  },
    returns = { { name = "frame", type = "ScriptRegion", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Navigation.GetNearestPartyMemberToken"] = {
    key = "C_Navigation.GetNearestPartyMemberToken",
    name = "GetNearestPartyMemberToken",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.GetNearestPartyMemberToken",
    params = {  },
    returns = { { name = "unitToken", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Navigation.GetNextWaypointForMap"] = {
    key = "C_Navigation.GetNextWaypointForMap",
    name = "GetNextWaypointForMap",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.GetNextWaypointForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "x", type = "number", canBeSecret = false }, { name = "y", type = "number", canBeSecret = false }, { name = "waypointDescription", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Navigation.GetTargetState"] = {
    key = "C_Navigation.GetTargetState",
    name = "GetTargetState",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.GetTargetState",
    params = {  },
    returns = { { name = "state", type = "NavigationState", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Navigation.HasValidScreenPosition"] = {
    key = "C_Navigation.HasValidScreenPosition",
    name = "HasValidScreenPosition",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.HasValidScreenPosition",
    params = {  },
    returns = { { name = "hasValidScreenPosition", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Navigation.WasClampedToScreen"] = {
    key = "C_Navigation.WasClampedToScreen",
    name = "WasClampedToScreen",
    category = "map",
    subcategory = "c_navigation",
    funcPath = "C_Navigation.WasClampedToScreen",
    params = {  },
    returns = { { name = "wasClamped", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
