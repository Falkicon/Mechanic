-- Run from repo root: lua tests/overhead_regressions.lua
-- Main-addon target guards and passive owned-ticker snapshot; no live client.
local addon = {}
local registry = {}
local mechanicLib = {
    GetRegistered = function() return registry end,
    HasCapability = function() return false end,
    GetCapability = function() end,
    Categories = {PERF = "[Perf]"},
    Log = function() end,
}
local locale = setmetatable({}, {__index = function(_, key) return key end})
LibStub = function(name)
    if name == "AceAddon-3.0" then return {NewAddon = function() return addon end} end
    if name == "AceLocale-3.0" then return {GetLocale = function() return locale end} end
    if name == "MechanicLib-1.0" then return mechanicLib end
end
local function noop() end
CreateFrame = function()
    return { RegisterEvent = noop, UnregisterEvent = noop, SetScript = noop }
end
C_AddOns = {GetAddOnMetadata = function() return "test" end}
local pending = {}
local timers = 0
C_Timer = {
    After = function(_, callback) pending[#pending + 1] = callback end,
    NewTicker = function() timers = timers + 1; return {} end,
}
time = function() return 123 end
date = function() return "2026-09-05 12:00:00" end
GetTime = function() return 1 end
string.trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
debugprofilestop = function() return 5 end
UnitName = function() return "Player" end
GetRealmName = function() return "Realm" end
local bootstrapNS = {}
assert(loadfile("!Mechanic/Bootstrap.lua"))("!Mechanic", bootstrapNS)
local ns = {
    Utils = {FormatMemory = function(_, kb) return string.format("%.1f KB", kb) end},
    APIDefinitions = {KnownAPI = {}},
}
assert(loadfile("Mechanic/Core.lua"))("Mechanic", ns)
assert(loadfile("Mechanic/Queues.lua"))("Mechanic", ns)
addon.Print = function() end
local profile = "Chosen"
addon.db = {profile = {}, GetCurrentProfile = function() return profile end}
addon.perf = {blocks = {hubSync = 2.5}}
addon.Perf = {blocks = {uiRefresh = 1.5}, refreshTimer = {IsCancelled = function() return false end}}
addon.Inspect = {watchTicker = {IsCancelled = function() return true end}}
local snapshot = addon:GetDiagnosticOverheadSnapshot()
assert(snapshot.active_tickers == 1 and snapshot.perf_ticker_active and not snapshot.inspect_ticker_active)
assert(snapshot.hub_sync_ms == 2.5 and snapshot.ui_refresh_ms == 1.5 and snapshot.captured_at == 123)
addon.Inspect.watchTicker = {}
assert(addon:GetDiagnosticOverheadSnapshot().active_tickers == 2)
addon:SyncAllAddonData()
assert(addon.db.profile.diagnosticOverhead.active_tickers == 2)
addon:OnPlayerLogout()
assert(addon.db.profile.diagnosticOverhead.captured_at == 123)
assert(timers == 0 and #pending == 0, "overhead snapshot must not schedule work")

local executed = 0
addon.API = {ExecuteAPITest = function() executed = executed + 1; return {success = true} end}
MECHANIC_DIAGNOSTIC_TARGET = {character = "Other - Realm", profile = "Chosen"}
MECHANIC_API_QUEUE = {{api = "KnownAPI"}}
MECHANIC_LUA_QUEUE = {{code = "1 + 1"}}
addon:ProcessAPITestQueue()
addon:ProcessLuaEvalQueue()
assert(#pending == 0 and MECHANIC_API_QUEUE == nil and MECHANIC_LUA_QUEUE == nil)
MECHANIC_DIAGNOSTIC_TARGET = {character = "Player - Realm", profile = "Chosen"}
MECHANIC_API_QUEUE = {{api = "KnownAPI"}}
MECHANIC_LUA_QUEUE = {{code = "1 + 1"}}
addon:ProcessAPITestQueue()
addon:ProcessLuaEvalQueue()
assert(#pending == 2)
profile = "OtherProfile"
pending[1](); pending[2]()
assert(executed == 0 and addon.db.profile.luaEvalResults == nil, "profile switch must block delayed queues")
profile = "Chosen"
addon:ExecuteAPITestQueue({{api = "KnownAPI"}}, MECHANIC_DIAGNOSTIC_TARGET, "api-id-1")
assert(executed == 1)
-- Re-running the same API queueId on subsequent reload must be skipped
addon:ExecuteAPITestQueue({{api = "KnownAPI"}}, MECHANIC_DIAGNOSTIC_TARGET, "api-id-1")
assert(executed == 1, "processed API queueId must not re-execute")
for i = 1, 55 do
    addon:MarkQueueProcessed("lua-" .. i, "2026-09-06 12:00:00")
end
assert(addon.db.profile.processedQueueIds["api-id-1"] == nil, "test must evict the API ID")
addon:ExecuteAPITestQueue({{api = "KnownAPI"}}, MECHANIC_DIAGNOSTIC_TARGET, "api-id-1")
assert(executed == 1, "the last API acknowledgement must survive Lua history churn")
addon:ExecuteAPITestQueue({{api = "KnownAPI"}}, MECHANIC_DIAGNOSTIC_TARGET, "api-id-2")
assert(executed == 2 and addon.db.profile.apiTestQueueLastId == "api-id-2")
addon:ExecuteLuaEvalQueue({{code = "1 + 1"}}, MECHANIC_DIAGNOSTIC_TARGET, "lua-fallback")
addon.db.profile.processedQueueIds = {}
addon:ExecuteLuaEvalQueue({{code = "1 + 2"}}, MECHANIC_DIAGNOSTIC_TARGET, "lua-fallback")
assert(addon.db.profile.luaEvalResults.results[1].result == "2", "standalone Lua must also skip replay")
assert(not addon:DiagnosticTargetMatches(false), "false target must fail closed")
UnitName = function() return nil end
assert(not addon:DiagnosticTargetMatches(MECHANIC_DIAGNOSTIC_TARGET), "unknown identity must fail closed")

-- A third-party callback that throws must not abort the hub sync (or PLAYER_LOGOUT).
local sharedResult = {passed = true}
registry.Good = {
    version = "1.0",
    getDebugBuffer = function() local b = {} for i = 1, 60 do b[i] = "l" .. i end return b end,
    tests = {
        getAll = function() return {{id = "t1", name = "T One", category = "Cat"}} end,
        getResult = function() return sharedResult end,
    },
}
registry.Bad = {
    version = "2.0",
    getDebugBuffer = function() error("boom") end,
    tests = {getAll = function() error("tests boom") end, getResult = function() end},
    performance = {getSubMetrics = function() error("perf boom") end},
}
mechanicLib.HasCapability = function(_, name, capability) return name == "Bad" and capability == "performance" end
mechanicLib.GetCapability = function(_, name) return registry[name].performance end
addon.db.profile.addonData = {Stale = {version = "0"}, Bad = {logs = {"kept"}}}
addon.db.profile.healthLog = {}
addon:SyncAllAddonData()
local hub = addon.db.profile.addonData
assert(#hub.Good.logs == 50 and hub.Good.logs[1] == "l11", "debug buffers keep the last 50 lines")
assert(hub.Good.tests.t1.category == "Cat" and hub.Good.tests.t1.name == "T One")
assert(sharedResult.category == nil and sharedResult.name == nil, "registered addon result tables must not be mutated")
assert(hub.Stale == nil, "addons that are no longer registered are pruned")
assert(hub.Bad.logs[1] == "kept" and hub.Bad.version == "2.0", "failed callbacks keep previous data")
assert(#addon.db.profile.healthLog == 3, "each failing callback is recorded in the health log")
addon:OnPlayerLogout()
registry.Good, registry.Bad = nil, nil

-- Slash commands: unknown input lists only real commands; gc formats numbers, not strings.
local printed = {}
addon.Print = function(_, message) printed[#printed + 1] = message end
addon:SlashCommand("bogus")
assert(printed[1]:find("bogus", 1, true), "unknown command is echoed")
local help = printed[2]
assert(help and help:find("gc", 1, true) and not help:find("copy", 1, true), "help must not advertise unhandled commands")
printed = {}
addon:SlashCommand("gc")
assert(printed[1]:match("^GC: %-?%d+%.%d KB freed"), "gc output must be formatted from numbers")
assert(addon.ToggleMainFrame and addon.Toggle == nil)

-- Keybinding bodies may only call methods that exist on the addon.
local bindings = assert(io.open("Mechanic/Bindings.xml", "rb")):read("*a")
for method in bindings:gmatch("Mechanic:(%w+)%(") do
    assert(type(addon[method]) == "function", "Bindings.xml calls missing Mechanic:" .. method)
end

-- Settings.OpenToCategory needs the category id AceConfigDialog stores on the panel frame.
local opened
ns.Utils.OpenSettings = function(_, category) opened = category end
addon.optionsFrame = {name = 42}
addon:OpenSettings()
assert(opened == 42)
addon.optionsFrame = nil
addon:OpenSettings()
assert(opened == "!Mechanic")

-- Lua eval fallback executor must survive secret values, hostile __tostring, and plain statements.
MECHANIC_DIAGNOSTIC_TARGET = nil
SECRETVAL = "s3cret"
CORE_STMT_COUNT = 0
issecretvalue = function(value) return value == SECRETVAL end
addon.db.profile.luaEvalResults = nil
addon:ExecuteLuaEvalQueue({
    {label = "secret", code = "SECRETVAL"},
    {label = "hostile", code = "{setmetatable({}, {__tostring = function() error('no') end})}"},
    {label = "raised", code = "error(setmetatable({}, {__tostring = function() error('no') end}))"},
    {label = "stmt", code = "CORE_STMT_COUNT = CORE_STMT_COUNT + 1"},
}, nil, "core-lua-1")
local evalResults = addon.db.profile.luaEvalResults.results
assert(evalResults[1].success and evalResults[1].result == "[secret]")
assert(evalResults[2].success and evalResults[2].result == "{1=[unprintable]}")
assert(evalResults[3].success == false and evalResults[3].error == "Runtime error: [unprintable]")
assert(evalResults[4].success and CORE_STMT_COUNT == 1, "plain statement must compile and run")
assert(addon.db.profile.luaEvalResults.queueId == "core-lua-1")
addon:ExecuteLuaEvalQueue({{label = "stmt", code = "CORE_STMT_COUNT = CORE_STMT_COUNT + 1"}}, nil, "core-lua-1")
assert(CORE_STMT_COUNT == 1, "duplicate Lua queueId must not re-run")
CORE_STMT_COUNT = nil
issecretvalue = nil

-- Shared offline queue round-trip contract through Mechanic/Queues.lua.
do
    local runRoundTrip = assert(loadfile("tests/fixtures/queue_roundtrip_contract.lua"))()
    local prevUnitName, prevGetRealmName = UnitName, GetRealmName
    runRoundTrip("Queues.lua", {
        run = function(opts)
            if opts.resetDB then
                addon.db.profile = {}
            end
            profile = opts.profile or "Default"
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
            pending = {}
            addon:ProcessLuaEvalQueue()
            for _, callback in ipairs(pending) do
                callback()
            end
            return addon.db.profile
        end,
        markProcessed = function(_, queueId, timestamp)
            addon:MarkQueueProcessed(queueId, timestamp)
        end,
    })
    UnitName, GetRealmName = prevUnitName, prevGetRealmName
    MECHANIC_DIAGNOSTIC_TARGET = nil
    MECHANIC_LUA_TARGET = nil
    MECHANIC_LUA_QUEUE = nil
    MECHANIC_LUA_QUEUE_ID = nil
    pending = {}
end

-- Delayed recheck must also skip a queue marked processed while the timer was pending.
do
    local delayedExec = 0
    addon.API = {ExecuteAPITest = function() delayedExec = delayedExec + 1; return {success = true} end}
    addon.db.profile = {}
    profile = "Chosen"
    UnitName = function() return "Player" end
    GetRealmName = function() return "Realm" end
    MECHANIC_DIAGNOSTIC_TARGET = {character = "Player - Realm", profile = "Chosen"}
    MECHANIC_API_QUEUE = {{api = "KnownAPI"}}
    MECHANIC_API_QUEUE_ID = "api-delayed-recheck"
    MECHANIC_LUA_QUEUE = {{label = "delayed", code = "1 + 1"}}
    MECHANIC_LUA_QUEUE_ID = "lua-delayed-recheck"
    pending = {}
    addon:ProcessAPITestQueue()
    addon:ProcessLuaEvalQueue()
    assert(#pending == 2, "both queues must schedule delayed execution")
    addon:MarkQueueProcessed("api-delayed-recheck", date())
    addon:MarkQueueProcessed("lua-delayed-recheck", date())
    pending[1](); pending[2]()
    assert(delayedExec == 0 and addon.db.profile.luaEvalResults == nil,
        "delayed recheck must skip queues marked processed before timer fires")
    MECHANIC_DIAGNOSTIC_TARGET = nil
    pending = {}
end

-- Standalone fallback: OnInitialize runs ProcessLuaEvalQueue only when BootstrapMechanic is absent.
do
    local savedLibStub = LibStub
    local savedBootstrapNS = _G.MechanicNS
    local initDB
    LibStub = function(name)
        if name == "AceAddon-3.0" then return {NewAddon = function() return addon end} end
        if name == "AceLocale-3.0" then return {GetLocale = function() return locale end} end
        if name == "MechanicLib-1.0" then return mechanicLib end
        if name == "AceDB-3.0" then
            return {
                New = function()
                    initDB = {profile = {}, GetCurrentProfile = function() return "Default" end}
                    return initDB
                end,
            }
        end
    end
    local prevRegChat = addon.RegisterChatCommand
    addon.RegisterChatCommand = noop

    -- Standalone: _G.Mechanic is nil, shared helpers exist on _G.MechanicNS.
    _G.Mechanic = nil
    _G.MechanicNS = savedBootstrapNS
    assert(loadfile("Mechanic/Core.lua"))("Mechanic", ns)
    assert(loadfile("Mechanic/Queues.lua"))("Mechanic", ns)
    addon.SetupDataBroker = noop
    MECHANIC_LUA_QUEUE = {{label = "standalone", code = "6 * 7"}}
    MECHANIC_LUA_QUEUE_ID = "lua-standalone-init"
    MECHANIC_LUA_TARGET = {character = "Player - Realm", profile = "Default"}
    pending = {}
    addon:OnInitialize()
    assert(#pending == 1 and MECHANIC_LUA_QUEUE == nil, "standalone OnInitialize must schedule fallback Lua queue")
    pending[1]()
    assert(initDB.profile.luaEvalResults and initDB.profile.luaEvalResults.results[1].result == "42",
        "standalone fallback must evaluate through shared bootstrap executor")

    -- Normal load: BootstrapMechanic present, so OnInitialize must NOT steal Bootstrap's Lua queue.
    local bootNotified = false
    _G.Mechanic = {isBootstrap = true, OnMainAddonLoaded = function() bootNotified = true end}
    _G.MechanicNS = savedBootstrapNS
    assert(loadfile("Mechanic/Core.lua"))("Mechanic", ns)
    assert(loadfile("Mechanic/Queues.lua"))("Mechanic", ns)
    addon.SetupDataBroker = noop
    MECHANIC_LUA_QUEUE = {{label = "early", code = "1 + 1"}}
    MECHANIC_LUA_QUEUE_ID = "lua-bootstrap-owned"
    MECHANIC_LUA_TARGET = {character = "Player - Realm", profile = "Default"}
    pending = {}
    addon:OnInitialize()
    assert(bootNotified, "OnInitialize must notify bootstrap")
    assert(#pending == 0 and MECHANIC_LUA_QUEUE ~= nil,
        "main addon OnInitialize must leave Lua queue for bootstrap PLAYER_LOGIN")
    MECHANIC_LUA_QUEUE, MECHANIC_LUA_QUEUE_ID, MECHANIC_LUA_TARGET = nil, nil, nil

    -- Missing bootstrap namespace: fail closed on targeted checks and exit cleanly without throwing.
    _G.MechanicNS = nil
    assert(not addon:DiagnosticTargetMatches({character = "Player - Realm"}),
        "missing bootstrap namespace must fail closed for targeted requests")
    assert(not addon:DiagnosticTargetMatches(false),
        "missing bootstrap namespace must fail closed for malformed targets")
    assert(addon:DiagnosticTargetMatches(nil),
        "missing bootstrap namespace allows untargeted nil check")
    initDB.profile.luaEvalResults = nil
    addon:ExecuteLuaEvalQueue({{label = "no_boot", code = "1 + 1"}}, nil, "lua-no-boot")
    assert(initDB.profile.luaEvalResults == nil,
        "ExecuteLuaEvalQueue must exit cleanly when bootstrap helpers are absent")

    addon.RegisterChatCommand = prevRegChat
    _G.MechanicNS = savedBootstrapNS
    LibStub = savedLibStub
end

-- The deferred API queue moves from the bootstrap namespace to the main addon exactly once.
local deferred = {{api = "KnownAPI"}}
Mechanic = {}
MechanicNS = {pendingAPIQueue = deferred}
assert(loadfile("Mechanic/Core.lua"))("Mechanic", ns)
assert(loadfile("Mechanic/Queues.lua"))("Mechanic", ns)
assert(addon.pendingAPIQueue == deferred and MechanicNS.pendingAPIQueue == nil)
print("Overhead and main-addon queue guard regressions passed")
