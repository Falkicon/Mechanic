-- Run from the repository root: lua tests/ui_regressions.lua
-- Offline regressions for Tools, Tests, API Test Bench, and AceEvent r9 (Bugs 13-16a).
-- Uses recording stubs only; no WoW client required.

unpack = unpack or table.unpack

local SECRET = setmetatable({}, {
    __tostring = function() error("secret values must never be stringified") end,
    __eq = function() error("secret values must never be compared") end,
    __index = function() error("secret values must never be indexed") end,
    __len = function() error("secret values must never be measured") end,
})
local SECRET2 = setmetatable({}, {
    __tostring = function() error("secret2 must never be stringified") end,
    __eq = function() error("secret2 must never be compared") end,
    __index = function() error("secret2 must never be indexed") end,
    __len = function() error("secret2 must never be measured") end,
})

issecretvalue = function(value)
    return rawequal(value, SECRET) or rawequal(value, SECRET2)
end

function wipe(t)
    for k in pairs(t) do t[k] = nil end
    return t
end

---------------------------------------------------------------------------
-- Frame & FenUI stubs
---------------------------------------------------------------------------
local function newFrame(parent)
    local f = { shown = true, scripts = {}, children = {}, text = "" }
    local fontString = { GetStringWidth = function() return 40 end }
    local methods = {
        SetScript = function(self, event, fn) self.scripts[event] = fn end,
        HookScript = function(self, event, fn) self.scripts[event] = fn end,
        Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end,
        SetShown = function(self, v) self.shown = v and true or false end,
        IsShown = function(self) return self.shown end,
        IsVisible = function(self) return self.shown end,
        GetWidth = function() return 100 end,
        GetHeight = function() return 20 end,
        GetStringHeight = function() return 12 end,
        GetStringWidth = function() return 40 end,
        GetFontString = function() return fontString end,
        SetText = function(self, text) self.text = text end,
        GetText = function(self) return self.text end,
        GetParent = function(self) return self.parent end,
        SetParent = function(self, p)
            if self.parent then
                for i, c in ipairs(self.parent.children) do
                    if c == self then
                        table.remove(self.parent.children, i)
                        break
                    end
                end
            end
            self.parent = p
            if p then table.insert(p.children, self) end
        end,
        GetChildren = function(self) return unpack(self.children) end,
        CreateTexture = function(self) return newFrame(self) end,
        CreateFontString = function(self) return newFrame(self) end,
    }
    setmetatable(f, {
        __index = function(_, key)
            if methods[key] then return methods[key] end
            if type(key) == "string" and key:match("^%u") then return function() end end
        end,
    })
    if parent then
        f.parent = parent
        table.insert(parent.children, f)
    end
    return f
end

CreateFrame = function(_, _, parent) return newFrame(parent) end
GetTime = function() return 1000 end
date = function() return "2026-09-30 12:00:00" end
GetBuildInfo = function() return "12.0.0", "60000", "Sep 30 2026", 120000 end
local clock = 0
debugprofilestop = function()
    clock = clock + 1
    return clock
end
StaticPopupDialogs = {}
StaticPopup_Show = function() end
C_Timer = {
    After = function() end,
    NewTimer = function() return { Cancel = function() end } end,
}

local toolbars = {}
FenUI = {
    GetColor = function() return 1, 1, 1, 1 end,
    GetColorRGB = function() return 1, 1, 1 end,
    GetFont = function(_, token) return token end,
    CreateToolbar = function(_, parent)
        local f = newFrame(parent)
        f.imageButtons = {}
        f.buttons = {}
        f.AddSpacer = function() end
        f.AddButton = function(self, cfg)
            table.insert(self.buttons, cfg)
            return newFrame(self)
        end
        f.AddImageButton = function(self, cfg)
            table.insert(self.imageButtons, cfg)
            return newFrame(self)
        end
        table.insert(toolbars, f)
        return f
    end,
    CreateButton = function(_, parent, cfg)
        local f = newFrame(parent)
        f.config = cfg
        return f
    end,
    CreateImageButton = function(_, parent, cfg)
        local f = newFrame(parent)
        f.config = cfg
        return f
    end,
    CreateInput = function(_, parent)
        local f = newFrame(parent)
        f.editBox = newFrame(f)
        f.SetText = function(self, text)
            self.text = text
            self.editBox.text = text
        end
        f.GetText = function(self)
            return self.text
        end
        return f
    end,
    CreateDropdown = function(_, parent, cfg)
        local f = newFrame(parent)
        f.config = cfg
        f.SetItems = function(self, items) self.items = items end
        return f
    end,
    CreateMultiLineEditBox = function(_, parent)
        local f = newFrame(parent)
        f.editBox = newFrame(f)
        return f
    end,
    CreateTree = function(_, parent, cfg)
        local f = newFrame(parent)
        f.config = cfg
        f.SetData = function(self, data) self.data = data end
        return f
    end,
    CreateVirtualList = function(_, parent, cfg)
        local f = newFrame(parent)
        f.config = cfg
        f.SetItems = function(self, items) self.items = items end
        f.Select = function(self, key) self.selected = key end
        return f
    end,
    CreateRoundedBox = function()
        return {
            SetFillColor = function() end,
            SetBorderColor = function() end,
        }
    end,
}

---------------------------------------------------------------------------
-- Addon & library stubs
---------------------------------------------------------------------------
local exports = {}
local prints = {}
local Mechanic = {
    frame = { moduleContent = newFrame() },
    db = { profile = { includeEnvHeader = false } },
    Print = function(_, msg) table.insert(prints, msg) end,
    GetEnvironmentHeader = function() return "ENV" end,
    SyncAllAddonData = function() end,
    Utils = {
        Colors = {
            Status = {
                not_run = "|cff888888",
                pass = "|cff00ff00",
                fail = "|cffff0000",
                pending = "|cffffaa00",
                warn = "|cffffaa00",
                default = "|cffffffff",
            },
        },
        GetOrCreateWidget = function(_, parent, key, creator)
            if parent[key] then return parent[key] end
            parent[key] = creator(parent)
            return parent[key]
        end,
        SafeCall = function(_, func, ...)
            local results = { pcall(func, ...) }
            local ok = table.remove(results, 1)
            return ok, results
        end,
        CountSecrets = function() return 0 end,
        FormatValue = function(_, value) return tostring(value) end,
        ShowExportDialog = function(_, title, text)
            table.insert(exports, { title = title, text = text })
        end,
        ShowHelpDialog = function() end,
    },
}

local registry = {}
local MechanicLib = {
    GetRegistered = function() return registry end,
    HasCapability = function(_, name, cap) return registry[name] ~= nil and registry[name][cap] ~= nil end,
    GetCapability = function(_, name, cap) return registry[name] and registry[name][cap] end,
}

local locale = setmetatable({}, { __index = function(_, key) return key end })
LibStub = function(name)
    if name == "AceAddon-3.0" then return { GetAddon = function() return Mechanic end } end
    if name == "AceLocale-3.0" then return { GetLocale = function() return locale end } end
    if name == "MechanicLib-1.0" then return MechanicLib end
end

local ns = {
    APIDefinitions = {},
    APICategoryLookup = {},
    APIImpactLookup = {},
    BuildNamespaceCategories = function() end,
    SplitNavLayout = {
        Create = function(_, parent, cfg)
            local f = newFrame(parent)
            local contentFrames = {}
            f.items = cfg.items or {}
            f.SetItems = function(self, items) self.items = items end
            f.GetSelectedKey = function(self) return self.selectedKey end
            f.Select = function(self, key)
                self.selectedKey = key
                if cfg.onSelect then cfg.onSelect(key) end
            end
            f.GetContentFrame = function(_, key)
                contentFrames[key] = contentFrames[key] or newFrame()
                return contentFrames[key]
            end
            return f
        end,
    },
}

local function loadAddonFile(path)
    local chunk = assert(loadfile(path))
    return chunk("Mechanic", ns)
end

---------------------------------------------------------------------------
-- Bug 13: Tools tab Export button invokes ToolsModule:Export (not Mechanic:Export)
---------------------------------------------------------------------------
loadAddonFile("Mechanic/UI/Tools.lua")
registry.SampleTools = {
    tools = {
        createPanel = function() end,
    },
}
assert(Mechanic.Export == nil, "Mechanic addon object has no Export method")
Mechanic:InitializeTools()
local toolsToolbar = toolbars[#toolbars]
assert(toolsToolbar and #toolsToolbar.imageButtons >= 1, "Tools toolbar created image buttons")

local exportBtnCfg = nil
for _, cfg in ipairs(toolsToolbar.imageButtons) do
    if cfg.texture and cfg.texture:find("icon-export", 1, true) then
        exportBtnCfg = cfg
        break
    end
end
assert(exportBtnCfg and type(exportBtnCfg.onClick) == "function", "Tools export button must exist")
exportBtnCfg.onClick()
assert(#exports == 1, "Tools export button must invoke ToolsModule:Export")
assert(exports[1].title:find("Tools", 1, true), "Tools export dialog title")
assert(exports[1].text:find("SampleTools", 1, true), "Tools export lists registered tool providers")

---------------------------------------------------------------------------
-- Bug 14: TestsModule:UpdateDetailsPanel & GetCopyText survive nil/boolean/secret values
---------------------------------------------------------------------------
loadAddonFile("Mechanic/UI/Tests.lua")
local Tests = Mechanic.Tests
registry = {
    ThirdParty = {
        tests = {
            getCategories = function() return { "Edge" } end,
            getAll = function()
                return {
                    { id = "bare_test", category = "Edge" },
                }
            end,
            getResult = function()
                return {
                    passed = false,
                    duration = 0.05,
                    message = false,
                    details = {
                        { label = nil, value = nil, status = nil },
                        { label = "Flag", value = false, status = "fail" },
                        { label = "Ok", value = true, status = "pass" },
                        { label = "Secret", value = SECRET, status = SECRET },
                    },
                    logs = { false, 123, SECRET },
                }
            end,
        },
    },
}

Mechanic:InitializeTests()

-- Missing name/category/description + boolean/nil/secret details & logs must not throw in Lua 5.1
Tests:UpdateDetailsPanel(
    { id = "bare_test" },
    {
        passed = true,
        duration = 0.125,
        message = false,
        details = {
            { label = nil, value = nil, status = nil },
            { label = "Flag", value = false, status = "fail" },
            { label = "Ok", value = true, status = "pass" },
            { label = "Secret", value = SECRET, status = SECRET },
        },
        logs = { false, 123, SECRET },
    }
)
assert(Tests.nameLabel.text:find("bare_test", 1, true), "missing testDef.name falls back to id")
assert(Tests.categoryLabel.text:find("Category:", 1, true), "missing testDef.category formats safely")
assert(Tests.detailsBox.text:find("Message: false", 1, true), "boolean message formats safely")
assert(Tests.detailsBox.text:find("Flag:", 1, true) and Tests.detailsBox.text:find("false", 1, true), "boolean false detail renders")
assert(Tests.detailsBox.text:find("Ok:", 1, true) and Tests.detailsBox.text:find("true", 1, true), "boolean true detail renders")
assert(Tests.detailsBox.text:find("nil", 1, true), "nil detail value renders as nil")
assert(Tests.detailsBox.text:find("  false", 1, true) and Tests.detailsBox.text:find("  123", 1, true), "non-string logs render safely")
assert(Tests.detailsBox.text:find("[secret]", 1, true), "secret detail/log renders as [secret]")

-- Completely empty testDef and secret duration/message also survive
Tests:UpdateDetailsPanel({}, { passed = false, duration = SECRET, message = SECRET })
assert(Tests.durationLabel.text == "", "secret duration clears durationLabel safely")
assert(Tests.detailsBox.text:find("[secret]", 1, true), "secret message renders as [secret]")

-- Export preserves boolean false (does not coerce false to "nil") and handles secret values
local testReport = Tests:GetCopyText(false)
assert(testReport:find("Flag: false", 1, true), "GetCopyText must preserve boolean false detail values")
assert(testReport:find("Detail: nil", 1, true), "GetCopyText formats nil detail label/value")
assert(testReport:find("Secret: [secret]", 1, true), "GetCopyText formats secret detail values")

---------------------------------------------------------------------------
-- Bug 15 & Bug 16a: API Test Bench
---------------------------------------------------------------------------
loadAddonFile("Mechanic/UI/API.lua")
loadAddonFile("Mechanic/UI/APIResults.lua")
local API = Mechanic.API

-- Bug 15a: Positional nil arguments are preserved in RunAPISilent, ExecuteAPITest, and RunAPI
local capturedCount, capturedArgs
local function recordArgs(...)
    capturedCount = select("#", ...)
    capturedArgs = {}
    for i = 1, capturedCount do
        capturedArgs[i] = select(i, ...)
    end
    return "ok"
end

local silentDef = {
    key = "TestNS.PositionalSilent",
    name = "PositionalSilent",
    func = recordArgs,
    params = {
        { name = "first", type = "string", default = nil },
        { name = "second", type = "number", default = 42 },
        { name = "third", type = "bool", default = false },
        { name = "fourth", type = "string", default = "tail" },
    },
    returns = { { name = "res", type = "string" } },
    midnightImpact = "NORMAL",
}
assert(API:RunAPISilent(silentDef) == true)
assert(capturedCount == 4, "RunAPISilent must pass all 4 positional args, got " .. tostring(capturedCount))
assert(capturedArgs[1] == nil and capturedArgs[2] == 42 and capturedArgs[3] == false and capturedArgs[4] == "tail",
    "RunAPISilent must preserve arguments after a nil parameter")

local execDef = {
    key = "TestNS.PositionalExec",
    name = "PositionalExec",
    func = recordArgs,
    params = {
        { name = "optNum", type = "number", default = "" },
        { name = "label", type = "string", default = "hello" },
        { name = "enable", type = "bool", default = false },
    },
    returns = { { name = "res", type = "string" } },
    midnightImpact = "NORMAL",
}
local execResult = API:ExecuteAPITest(execDef, {})
assert(execResult.success == true)
assert(capturedCount == 3, "ExecuteAPITest must pass all 3 positional args, got " .. tostring(capturedCount))
assert(capturedArgs[1] == nil and capturedArgs[2] == "hello" and capturedArgs[3] == false,
    "ExecuteAPITest must preserve arguments after nil and preserve false default")

-- Override true default with explicit false in ExecuteAPITest
local boolOverrideDef = {
    key = "TestNS.BoolOverride",
    name = "BoolOverride",
    func = recordArgs,
    params = {
        { name = "onlyKnown", type = "bool", default = true },
    },
    returns = {},
    midnightImpact = "NORMAL",
}
assert(API:ExecuteAPITest(boolOverrideDef, { onlyKnown = false }).success == true)
assert(capturedCount == 1 and capturedArgs[1] == false, "ExecuteAPITest must accept explicit false override")

-- Bug 15b: Boolean false default displays "false" (not "") in CreateParamInput and passes false in RunAPI
local panelFrame = newFrame()
API.detailFrame = panelFrame
API.selectedAPI = execDef.key
API:BuildAPIPanel(panelFrame, execDef)
assert(API.paramInputs.enable:GetText() == "false",
    "boolean false default must populate input as 'false', got '" .. tostring(API.paramInputs.enable:GetText()) .. "'")
assert(API.paramInputs.label:GetText() == "hello")

API:RunAPI(execDef)
assert(capturedCount == 3 and capturedArgs[1] == nil and capturedArgs[2] == "hello" and capturedArgs[3] == false,
    "RunAPI must preserve positional nil and boolean false from UI inputs")

-- Even when the user clears the input box, default=false falls back to boolean false
API.paramInputs.enable:SetText("")
API:RunAPI(execDef)
assert(capturedCount == 3 and capturedArgs[3] == false,
    "cleared input with default=false must pass boolean false")

-- Bug 15c: NORMAL impact explanation is displayed in BuildAPIPanel
assert(panelFrame.impactExplainLabel and panelFrame.impactExplainLabel.shown == true,
    "NORMAL impact API must display its Midnight impact explanation")
assert(panelFrame.impactExplainLabel.text:find("No significant changes expected", 1, true),
    "NORMAL impact explanation text must match")

API:BuildAPIPanel(panelFrame, {
    key = "TestNS.SafeImpact",
    name = "SafeImpact",
    midnightImpact = "SAFE",
    params = {},
    returns = {},
})
assert(panelFrame.impactExplainLabel.shown == true and panelFrame.impactExplainLabel.text:find("No significant changes expected", 1, true),
    "SAFE impact explanation remains supported")

API:BuildAPIPanel(panelFrame, {
    key = "TestNS.UnknownImpact",
    name = "UnknownImpact",
    midnightImpact = "UNKNOWN_CUSTOM",
    params = {},
    returns = {},
})
assert(panelFrame.impactExplainLabel.shown == false, "unknown impact hides explanation label")

-- Bug 16a: SerializeForSV must guard secret table keys (never compare, stringify, or store secret keys)
local secretKeyTable = {
    plain = "ok",
    secretVal = SECRET,
    [SECRET] = "val_under_secret_key",
    [SECRET2] = SECRET,
}
local serialized = API.SerializeForSV(secretKeyTable)
assert(type(serialized) == "table", "SerializeForSV returns a serialized table")
assert(serialized.plain == "ok" and serialized.secretVal == "<secret>")
local safeKeyCount = 0
local sawPlainUnderSecret, sawSecretUnderSecret = false, false
for k, v in pairs(serialized) do
    assert(not issecretvalue(k), "serialized table must never contain secret keys")
    assert(type(k) == "string" or type(k) == "number", "serialized table keys must be plain strings or numbers")
    if k:find("secret", 1, true) and k ~= "secretVal" then
        safeKeyCount = safeKeyCount + 1
        if v == "val_under_secret_key" then sawPlainUnderSecret = true end
        if v == "<secret>" then sawSecretUnderSecret = true end
    end
end
assert(safeKeyCount == 2 and sawPlainUnderSecret and sawSecretUnderSecret,
    "both secret-keyed entries must be serialized under safe string keys")

-- Exercise the UI result lifecycle independently of the queue acknowledgement.
do
    local profile = Mechanic.db.profile
    profile.apiTests = {}
    profile.apiTestQueueLastId = "api-completed"
    local previousBuildInfo = GetBuildInfo
    GetBuildInfo = function() return "offline" end
    API:SaveNotes("C_Test.GetValue", "keep this note")
    API:SaveAPIResult("C_Test.GetValue", {
        timestamp = 1, duration = 2, success = true, results = { false, SECRET }, params = { false },
    })
    local report = API:GetAPIResults()
    assert(report.testedAPIs == 1 and report.summary.pass == 1)
    local row = report.tests["C_Test.GetValue"]
    assert(row.namespace == "C_Test" and row.results[1] == false and row.results[2] == "<secret>")
    assert(row.params[1] == false)
    API:ClearAPIResults()
    assert(API:GetAPIResults().testedAPIs == 0)
    assert(profile.apiNotes["C_Test.GetValue"] == "keep this note")
    assert(profile.apiTestQueueLastId == "api-completed")
    GetBuildInfo = previousBuildInfo
end


---------------------------------------------------------------------------
-- Case-sensitive assets\Icons\ paths across Mechanic/UI/*.lua
---------------------------------------------------------------------------
do
    local toc = assert(io.open("Mechanic/Mechanic.toc", "r"), "must open Mechanic/Mechanic.toc")
    local uiFilesChecked = 0
    local lowercaseAssetsCount = 0
    for line in toc:lines() do
        local rel = line:match("^%s*(UI[\\/].+%.lua)%s*$")
        if rel then
            local path = "Mechanic/" .. rel:gsub("\\", "/")
            local fh = assert(io.open(path, "r"), "must open " .. path)
            local content = fh:read("*a")
            fh:close()
            uiFilesChecked = uiFilesChecked + 1
            assert(
                not content:find("AddOns\\Mechanic\\Assets\\", 1, true),
                path .. " must use lowercase assets\\ path, not Assets\\"
            )
            if content:find("AddOns\\Mechanic\\assets\\", 1, true) then
                lowercaseAssetsCount = lowercaseAssetsCount + 1
            end
        end
    end
    toc:close()
    assert(uiFilesChecked >= 11, "expected at least 11 UI Lua files checked, got " .. tostring(uiFilesChecked))
    assert(lowercaseAssetsCount >= 11, "expected lowercase assets\\ paths in UI modules, got " .. tostring(lowercaseAssetsCount))
end

---------------------------------------------------------------------------
-- Mechanic:OnEnable() populates self watch frames after CreateMainFrame()
---------------------------------------------------------------------------
do
    local savedGlobalMechanic = _G.Mechanic
    local savedMechanicNS = _G.MechanicNS
    local savedLibStub = LibStub
    local savedCAddOns = C_AddOns

    _G.Mechanic = nil
    _G.MechanicNS = nil
    C_AddOns = { GetAddOnMetadata = function() return "1.3.7" end }

    local coreAddon = nil
    local watchList = {}
    local watchAddCalls = 0
    local selfRegisteredBeforeMainFrame = false
    local registeredAddons = {}
    local mockMechanicLib = {
        Register = function(_, name, caps)
            registeredAddons[name] = caps
            if _G.Mechanic and _G.Mechanic.OnAddonRegistered then
                _G.Mechanic:OnAddonRegistered(name, caps)
            end
        end,
        AddToWatchList = function(_, frameOrPath, label, options)
            watchAddCalls = watchAddCalls + 1
            watchList[tostring(frameOrPath)] = {
                target = frameOrPath,
                label = label,
                source = options and options.source or "Manual",
                property = options and options.property or nil,
            }
        end,
        GetWatchList = function()
            return watchList
        end,
        GetRegistered = function()
            return registeredAddons
        end,
    }

    LibStub = function(name)
        if name == "AceAddon-3.0" then
            return {
                NewAddon = function(_, addonName)
                    coreAddon = {
                        name = addonName,
                        RegisterEvent = function() end,
                        Print = function() end,
                    }
                    return coreAddon
                end,
                GetAddon = function()
                    return coreAddon
                end,
            }
        end
        if name == "AceLocale-3.0" then
            return { GetLocale = function() return locale end }
        end
        if name == "MechanicLib-1.0" then
            return mockMechanicLib
        end
    end

    local coreChunk = assert(loadfile("Mechanic/Core.lua"))
    local coreNS = { Utils = Mechanic.Utils }
    coreChunk("Mechanic", coreNS)
    assert(loadfile("Mechanic/Queues.lua"))("Mechanic", coreNS)
    assert(coreAddon ~= nil and _G.Mechanic == coreAddon, "Core.lua must register main Mechanic addon")

    coreAddon.db = { profile = { registerSelf = true, hiddenAddons = {} } }
    coreAddon.UpdateStatusBar = function() end
    coreAddon.OnLog = function() end
    coreAddon.OnWatchListChanged = function() end
    coreAddon.CreateMainFrame = function(self)
        selfRegisteredBeforeMainFrame = (registeredAddons["!Mechanic"] ~= nil)
        assert(watchAddCalls == 0, "RegisterSelf ran before CreateMainFrame so no watch frames exist yet")
        local mainFrame = newFrame()
        mainFrame.tabs = newFrame(mainFrame)
        mainFrame.moduleContent = newFrame(mainFrame)
        mainFrame.statusBar = newFrame(mainFrame)
        self.frame = mainFrame
    end

    coreAddon:OnEnable()
    assert(selfRegisteredBeforeMainFrame == true, "RegisterSelf must still run before CreateMainFrame")
    assert(watchAddCalls == 4, "OnEnable must populate Mechanic's 4 main watch frames, got " .. tostring(watchAddCalls))

    local mainEntry = watchList[tostring(coreAddon.frame)]
    local tabsEntry = watchList[tostring(coreAddon.frame.tabs)]
    local contentEntry = watchList[tostring(coreAddon.frame.moduleContent)]
    local statusEntry = watchList[tostring(coreAddon.frame.statusBar)]
    assert(mainEntry and mainEntry.label == "Main Window" and mainEntry.source == "!Mechanic" and mainEntry.property == "Visibility")
    assert(tabsEntry and tabsEntry.label == "Tabs" and tabsEntry.source == "!Mechanic" and tabsEntry.property == "Selected")
    assert(contentEntry and contentEntry.label == "Content Area" and contentEntry.source == "!Mechanic")
    assert(statusEntry and statusEntry.label == "Status Bar" and statusEntry.source == "!Mechanic")

    -- Calling PopulateSelfWatchFrames again must not duplicate or re-add watched frames
    coreAddon:PopulateSelfWatchFrames()
    assert(watchAddCalls == 4, "PopulateSelfWatchFrames must be idempotent, got " .. tostring(watchAddCalls))

    -- When registerSelf is disabled, OnEnable must not populate self watch frames
    watchList = {}
    watchAddCalls = 0
    registeredAddons = {}
    coreAddon.frame = nil
    coreAddon.db.profile.registerSelf = false
    coreAddon:OnEnable()
    assert(watchAddCalls == 0 and registeredAddons["!Mechanic"] == nil, "registerSelf=false skips self watch frames")

    _G.Mechanic = savedGlobalMechanic
    _G.MechanicNS = savedMechanicNS
    LibStub = savedLibStub
    C_AddOns = savedCAddOns
end

---------------------------------------------------------------------------
-- AceEvent-3.0 r9 refresh in Mechanic/Libs
---------------------------------------------------------------------------
strmatch = string.match
securecallfunction = function(fn, ...) return fn(...) end
local aceTimers = {}
C_Timer = { After = function(_, fn) table.insert(aceTimers, fn) end }
local origCreateFrame = CreateFrame
CreateFrame = function()
    local frame = { registered = {} }
    function frame:RegisterEvent(event) self.registered[event] = true end
    function frame:UnregisterEvent(event) self.registered[event] = nil end
    function frame:UnregisterAllEvents() self.registered = {} end
    function frame:SetScript(event, fn) self[event] = fn end
    return frame
end
LibStub = nil
dofile("Mechanic/Libs/LibStub/LibStub.lua")
dofile("Mechanic/Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua")
dofile("Mechanic/Libs/AceEvent-3.0/AceEvent-3.0.lua")
local aceEvent, aceMinor = LibStub:GetLibrary("AceEvent-3.0")
assert(aceMinor >= 9, "Mechanic/Libs AceEvent-3.0 must be r9+, got " .. tostring(aceMinor))
local consumer, fired = {}, 0
aceEvent:Embed(consumer)
consumer:RegisterEvent("PLAYER_LOGIN", function() fired = fired + 1 end)
assert(#aceTimers == 1, "AceEvent r9 defers event registration via C_Timer.After")
aceTimers[1]()
assert(aceEvent.frameClean == true and aceEvent.frame.registered.PLAYER_LOGIN, "AceEvent r9 registers on clean frame")
aceEvent.frame.OnEvent(aceEvent.frame, "PLAYER_LOGIN")
assert(fired == 1, "AceEvent r9 dispatches registered event")
CreateFrame = origCreateFrame

print("ui regressions passed")
