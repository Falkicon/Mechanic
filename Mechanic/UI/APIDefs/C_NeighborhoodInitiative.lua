-- Generated APIDefinitions for namespace: C_NeighborhoodInitiative
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_NeighborhoodInitiative.AddTrackedInitiativeTask"] = {
    key = "C_NeighborhoodInitiative.AddTrackedInitiativeTask",
    name = "AddTrackedInitiativeTask",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.AddTrackedInitiativeTask",
    params = { { name = "initiativeTaskID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.GetActiveNeighborhood"] = {
    key = "C_NeighborhoodInitiative.GetActiveNeighborhood",
    name = "GetActiveNeighborhood",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetActiveNeighborhood",
    params = {  },
    returns = { { name = "neighborhoodGUID", type = "WOWGUID", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.GetAvailableHouseXP"] = {
    key = "C_NeighborhoodInitiative.GetAvailableHouseXP",
    name = "GetAvailableHouseXP",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetAvailableHouseXP",
    params = {  },
    returns = { { name = "availabeXP", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.GetInitiativeActivityLogInfo"] = {
    key = "C_NeighborhoodInitiative.GetInitiativeActivityLogInfo",
    name = "GetInitiativeActivityLogInfo",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetInitiativeActivityLogInfo",
    params = {  },
    returns = { { name = "info", type = "InitiativeActivityLogInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.GetInitiativeTaskChatLink"] = {
    key = "C_NeighborhoodInitiative.GetInitiativeTaskChatLink",
    name = "GetInitiativeTaskChatLink",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetInitiativeTaskChatLink",
    params = { { name = "initiativeTaskID", type = "number", default = nil } },
    returns = { { name = "link", type = "cstring", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.GetInitiativeTaskInfo"] = {
    key = "C_NeighborhoodInitiative.GetInitiativeTaskInfo",
    name = "GetInitiativeTaskInfo",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetInitiativeTaskInfo",
    params = { { name = "initiativeTaskID", type = "number", default = nil } },
    returns = { { name = "info", type = "InitiativeTaskInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.GetInitiativeTaskRewardScaling"] = {
    key = "C_NeighborhoodInitiative.GetInitiativeTaskRewardScaling",
    name = "GetInitiativeTaskRewardScaling",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetInitiativeTaskRewardScaling",
    params = { { name = "taskID", type = "number", default = nil }, { name = "numItems", type = "number", default = nil } },
    returns = { { name = "scaledAmount", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo"] = {
    key = "C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo",
    name = "GetNeighborhoodInitiativeInfo",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo",
    params = {  },
    returns = { { name = "info", type = "NeighborhoodInitiativeInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.GetRequiredLevel"] = {
    key = "C_NeighborhoodInitiative.GetRequiredLevel",
    name = "GetRequiredLevel",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetRequiredLevel",
    params = {  },
    returns = { { name = "reqLevel", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.GetTrackedInitiativeTasks"] = {
    key = "C_NeighborhoodInitiative.GetTrackedInitiativeTasks",
    name = "GetTrackedInitiativeTasks",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.GetTrackedInitiativeTasks",
    params = {  },
    returns = { { name = "trackedInitiativeTasks", type = "InitiativeTasksTracked", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.IsInitiativeEnabled"] = {
    key = "C_NeighborhoodInitiative.IsInitiativeEnabled",
    name = "IsInitiativeEnabled",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.IsInitiativeEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.IsPlayerInNeighborhoodGroup"] = {
    key = "C_NeighborhoodInitiative.IsPlayerInNeighborhoodGroup",
    name = "IsPlayerInNeighborhoodGroup",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.IsPlayerInNeighborhoodGroup",
    params = {  },
    returns = { { name = "inValidGroup", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.IsViewingActiveNeighborhood"] = {
    key = "C_NeighborhoodInitiative.IsViewingActiveNeighborhood",
    name = "IsViewingActiveNeighborhood",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.IsViewingActiveNeighborhood",
    params = {  },
    returns = { { name = "isViewingActiveNeighborhood", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.PlayerHasInitiativeAccess"] = {
    key = "C_NeighborhoodInitiative.PlayerHasInitiativeAccess",
    name = "PlayerHasInitiativeAccess",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.PlayerHasInitiativeAccess",
    params = {  },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.PlayerMeetsRequiredLevel"] = {
    key = "C_NeighborhoodInitiative.PlayerMeetsRequiredLevel",
    name = "PlayerMeetsRequiredLevel",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.PlayerMeetsRequiredLevel",
    params = {  },
    returns = { { name = "success", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.RemoveTrackedInitiativeTask"] = {
    key = "C_NeighborhoodInitiative.RemoveTrackedInitiativeTask",
    name = "RemoveTrackedInitiativeTask",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.RemoveTrackedInitiativeTask",
    params = { { name = "initiativeTaskID", type = "number", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.RequestInitiativeActivityLog"] = {
    key = "C_NeighborhoodInitiative.RequestInitiativeActivityLog",
    name = "RequestInitiativeActivityLog",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.RequestInitiativeActivityLog",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo"] = {
    key = "C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo",
    name = "RequestNeighborhoodInitiativeInfo",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo",
    params = {  },
    returns = {  },
    midnightImpact = "NORMAL",
}

APIDefs["C_NeighborhoodInitiative.SetActiveNeighborhood"] = {
    key = "C_NeighborhoodInitiative.SetActiveNeighborhood",
    name = "SetActiveNeighborhood",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.SetActiveNeighborhood",
    params = { { name = "neighborhoodGUID", type = "WOWGUID", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_NeighborhoodInitiative.SetViewingNeighborhood"] = {
    key = "C_NeighborhoodInitiative.SetViewingNeighborhood",
    name = "SetViewingNeighborhood",
    category = "general",
    subcategory = "c_neighborhoodinitiative",
    funcPath = "C_NeighborhoodInitiative.SetViewingNeighborhood",
    params = { { name = "neighborhoodGUID", type = "WOWGUID", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
