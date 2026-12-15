-- Run from the repository root: lua tests/addon_regressions.lua
-- Offline contract/lifecycle checks; no WoW client or vendor changes required.
local function noop() end
local function newFrame()
    return setmetatable({ shown = true, scripts = {} }, { __index = function(_, key)
        if key == "HookScript" or key == "SetScript" then
            return function(self, event, fn) self.scripts[event] = fn end
        elseif key == "CreateTexture" or key == "CreateFontString" then
            -- Real regions support method calls; return a mock region, not nil
            return function() return newFrame() end
        elseif key == "IsShown" then
            return function(self) return self.shown end
        elseif key == "Hide" or key == "Show" then
            return function(self)
                self.shown = key == "Show"
                local fn = self.scripts[self.shown and "OnShow" or "OnHide"]
                if fn then fn(self) end
            end
        end
        return noop
    end })
end

CreateFrame = newFrame
C_AddOns = { GetAddOnMetadata = function() return "test" end }
date = function() return "2026-09-05 12:00:00" end
local bootstrapNS = {}
assert(loadfile("!Mechanic/Bootstrap.lua"))("!Mechanic", bootstrapNS)
bootstrapNS.rawDB = {}
MECHANIC_LUA_QUEUE = {
    { label = "duplicate", code = "1 + 2" },
    { label = "duplicate", code = "local t = {}; t.self = t; return t" },
    { label = "bad_compile", code = "local =" },
    { label = "bad_runtime", code = "error('expected')" },
    { label = "empty", code = "" },
    { label = "invalid" },
    { label = "function", code = "function() end" },
}
Mechanic:ProcessLuaEvalQueue()
local saved = bootstrapNS.rawDB.luaEvalResults
assert(MECHANIC_LUA_QUEUE == nil, "queue must be consumed")
assert(saved.lastRun == date() and #saved.results == 7, "desktop result envelope/order")
assert(saved.results[1].result == "3" and saved.results[1].success)
assert(saved.results[2].success and saved.results[2].resultType == "table")
assert(type(saved.results[2].result) == "string", "cyclic tables must not enter SavedVariables")
for i = 3, 6 do assert(saved.results[i].success == false and saved.results[i].error) end
assert(saved.results[7].success and type(saved.results[7].result) == "string")

local addon = { db = { profile = {
    autoRefresh = false, refreshInterval = 1, activeTab = "perf",
    position = { point = "CENTER", x = 0, y = 0 }, size = { width = 1000, height = 650 },
} } }
local locale = setmetatable({}, { __index = function(_, key) return key end })
LibStub = function(name)
    if name == "AceAddon-3.0" then return { GetAddon = function() return addon end } end
    if name == "AceLocale-3.0" then return { GetLocale = function() return locale end } end
end
StaticPopupDialogs = {}
local created, cancelled = 0, 0
C_Timer = { NewTicker = function()
    created = created + 1
    return { Cancel = function() cancelled = cancelled + 1 end }
end }
assert(loadfile("Mechanic/UI/Performance.lua"))("Mechanic", {})
local perf = addon.Perf
-- Sorting must preserve every row and order ties consistently in either direction.
local originalColumn, originalDesc = perf.sortColumn, perf.sortDesc
for _, column in ipairs({ "name", "memory", "memoryPercent", "cpu", "cpuPercent" }) do
    for _, descending in ipairs({ true, false }) do
        for _, count in ipairs({ 0, 1, 2, 64 }) do
            for _, pattern in ipairs({ "ascending", "descending", "mixed", "equal" }) do
                local rows, remaining = {}, {}
                for i = 1, count do
                    local value = i
                    if pattern == "descending" then value = count - i end
                    if pattern == "mixed" then value = (i * 17) % 23 end
                    if pattern == "equal" then value = 7 end
                    local row = { [column] = column == "name" and string.format("Addon%03d", value) or value }
                    rows[i], remaining[row] = row, true
                end
                perf.sortColumn, perf.sortDesc = column, descending
                perf:SortAddonData(rows)
                assert(#rows == count, "sort must preserve row count")
                for i, row in ipairs(rows) do
                    assert(remaining[row], "sort must preserve each row exactly once")
                    remaining[row] = nil
                    if i > 1 then
                        local previous, current = rows[i - 1][column], row[column]
                        if descending then
                            assert(previous >= current, "descending " .. column .. " sort: " .. pattern)
                        else
                            assert(previous <= current, "ascending " .. column .. " sort: " .. pattern)
                        end
                    end
                end
                assert(next(remaining) == nil, "sort must not lose rows")
            end
        end
    end
end
perf.sortColumn, perf.sortDesc = originalColumn, originalDesc
perf.RefreshNavItems, perf.UpdateDisplay, perf.UpdateCPUButtonState = noop, noop, noop
perf.layout = { GetSelectedKey = function() return "general" end }
perf:OnShow()
assert(created == 0, "persisted auto-refresh=false must be respected")
perf:ToggleAutoRefresh()
assert(created == 1 and addon.db.profile.autoRefresh)
perf:OnHide()
assert(cancelled == 1 and not perf.visible and not perf.refreshTimer)
perf:OnShow()
assert(created == 2 and perf.visible, "reopening resumes enabled refresh")
perf:ToggleAutoRefresh()
perf:OnHide()
perf:OnShow()
assert(created == 2, "disabled refresh must remain disabled across tab visits")

FenUI = {
    CreatePanel = function() local f = newFrame(); f.safeZone = newFrame(); return f end,
    CreateStatusRow = function() local f = newFrame(); f.items = {}; return f end,
    CreateTabGroup = function() local f = newFrame(); f.hooks = {}; return f end,
    CreateImageButton = newFrame,
    CreateCheckbox = function()
        local f = newFrame()
        f.label, f.checkmark = newFrame(), newFrame()
        f.boxBg = false
        return f
    end,
    GetColorRGB = function() return 1, 1, 1 end,
    GetColor = function() return 1, 1, 1 end,
    GetFont = function(_, token) return token end,
    GetPixelSize = function() return 1 end,
}
assert(loadfile("Mechanic/UI/MainFrame.lua"))("Mechanic", {})
addon.GetStatusItems = function() return {} end
addon.UpdateErrorBadge = noop
addon.OnTabChanged = noop -- UI construction is separate from module lifecycle.
perf.frame = newFrame()
local shown, hidden = 0, 0
local onShow, onHide = perf.OnShow, perf.OnHide
perf.OnShow = function(self) shown = shown + 1; onShow(self) end
perf.OnHide = function(self) hidden = hidden + 1; onHide(self) end
addon:CreateMainFrame()
addon.db.profile.autoRefresh = true
perf:OnShow()
addon.frame:Hide()
assert(hidden == 1 and not perf.refreshTimer and not perf.visible, "close must stop selected module")
addon.frame:Show()
assert(shown == 2 and perf.refreshTimer and perf.visible, "reopen must resume selected module")
perf.frame:Hide()
addon.frame:Hide()
assert(hidden == 1, "hidden tabs must not receive parent lifecycle callbacks")

-- Bootstrap identity gate, PLAYER_LOGIN timing, and queueId deduplication.
local function loadBootstrap(target, queueId, existingDB)
    local bootFrame, events = newFrame(), {}
    rawset(bootFrame, "RegisterEvent", function(_, event) events[#events + 1] = event end)
    CreateFrame = function() return bootFrame end
    MechanicDB, MECHANIC_DIAGNOSTIC_TARGET = existingDB, target
    MECHANIC_LUA_TARGET = nil
    MECHANIC_LUA_QUEUE_ID = queueId
    UnitName = function() return "Player" end
    GetRealmName = function() return "Realm" end
    USER_ADDON_LOADED = nil
    MECHANIC_LUA_QUEUE = {
        { label = "probe", code = "USER_ADDON_LOADED and (1 + 1) or 'too_early'" },
        { label = "stmt", code = "TEST_SIDE_EFFECT = (TEST_SIDE_EFFECT or 0) + 1" },
    }
    local ns = {}
    assert(loadfile("!Mechanic/Bootstrap.lua"))("!Mechanic", ns)
    assert(#events == 2 and events[1] == "ADDON_LOADED" and events[2] == "PLAYER_LOGIN",
        "bootstrap must register ADDON_LOADED and PLAYER_LOGIN only")
    local beforeEffect = TEST_SIDE_EFFECT
    bootFrame.scripts.OnEvent(bootFrame, "ADDON_LOADED", "!Mechanic")
    assert(TEST_SIDE_EFFECT == beforeEffect, "Lua queue must not execute before user addons load")
    if existingDB == nil then
        assert(ns.rawDB.luaEvalResults.results == nil, "fresh DB must not have Lua results before PLAYER_LOGIN")
    end
    -- Simulate user addons loading between !Mechanic ADDON_LOADED and PLAYER_LOGIN
    USER_ADDON_LOADED = true
    bootFrame.scripts.OnEvent(bootFrame, "PLAYER_LOGIN")
    return ns
end
local function ran(ns) return ns.rawDB.luaEvalResults.results ~= nil end
TEST_SIDE_EFFECT = 0
local noTargetNS = loadBootstrap(nil, "lua-id-1")
assert(ran(noTargetNS), "no target runs the queue on PLAYER_LOGIN")
assert(noTargetNS.rawDB.luaEvalResults.results[1].result == "2", "Lua queue sees user addons loaded before PLAYER_LOGIN")
assert(noTargetNS.rawDB.luaEvalResults.results[2].success and TEST_SIDE_EFFECT == 1, "plain statement executes")
assert(noTargetNS.rawDB.luaEvalResults.queueId == "lua-id-1", "queueId recorded on results")
-- Simulate a second /reload with the same queueId: must not re-run
local secondReloadNS = loadBootstrap(nil, "lua-id-1", MechanicDB)
assert(TEST_SIDE_EFFECT == 1, "already-processed queueId must not re-run on reload")
assert(secondReloadNS.rawDB.luaEvalResults.queueId == "lua-id-1")
-- Keep the Lua section on disk while the API section turns over.
for i = 1, 55 do
    secondReloadNS.MarkQueueProcessed(secondReloadNS.rawDB, "api-" .. i, "2026-09-06 12:00:00")
end
assert(secondReloadNS.rawDB.processedQueueIds["lua-id-1"] == nil, "test must evict the Lua ID")
loadBootstrap(nil, "lua-id-1", MechanicDB)
assert(TEST_SIDE_EFFECT == 1, "the last Lua acknowledgement must survive API history churn")
-- New queueId executes once more
loadBootstrap(nil, "lua-id-2", MechanicDB)
assert(TEST_SIDE_EFFECT == 2, "new queueId executes normally")
assert(not ran(loadBootstrap("not a table")) and MECHANIC_LUA_QUEUE == nil, "non-table target fails closed")
assert(not ran(loadBootstrap({ character = "Other - Realm" })), "other character is rejected")
assert(ran(loadBootstrap({ character = "Player - Realm", profile = "Default" })), "matching target runs")
MECHANIC_DIAGNOSTIC_TARGET = nil
MECHANIC_LUA_QUEUE_ID = nil
USER_ADDON_LOADED = nil
TEST_SIDE_EFFECT = nil

-- Shared offline queue round-trip contract through !Mechanic/Bootstrap.lua.
do
    local runRoundTrip = assert(loadfile("tests/fixtures/queue_roundtrip_contract.lua"))()
    local savedDB, latestNS
    runRoundTrip("Bootstrap.lua", {
        run = function(opts)
            local bootFrame = newFrame()
            CreateFrame = function() return bootFrame end
            if opts.resetDB or not savedDB then
                savedDB = {
                    profileKeys = { ["Player - Realm"] = opts.profile or "Default" },
                    profiles = { [opts.profile or "Default"] = {} },
                }
            end
            MechanicDB = savedDB
            UnitName = function() return opts.character end
            GetRealmName = function() return opts.character and (opts.realm or "Realm") or nil end
            MECHANIC_LUA_QUEUE = opts.queue
            MECHANIC_LUA_QUEUE_ID = opts.queueId
            if opts.useDiagnosticTarget then
                MECHANIC_LUA_TARGET = nil
                MECHANIC_DIAGNOSTIC_TARGET = opts.target
            else
                MECHANIC_LUA_TARGET = opts.target
                MECHANIC_DIAGNOSTIC_TARGET = nil
            end
            local ns = {}
            assert(loadfile("!Mechanic/Bootstrap.lua"))("!Mechanic", ns)
            bootFrame.scripts.OnEvent(bootFrame, "ADDON_LOADED", "!Mechanic")
            bootFrame.scripts.OnEvent(bootFrame, "PLAYER_LOGIN")
            latestNS = ns
            return ns.rawDB
        end,
        markProcessed = function(db, queueId, timestamp)
            latestNS.MarkQueueProcessed(db, queueId, timestamp)
        end,
    })
    MECHANIC_DIAGNOSTIC_TARGET = nil
    MECHANIC_LUA_TARGET = nil
    MECHANIC_LUA_QUEUE = nil
    MECHANIC_LUA_QUEUE_ID = nil
    CreateFrame = newFrame
end

-- Bootstrap PLAYER_LOGIN recheck against active main-addon profile and API queue stashing.
do
    local bootFrame = newFrame()
    CreateFrame = function() return bootFrame end
    MechanicDB = {
        profileKeys = { ["Player - Realm"] = "Default" },
        profiles = { Default = {} },
    }
    UnitName = function() return "Player" end
    GetRealmName = function() return "Realm" end
    MECHANIC_LUA_QUEUE = { { label = "handoff", code = "9 + 1" } }
    MECHANIC_LUA_QUEUE_ID = "boot-handoff-1"
    MECHANIC_LUA_TARGET = { character = "Player - Realm", profile = "Default" }
    MECHANIC_API_QUEUE = { { api = "C_Test.Ping" } }
    MECHANIC_API_QUEUE_ID = "boot-api-1"
    MECHANIC_API_TARGET = { character = "Player - Realm", profile = "Default" }
    local ns = {}
    assert(loadfile("!Mechanic/Bootstrap.lua"))("!Mechanic", ns)
    bootFrame.scripts.OnEvent(bootFrame, "ADDON_LOADED", "!Mechanic")
    assert(ns.pendingAPIQueue and #ns.pendingAPIQueue == 1 and ns.pendingAPIQueueId == "boot-api-1",
        "bootstrap must stash matching API queue for main addon")
    assert(MECHANIC_API_QUEUE == nil and MECHANIC_API_QUEUE_ID == nil and MECHANIC_API_TARGET == nil,
        "bootstrap must consume API queue globals immediately")

    -- Simulate main addon loading and switching active profile before PLAYER_LOGIN.
    local mainProfile = {}
    local activeProfile = "Raid"
    _G.Mechanic = {
        isBootstrap = false,
        db = {
            profile = mainProfile,
            GetCurrentProfile = function() return activeProfile end,
        },
    }
    bootFrame.scripts.OnEvent(bootFrame, "PLAYER_LOGIN")
    assert(mainProfile.luaEvalResults == nil and ns.rawDB.luaEvalResults.results == nil,
        "profile switch before PLAYER_LOGIN must block stashed Lua queue")

    -- With matching active profile on main addon, results write into main.db.profile.
    activeProfile = "Default"
    MECHANIC_LUA_QUEUE = { { label = "handoff_ok", code = "9 + 1" } }
    MECHANIC_LUA_QUEUE_ID = "boot-handoff-2"
    MECHANIC_LUA_TARGET = { character = "Player - Realm", profile = "Default" }
    bootFrame.scripts.OnEvent(bootFrame, "PLAYER_LOGIN")
    assert(mainProfile.luaEvalResults and mainProfile.luaEvalResults.queueId == "boot-handoff-2"
        and mainProfile.luaEvalResults.results[1].result == "10",
        "bootstrap must write results to active main-addon profile when loaded")
    MECHANIC_LUA_TARGET = nil
    MECHANIC_API_TARGET = nil
    CreateFrame = newFrame
end

-- Utils: error-source detection, library listing, and the single reusable help dialog.
local libStubTable = setmetatable({ minors = {}, IterateLibraries = function() return next, {} end }, {
    __call = function(_, name)
        if name == "AceLocale-3.0" then return { GetLocale = function() return locale end } end
        if name == "MechanicLib-1.0" then return {}, 7 end
    end,
})
LibStub = libStubTable
local utilsNS = {}
local Utils = assert(loadfile("Mechanic/Utils.lua"))("Mechanic", utilsNS)
assert(Utils == utilsNS.Utils)
assert(Utils:DetectErrorSource("Interface/AddOns/Foo/Core.lua:12: boom") == "Foo")
assert(Utils:DetectErrorSource("...ce/AddOns/Foo_Bar/Core.lua:1: boom") == "Foo_Bar")
assert(Utils:DetectErrorSource("Foo\\Core.lua:3: boom") == "Foo")
assert(Utils:DetectErrorSource("no path here") == nil and Utils:DetectErrorSource(nil) == nil)
local libs = Utils:GetLoadedLibraries()
assert(libs[#libs].name == "MechanicLib" and libs[#libs].version == "r7", "MechanicLib version comes from LibStub")
local panels = 0
FenUI.CreateInfoPanel = function() panels = panels + 1; return newFrame() end
Utils:ShowHelpDialog("inspect")
Utils:ShowHelpDialog("console")
assert(panels == 1, "help dialog frame must be created once")
print("Addon regression checks passed")
