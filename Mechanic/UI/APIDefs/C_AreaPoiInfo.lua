-- Generated APIDefinitions for namespace: C_AreaPoiInfo
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_AreaPoiInfo.GetAreaPOIForMap"] = {
    key = "C_AreaPoiInfo.GetAreaPOIForMap",
    name = "GetAreaPOIForMap",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetAreaPOIForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "areaPoiIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetAreaPOIInfo"] = {
    key = "C_AreaPoiInfo.GetAreaPOIInfo",
    name = "GetAreaPOIInfo",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetAreaPOIInfo",
    params = { { name = "uiMapID", type = "number", default = nil }, { name = "areaPoiID", type = "number", default = nil } },
    returns = { { name = "poiInfo", type = "AreaPOIInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetAreaPOISecondsLeft"] = {
    key = "C_AreaPoiInfo.GetAreaPOISecondsLeft",
    name = "GetAreaPOISecondsLeft",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetAreaPOISecondsLeft",
    params = { { name = "areaPoiID", type = "number", default = nil } },
    returns = { { name = "secondsLeft", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetDelvesForMap"] = {
    key = "C_AreaPoiInfo.GetDelvesForMap",
    name = "GetDelvesForMap",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetDelvesForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "areaPoiIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetDragonridingRacesForMap"] = {
    key = "C_AreaPoiInfo.GetDragonridingRacesForMap",
    name = "GetDragonridingRacesForMap",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetDragonridingRacesForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "areaPoiIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetEventsForMap"] = {
    key = "C_AreaPoiInfo.GetEventsForMap",
    name = "GetEventsForMap",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetEventsForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "areaPoiIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.GetQuestHubsForMap"] = {
    key = "C_AreaPoiInfo.GetQuestHubsForMap",
    name = "GetQuestHubsForMap",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.GetQuestHubsForMap",
    params = { { name = "uiMapID", type = "number", default = nil } },
    returns = { { name = "areaPoiIDs", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.IsAreaPOITimed"] = {
    key = "C_AreaPoiInfo.IsAreaPOITimed",
    name = "IsAreaPOITimed",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.IsAreaPOITimed",
    params = { { name = "areaPoiID", type = "number", default = nil } },
    returns = { { name = "isTimed", type = "bool", canBeSecret = false }, { name = "hideTimerInTooltip", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_AreaPoiInfo.MarkAreaPOISeen"] = {
    key = "C_AreaPoiInfo.MarkAreaPOISeen",
    name = "MarkAreaPOISeen",
    category = "map",
    subcategory = "c_areapoiinfo",
    funcPath = "C_AreaPoiInfo.MarkAreaPOISeen",
    params = { { name = "areaPoiID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
