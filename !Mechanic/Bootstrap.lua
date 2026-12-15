-- Bootstrap.lua
-- !Mechanic Bootstrap - Minimal early loader
--
-- This addon loads FIRST (via ! prefix) to provide:
-- 1. MechanicLib registration API for other addons
-- 2. Global Mechanic namespace
-- 3. CLI queue processing (lua.queue, api.queue)
-- 4. SavedVariables initialization
--
-- The main Mechanic addon loads later with all UI and features.

local ADDON_NAME, ns = ...

--------------------------------------------------------------------------------
-- Global Namespace (Available immediately for other addons)
--------------------------------------------------------------------------------

local Mechanic = {}
_G.Mechanic = Mechanic
_G.MechanicNS = ns  -- Shared namespace for main addon

-- Version from metadata
Mechanic.version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "unknown"
Mechanic.isBootstrap = true  -- Flag indicating main addon not yet loaded

-- Placeholder for main addon to populate
Mechanic.db = nil
Mechanic.API = nil
Mechanic.Console = nil

--------------------------------------------------------------------------------
-- SavedVariables Initialization
--------------------------------------------------------------------------------

-- Database defaults (minimal - main addon extends these)
local defaults = {
    profile = {
        -- Core settings preserved across sessions
        position = { point = "CENTER", x = 0, y = 0 },
        size = { width = 1000, height = 650 },
        activeTab = "inspect",
        
        -- Diagnostic Hub data (persisted for desktop sync)
        addonData = {},
        lastSync = 0,
        
        -- API/Lua queue results (written by in-game, read by desktop)
        apiTests = {},
        apiNotes = {},
        luaEvalResults = {},
        processedQueueIds = {},
        
        -- Console buffer for desktop
        consoleBuffer = {},
        consoleBufferMax = 100,
        
        -- Health log for agent auditing
        healthLog = {},
        
        -- Test results
        testResults = {},
    },
}

local MAX_PROCESSED_QUEUE_IDS = 50
local MAX_SERIALIZED_TABLE_ENTRIES = 10

--- tostring() that never throws on secret values or hostile __tostring metamethods.
local function describeValue(value)
    if issecretvalue and issecretvalue(value) then
        return "[secret]"
    end
    local ok, text = pcall(tostring, value)
    return ok and text or "[unprintable]"
end

--- Bounded SavedVariables-safe serialization for Lua eval return values.
--- Handles secret values, hostile __tostring, cyclic tables, and large tables in O(1).
local function serializeQueueValue(value)
    if issecretvalue and issecretvalue(value) then
        return "[secret]"
    end
    if type(value) ~= "table" then
        return describeValue(value)
    end
    local parts, count = {}, 0
    for key, entry in pairs(value) do
        count = count + 1
        if count > MAX_SERIALIZED_TABLE_ENTRIES then
            table.insert(parts, "...")
            break
        end
        table.insert(parts, describeValue(key) .. "=" .. describeValue(entry))
    end
    return "{" .. table.concat(parts, ", ") .. "}"
end

local function resolveIdentity()
    local name = UnitName and UnitName("player")
    local realm = GetRealmName and GetRealmName()
    return name and realm and (name .. " - " .. realm) or nil
end

local function targetMatches(target, character, profile)
    -- Queue files are shared by every account on this client. Never execute
    -- a character-bound request on another character or unknown identity.
    -- A malformed (non-table) target fails closed, matching the main addon.
    if target == nil then
        return true
    end
    if type(target) ~= "table" then
        return false
    end
    if target.character and target.character ~= character then
        return false
    end
    if target.profile and target.profile ~= profile then
        return false
    end
    return true
end

local function consumeGlobalQueue(kind)
    local queueKey = "MECHANIC_" .. kind .. "_QUEUE"
    local idKey = "MECHANIC_" .. kind .. "_QUEUE_ID"
    local targetKey = "MECHANIC_" .. kind .. "_TARGET"

    local queue = _G[queueKey]
    local queueId = _G[idKey]
    local target = _G[targetKey]
    if target == nil then
        target = _G.MECHANIC_DIAGNOSTIC_TARGET
    end

    -- Clear globals immediately so stale values are not re-read.
    _G[queueKey] = nil
    _G[idKey] = nil
    _G[targetKey] = nil

    return queue, queueId, target
end

local function isQueueProcessed(db, queueId)
    if type(queueId) ~= "string" or queueId == "" then
        return false
    end
    if type(db) ~= "table" then return false end
    -- One section can stay on disk while the other cycles through the entire history.
    return db.apiTestQueueLastId == queueId
        or (type(db.luaEvalResults) == "table" and db.luaEvalResults.queueId == queueId)
        or (type(db.processedQueueIds) == "table" and db.processedQueueIds[queueId] ~= nil)
end

local function markQueueProcessed(db, queueId, timestamp)
    if type(db) ~= "table" or type(queueId) ~= "string" or queueId == "" then
        return
    end
    if type(db.processedQueueIds) ~= "table" then
        db.processedQueueIds = {}
    end
    db.processedQueueIds[queueId] = timestamp or date("%Y-%m-%d %H:%M:%S")
    local keys = {}
    for id in pairs(db.processedQueueIds) do
        keys[#keys + 1] = id
    end
    if #keys > MAX_PROCESSED_QUEUE_IDS then
        table.sort(keys, function(a, b)
            local ta = tostring(db.processedQueueIds[a] or "")
            local tb = tostring(db.processedQueueIds[b] or "")
            if ta ~= tb then
                return ta < tb
            end
            return tostring(a) < tostring(b)
        end)
        for i = 1, #keys - MAX_PROCESSED_QUEUE_IDS do
            db.processedQueueIds[keys[i]] = nil
        end
    end
end

--------------------------------------------------------------------------------
-- Shared Lua Eval Queue Executor
--------------------------------------------------------------------------------
--
-- SECURITY NOTE: This feature uses loadstring() to execute arbitrary Lua code.
-- This is an INTENTIONAL DEVELOPMENT TOOL for addon developers to:
--   - Test API calls in-game via the Mechanic CLI (lua.queue command)
--   - Inspect runtime values during development
--   - Debug addon behavior without modifying source files
--
-- The code queue is populated ONLY by the local Mechanic desktop tool via
-- MechanicQueue.lua, not by any network or external source. The feature is
-- sandboxed within WoW's addon environment which already restricts dangerous
-- operations (file I/O, network access, etc.).
--
-- If distributing Mechanic to end users, consider disabling this feature
-- by removing or commenting out this function.
--------------------------------------------------------------------------------

local function evaluateLuaQueue(queue, queueId, lastRun, onItem)
    local runTime = lastRun or date("%Y-%m-%d %H:%M:%S")
    local results = {}
    local succeeded, failed = 0, 0

    for i, item in ipairs(queue) do
        local isTable = type(item) == "table"
        local code = isTable and item.code or nil
        local label = (isTable and item.label) or ("snippet_" .. i)
        local entry = { label = label, code = code, executedAt = runTime }
        local status, detail

        if type(code) ~= "string" or code == "" then
            failed = failed + 1
            entry.success = false
            entry.error = "Empty or invalid code snippet"
            status = "empty"
            detail = entry.error
        else
            -- Try expression form first; fall back to statement chunk (e.g., x = 1)
            local fn, compileErr = loadstring("return " .. code, label)
            if not fn then
                fn, compileErr = loadstring(code, label)
            end

            if not fn then
                failed = failed + 1
                detail = describeValue(compileErr)
                entry.success = false
                entry.error = "Compile error: " .. detail
                status = "compile"
            else
                local ok, result = pcall(fn)
                if ok then
                    succeeded = succeeded + 1
                    entry.success = true
                    entry.result = serializeQueueValue(result)
                    entry.resultType = type(result)
                    status = "ok"
                    detail = entry.result
                else
                    failed = failed + 1
                    detail = describeValue(result)
                    entry.success = false
                    entry.error = "Runtime error: " .. detail
                    status = "runtime"
                end
            end
        end

        table.insert(results, entry)
        if onItem then
            onItem(entry, status, detail)
        end
    end

    return {
        results = results,
        lastRun = runTime,
        queueId = queueId,
    }, succeeded, failed
end

ns.DescribeValue = describeValue
ns.SerializeQueueValue = serializeQueueValue
ns.ResolveIdentity = resolveIdentity
ns.TargetMatches = targetMatches
ns.ConsumeGlobalQueue = consumeGlobalQueue
ns.IsQueueProcessed = isQueueProcessed
ns.MarkQueueProcessed = markQueueProcessed
ns.EvaluateLuaQueue = evaluateLuaQueue

local function getActiveProfileDB()
    local main = _G.Mechanic
    if main and not main.isBootstrap and main.db and main.db.profile then
        local profile = (main.db.GetCurrentProfile and main.db:GetCurrentProfile()) or ns.profileName
        return main.db.profile, profile
    end
    return ns.rawDB, ns.profileName
end

--------------------------------------------------------------------------------
-- Event Frame
--------------------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        -- Initialize minimal database for queue results
        -- Main addon will use same SavedVariables and extend it
        if not MechanicDB then
            MechanicDB = {}
        end
        if not MechanicDB.profiles then
            MechanicDB.profiles = {}
        end
        local character = resolveIdentity()
        MechanicDB.profileKeys = MechanicDB.profileKeys or {}
        local profile = character and MechanicDB.profileKeys[character] or "Default"
        MechanicDB.profiles[profile] = MechanicDB.profiles[profile] or {}
        ns.rawDB = MechanicDB.profiles[profile]
        ns.profileName = profile
        if character then
            MechanicDB.profileKeys[character] = profile
        end

        -- Apply defaults for keys we need
        for key, value in pairs(defaults.profile) do
            if ns.rawDB[key] == nil then
                if type(value) == "table" then
                    ns.rawDB[key] = {}
                else
                    ns.rawDB[key] = value
                end
            end
        end

        -- Stash Lua queue for PLAYER_LOGIN so user addons have loaded before snippets run.
        local luaQueue, luaQueueId, luaTarget = consumeGlobalQueue("LUA")
        if luaQueue and #luaQueue > 0 then
            if targetMatches(luaTarget, character, profile) and not isQueueProcessed(ns.rawDB, luaQueueId) then
                ns.pendingLuaQueue = luaQueue
                ns.pendingLuaQueueId = luaQueueId
                ns.pendingLuaTarget = luaTarget
            end
        end

        -- Stash API test queue for main addon (needs APIDefs)
        Mechanic:ProcessAPITestQueue()

        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        -- All addons have now loaded; execute any pending Lua eval queue
        Mechanic:ProcessLuaEvalQueue()
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)

--------------------------------------------------------------------------------
-- Lua Eval Queue Processing
--------------------------------------------------------------------------------

function Mechanic:ProcessLuaEvalQueue()
    local queue, queueId, target
    if ns.pendingLuaQueue ~= nil then
        queue = ns.pendingLuaQueue
        queueId = ns.pendingLuaQueueId
        target = ns.pendingLuaTarget
        ns.pendingLuaQueue = nil
        ns.pendingLuaQueueId = nil
        ns.pendingLuaTarget = nil
    else
        queue, queueId, target = consumeGlobalQueue("LUA")
    end

    if not queue or #queue == 0 then
        return
    end

    local activeDB, activeProfile = getActiveProfileDB()
    local character = resolveIdentity()
    if not targetMatches(target, character, activeProfile) then
        return
    end
    if isQueueProcessed(activeDB, queueId) then
        return
    end

    local evaluation, passed, failed = evaluateLuaQueue(queue, queueId)

    -- Store results in SavedVariables for desktop to read
    if activeDB then
        activeDB.luaEvalResults = evaluation
        markQueueProcessed(activeDB, queueId, evaluation.lastRun)
    end

    -- Print summary
    print(string.format("|cFF00FFFF[!Mechanic] Lua Eval: %d passed, %d failed|r", passed, failed))
end

--------------------------------------------------------------------------------
-- API Test Queue Processing
--------------------------------------------------------------------------------

function Mechanic:ProcessAPITestQueue()
    local queue, queueId, target = consumeGlobalQueue("API")

    if not queue or #queue == 0 then
        return
    end

    local activeDB, activeProfile = getActiveProfileDB()
    local character = resolveIdentity()
    if not targetMatches(target, character, activeProfile) then
        return
    end
    if isQueueProcessed(activeDB, queueId) then
        return
    end

    -- Store queue for main addon to process (needs APIDefs)
    ns.pendingAPIQueue = queue
    ns.pendingAPIQueueId = queueId
    ns.pendingAPITarget = target

    print(string.format("|cFF00FFFF[!Mechanic] API Queue: %d test(s) queued for main addon|r", #queue))
end

--------------------------------------------------------------------------------
-- Registration Callbacks (for main addon)
--------------------------------------------------------------------------------

function Mechanic:OnAddonRegistered(addonName, capabilities)
    -- Called by MechanicLib when an addon registers
    -- Main addon will override this
    if not ns.pendingRegistrations then
        ns.pendingRegistrations = {}
    end
    ns.pendingRegistrations[addonName] = capabilities
end

function Mechanic:OnAddonUnregistered(addonName)
    if ns.pendingRegistrations then
        ns.pendingRegistrations[addonName] = nil
    end
end

--------------------------------------------------------------------------------
-- Utility: Print (available early)
--------------------------------------------------------------------------------

function Mechanic:Print(msg)
    print("|cFF00FF00[Mechanic]|r " .. tostring(msg))
end

--------------------------------------------------------------------------------
-- Main Addon Integration
--------------------------------------------------------------------------------

--- Called by main Mechanic addon when it loads
--- Transfers control and pending data
---@param mainAddon table The main Mechanic addon object
function Mechanic:OnMainAddonLoaded(mainAddon)
    -- Transfer pending registrations
    if ns.pendingRegistrations then
        for addonName, capabilities in pairs(ns.pendingRegistrations) do
            if mainAddon.OnAddonRegistered then
                mainAddon:OnAddonRegistered(addonName, capabilities)
            end
        end
        ns.pendingRegistrations = nil
    end
    
    -- Mark bootstrap complete
    Mechanic.isBootstrap = false
    
    print("|cFF00FF00[!Mechanic] Bootstrap complete, main addon loaded.|r")
end
