-- Generated APIDefinitions for namespace: C_Texture
local _, ns = ...
local APIDefs = ns.APIDefinitions

APIDefs["C_Texture.ClearTitleIconTexture"] = {
    key = "C_Texture.ClearTitleIconTexture",
    name = "ClearTitleIconTexture",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.ClearTitleIconTexture",
    params = { { name = "texture", type = "SimpleTexture", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetAtlasElementID"] = {
    key = "C_Texture.GetAtlasElementID",
    name = "GetAtlasElementID",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetAtlasElementID",
    params = { { name = "atlas", type = "textureAtlas", default = nil } },
    returns = { { name = "elementID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetAtlasElements"] = {
    key = "C_Texture.GetAtlasElements",
    name = "GetAtlasElements",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetAtlasElements",
    params = {  },
    returns = { { name = "atlases", type = "table", canBeSecret = false } },
    midnightImpact = "NORMAL",
}

APIDefs["C_Texture.GetAtlasExists"] = {
    key = "C_Texture.GetAtlasExists",
    name = "GetAtlasExists",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetAtlasExists",
    params = { { name = "atlas", type = "textureAtlas", default = nil } },
    returns = { { name = "atlasExists", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetAtlasID"] = {
    key = "C_Texture.GetAtlasID",
    name = "GetAtlasID",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetAtlasID",
    params = { { name = "atlas", type = "textureAtlas", default = nil } },
    returns = { { name = "atlasID", type = "number", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetAtlasInfo"] = {
    key = "C_Texture.GetAtlasInfo",
    name = "GetAtlasInfo",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetAtlasInfo",
    params = { { name = "atlas", type = "textureAtlas", default = nil } },
    returns = { { name = "info", type = "AtlasInfo", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetBestTitleIconVersion"] = {
    key = "C_Texture.GetBestTitleIconVersion",
    name = "GetBestTitleIconVersion",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetBestTitleIconVersion",
    params = { { name = "texture", type = "SimpleTexture", default = nil } },
    returns = { { name = "version", type = "TitleIconVersion", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetFilenameFromFileDataID"] = {
    key = "C_Texture.GetFilenameFromFileDataID",
    name = "GetFilenameFromFileDataID",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetFilenameFromFileDataID",
    params = { { name = "fileDataID", type = "number", default = nil } },
    returns = { { name = "filename", type = "string", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.GetTitleIconTexture"] = {
    key = "C_Texture.GetTitleIconTexture",
    name = "GetTitleIconTexture",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.GetTitleIconTexture",
    params = { { name = "titleID", type = "string", default = nil }, { name = "version", type = "TitleIconVersion", default = nil }, { name = "callback", type = "GetTitleIconTextureCallback", default = nil }, { name = "subIcon", type = "string", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.IsTitleIconTextureReady"] = {
    key = "C_Texture.IsTitleIconTextureReady",
    name = "IsTitleIconTextureReady",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.IsTitleIconTextureReady",
    params = { { name = "titleID", type = "string", default = nil }, { name = "version", type = "TitleIconVersion", default = nil }, { name = "subIcon", type = "string", default = nil } },
    returns = { { name = "ready", type = "bool", canBeSecret = false } },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.SetTitleIconTexture"] = {
    key = "C_Texture.SetTitleIconTexture",
    name = "SetTitleIconTexture",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.SetTitleIconTexture",
    params = { { name = "texture", type = "SimpleTexture", default = nil }, { name = "titleID", type = "string", default = nil }, { name = "version", type = "TitleIconVersion", default = nil }, { name = "subIcon", type = "string", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}

APIDefs["C_Texture.SetURLTexture"] = {
    key = "C_Texture.SetURLTexture",
    name = "SetURLTexture",
    category = "general",
    subcategory = "c_texture",
    funcPath = "C_Texture.SetURLTexture",
    params = { { name = "texture", type = "SimpleTexture", default = nil }, { name = "url", type = "cstring", default = nil } },
    returns = {  },
    midnightImpact = "NORMAL",
    midnightNote = "Secret behavior: SecretArguments=AllowedWhenUntainted",
}
