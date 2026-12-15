-- Generated APIDefinitions for namespace: C_StorePublic
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_StorePublic.DoesGroupHavePurchaseableProducts"] = {
    key = "C_StorePublic.DoesGroupHavePurchaseableProducts",
    name = "DoesGroupHavePurchaseableProducts",
    category = "general",
    subcategory = "c_storepublic",
    funcPath = "C_StorePublic.DoesGroupHavePurchaseableProducts",
    params = { { name = "groupID", type = "number", default = nil } },
    returns = { { name = "hasPurchaseableProducts", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_StorePublic.EventStoreUISetShown"] = {
    key = "C_StorePublic.EventStoreUISetShown",
    name = "EventStoreUISetShown",
    category = "general",
    subcategory = "c_storepublic",
    funcPath = "C_StorePublic.EventStoreUISetShown",
    params = { { name = "newShown", type = "bool", default = nil }, { name = "contextKey", type = "string", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_StorePublic.IsEnabled"] = {
    key = "C_StorePublic.IsEnabled",
    name = "IsEnabled",
    category = "general",
    subcategory = "c_storepublic",
    funcPath = "C_StorePublic.IsEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_StorePublic.IsRewardsShopEnabled"] = {
    key = "C_StorePublic.IsRewardsShopEnabled",
    name = "IsRewardsShopEnabled",
    category = "general",
    subcategory = "c_storepublic",
    funcPath = "C_StorePublic.IsRewardsShopEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_StorePublic.IsRewardsShopOverrideEnabled"] = {
    key = "C_StorePublic.IsRewardsShopOverrideEnabled",
    name = "IsRewardsShopOverrideEnabled",
    category = "general",
    subcategory = "c_storepublic",
    funcPath = "C_StorePublic.IsRewardsShopOverrideEnabled",
    params = {  },
    returns = { { name = "enabled", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
}
