-- Run from the repository root: lua tests/open_on_login_regressions.lua
-- Offline regressions for the openOnLogin profile setting (#50):
-- saved profile defaults (new/existing users, AceDB logout/reload persistence, per-profile),
-- login and /reload visibility, hidden-frame initialization with zero active tickers,
-- background capture & SavedVariables sync, and explicit /mech, /mech <tab>, and minimap opens.

local function noop() end

local function deepCopy(val)
	if type(val) ~= "table" then
		return val
	end
	local copy = {}
	for k, v in pairs(val) do
		copy[deepCopy(k)] = deepCopy(v)
	end
	return copy
end

function wipe(t)
	for k in pairs(t) do
		t[k] = nil
	end
	return t
end

string.trim = function(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

strmatch = string.match

strlenutf8 = function(s)
	return #s
end

-- Realistic WoW frame stub with parent visibility propagation and multi-hook support.
local function newFrame(parent)
	local f = {
		shown = true,
		parent = parent,
		scripts = {},
		hooks = {},
		events = {},
		points = {},
		width = 1000,
		height = 650,
	}
	local methods = {
		SetScript = function(self, event, fn)
			self.scripts[event] = fn
		end,
		HookScript = function(self, event, fn)
			self.hooks[event] = self.hooks[event] or {}
			table.insert(self.hooks[event], fn)
		end,
		RegisterEvent = function(self, event)
			self.events[event] = true
		end,
		UnregisterEvent = function(self, event)
			self.events[event] = nil
		end,
		IsShown = function(self)
			return self.shown
		end,
		IsVisible = function(self)
			local cur = self
			while cur do
				if not rawget(cur, "shown") then
					return false
				end
				cur = rawget(cur, "parent")
			end
			return true
		end,
		Show = function(self)
			if self.shown then
				return
			end
			self.shown = true
			if self.scripts.OnShow then
				self.scripts.OnShow(self)
			end
			if self.hooks.OnShow then
				for _, fn in ipairs(self.hooks.OnShow) do
					fn(self)
				end
			end
		end,
		Hide = function(self)
			if not self.shown then
				return
			end
			self.shown = false
			if self.scripts.OnHide then
				self.scripts.OnHide(self)
			end
			if self.hooks.OnHide then
				for _, fn in ipairs(self.hooks.OnHide) do
					fn(self)
				end
			end
		end,
		CreateTexture = function(self)
			return newFrame(self)
		end,
		CreateFontString = function(self)
			return newFrame(self)
		end,
		SetPoint = function(self, ...)
			table.insert(self.points, { ... })
		end,
		ClearAllPoints = function(self)
			self.points = {}
		end,
		GetPoint = function()
			return "CENTER", nil, "CENTER", 0, 0
		end,
		SetSize = function(self, w, h)
			self.width, self.height = w, h
		end,
	}
	return setmetatable(f, {
		__index = function(_, key)
			if methods[key] then
				return methods[key]
			end
			return noop
		end,
	})
end

UIParent = newFrame()
CreateFrame = function(_, _, parent)
	return newFrame(parent)
end
C_AddOns = {
	GetAddOnMetadata = function()
		return "1.3.7"
	end,
}
UnitName = function()
	return "Tester"
end
UnitNameUnmodified = UnitName
GetRealmName = function()
	return "TestRealm"
end
UnitFactionGroup = function()
	return "Alliance"
end
UnitClass = function()
	return "Mage", "MAGE"
end
UnitRace = function()
	return "Human", "Human"
end
GetLocale = function()
	return "enUS"
end
GetCurrentRegion = function()
	return 1
end
GetCurrentRegionName = function()
	return "US"
end
time = function()
	return 1700000000
end
date = function()
	return "2026-12-21 12:00:00"
end
GetTime = function()
	return 100
end
debugprofilestop = function()
	return 1
end
C_Timer = {
	After = function() end,
	NewTicker = function()
		local ticker = { cancelled = false }
		function ticker:Cancel()
			self.cancelled = true
		end
		function ticker:IsCancelled()
			return self.cancelled
		end
		return ticker
	end,
}

-- Load real LibStub, CallbackHandler-1.0, and AceDB-3.0 once, then reuse across simulated sessions.
LibStub = nil
dofile("Mechanic/Libs/LibStub/LibStub.lua")
dofile("Mechanic/Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua")
dofile("Mechanic/Libs/AceDB-3.0/AceDB-3.0.lua")

local AceDB = LibStub("AceDB-3.0")
local locale = setmetatable({}, {
	__index = function(_, key)
		return key
	end,
})

-- Helper to boot a fresh Mechanic session against a SavedVariables snapshot.
local function startSession(savedSV, extra)
	extra = extra or {}
	MechanicDB = deepCopy(savedSV)
	_G.Mechanic = nil
	_G.MechanicNS = nil

	local registeredAddons = {}
	local watchList = {}
	local ldbObjects = {}
	local ldbIconRegistered = {}
	local registeredOptions = {}
	local openedSettings = nil
	local eventsRegistered = {}
	local chatCommands = {}
	local addonObj = nil

	local mechanicLib = {
		Categories = { CORE = "[Core]", PERF = "[Perf]" },
		Register = function(_, name, caps)
			registeredAddons[name] = caps
			if addonObj and addonObj.OnAddonRegistered then
				addonObj:OnAddonRegistered(name, caps)
			end
		end,
		Unregister = function(_, name)
			registeredAddons[name] = nil
		end,
		GetRegistered = function()
			return registeredAddons
		end,
		HasCapability = function(_, name, cap)
			return registeredAddons[name] ~= nil and registeredAddons[name][cap] ~= nil
		end,
		GetCapability = function(_, name, cap)
			return registeredAddons[name] and registeredAddons[name][cap]
		end,
		AddToWatchList = function(_, frameOrPath, label, options)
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
		Log = noop,
	}

	-- Minimal FenUI harness mirroring real Panel/TabGroup visibility and selection contracts.
	FenUI = {
		CreatePanel = function(_, parent)
			local f = newFrame(parent or UIParent)
			f.safeZone = newFrame(f)
			return f
		end,
		CreateStatusRow = function(_, parent)
			local f = newFrame(parent)
			f.items = {}
			f.SetValues = noop
			return f
		end,
		CreateTabGroup = function(_, parent, cfg)
			local f = newFrame(parent)
			f.hooks = {}
			f.badges = {}
			f.selectedKey = (cfg and cfg.tabs and cfg.tabs[1] and cfg.tabs[1].key) or nil
			function f:SelectTab(key)
				local prev = self.selectedKey
				self.selectedKey = key
				if self.hooks.onChange and key ~= prev then
					self.hooks.onChange(key, prev)
				end
			end
			function f:SetTabBadge(tabKey, text, color)
				self.badges[tabKey] = { text = text, color = color }
			end
			return f
		end,
		CreateImageButton = function(_, parent)
			return newFrame(parent)
		end,
		CreateCheckbox = function(_, parent)
			local f = newFrame(parent)
			f.label = newFrame(f)
			f.checkmark = newFrame(f)
			f.boxBg = false
			return f
		end,
		GetColorRGB = function()
			return 1, 1, 1
		end,
		GetColor = function()
			return 1, 1, 1, 1
		end,
		GetFont = function(_, token)
			return token
		end,
		GetPixelSize = function()
			return 1
		end,
	}

	-- Override LibStub lookup for AceAddon / AceLocale / AceConfig / LDB while keeping real AceDB-3.0.
	local realLibStub = LibStub
	local sessionLibStub = setmetatable({}, {
		__index = realLibStub,
		__call = function(_, name, silent)
			if name == "AceDB-3.0" then
				return AceDB
			elseif name == "AceAddon-3.0" then
				return {
					NewAddon = function(_, addonName)
						addonObj = {
							name = addonName,
							Print = noop,
							RegisterChatCommand = function(_, cmd, method)
								chatCommands[cmd] = method
							end,
							RegisterEvent = function(_, event, method)
								eventsRegistered[event] = method
							end,
						}
						return addonObj
					end,
					GetAddon = function()
						return addonObj
					end,
				}
			elseif name == "AceLocale-3.0" then
				return {
					GetLocale = function()
						return locale
					end,
				}
			elseif name == "AceConfig-3.0" then
				return {
					RegisterOptionsTable = function(_, key, tbl)
						registeredOptions[key] = tbl
					end,
				}
			elseif name == "AceConfigDialog-3.0" then
				return {
					AddToBlizOptions = function(_, key, title)
						return { name = title or key }
					end,
				}
			elseif name == "AceConfigRegistry-3.0" then
				return { NotifyChange = noop }
			elseif name == "MechanicLib-1.0" then
				return mechanicLib
			elseif name == "LibDataBroker-1.1" then
				return {
					NewDataObject = function(_, key, obj)
						ldbObjects[key] = obj
						return obj
					end,
				}
			elseif name == "LibDBIcon-1.0" then
				return {
					Register = function(_, key, obj, db)
						ldbIconRegistered[key] = { obj = obj, db = db }
					end,
					Show = noop,
					Hide = noop,
				}
			end
			return realLibStub(name, silent)
		end,
	})
	LibStub = sessionLibStub

	local coreNS = {
		Utils = {
			GetVersionString = function()
				return "12.1.7"
			end,
			GetInterfaceString = function()
				return "120107"
			end,
			GetLoadedLibraries = function()
				return { { name = "MechanicLib", version = "r3" } }
			end,
			OpenSettings = function(_, category)
				openedSettings = category
			end,
		},
	}

	assert(loadfile("Mechanic/Core.lua"))("Mechanic", coreNS)
	assert(loadfile("Mechanic/Queues.lua"))("Mechanic", coreNS)
	assert(loadfile("Mechanic/Settings.lua"))("Mechanic", coreNS)
	assert(loadfile("Mechanic/UI/MainFrame.lua"))("Mechanic", coreNS)

	-- Track module lifecycle, background capture, and ticker state.
	local stats = {
		inspect = { init = 0, show = 0, hide = 0 },
		console = { init = 0, show = 0, hide = 0, enabled = false, restored = 0, persisted = 0, logs = {} },
		errors = { init = 0, show = 0, hide = 0, enabled = false },
		perf = { init = 0, show = 0, hide = 0, tickersCreated = 0, tickersCancelled = 0 },
		tests = { init = 0, show = 0, hide = 0 },
		tools = { init = 0, show = 0, hide = 0 },
		api = { init = 0, show = 0, hide = 0 },
	}

	local function attachModule(prop, initMethod, statKey, hooks)
		local mod = {}
		addonObj[prop] = mod
		addonObj[initMethod] = function(self)
			stats[statKey].init = stats[statKey].init + 1
			mod.frame = newFrame(self.frame.moduleContent)
		end
		mod.OnShow = function(self)
			stats[statKey].show = stats[statKey].show + 1
			if hooks and hooks.onShow then
				hooks.onShow(self)
			end
		end
		mod.OnHide = function(self)
			stats[statKey].hide = stats[statKey].hide + 1
			if hooks and hooks.onHide then
				hooks.onHide(self)
			end
		end
		if hooks and hooks.extra then
			for k, v in pairs(hooks.extra) do
				mod[k] = v
			end
		end
		return mod
	end

	attachModule("Inspect", "InitializeInspect", "inspect", {
		onShow = function(self)
			self.watchTicker = C_Timer.NewTicker(0.5, noop)
		end,
		onHide = function(self)
			if self.watchTicker then
				self.watchTicker:Cancel()
				self.watchTicker = nil
			end
		end,
	})

	attachModule("Perf", "InitializePerformance", "perf", {
		onShow = function(self)
			self.visible = true
			if addonObj.db.profile.autoRefresh ~= false and not self.refreshTimer then
				stats.perf.tickersCreated = stats.perf.tickersCreated + 1
				self.refreshTimer = C_Timer.NewTicker(1, noop)
			end
		end,
		onHide = function(self)
			self.visible = false
			if self.refreshTimer then
				stats.perf.tickersCancelled = stats.perf.tickersCancelled + 1
				self.refreshTimer:Cancel()
				self.refreshTimer = nil
			end
		end,
	})

	attachModule("Console", "InitializeConsole", "console", {
		extra = {
			OnEnable = function()
				stats.console.enabled = true
			end,
			RestoreBuffer = function()
				local saved = addonObj.db.profile.consoleBuffer or {}
				stats.console.restored = #saved
				for _, entry in ipairs(saved) do
					table.insert(stats.console.logs, entry)
				end
			end,
			OnLog = function(_, source, message, category)
				table.insert(stats.console.logs, { source = source, message = message, category = category })
			end,
			PersistBuffer = function()
				stats.console.persisted = #stats.console.logs
				addonObj.db.profile.consoleBuffer = deepCopy(stats.console.logs)
			end,
		},
	})

	attachModule("Errors", "InitializeErrors", "errors", {
		extra = {
			errors = {},
			OnEnable = function()
				stats.errors.enabled = true
			end,
		},
	})

	attachModule("Tests", "InitializeTests", "tests")
	attachModule("Tools", "InitializeTools", "tools")
	attachModule("API", "InitializeAPI", "api")

	if extra.beforeInit then
		extra.beforeInit(addonObj)
	end

	addonObj:OnInitialize()
	addonObj:OnEnable()

	local function logout()
		assert(eventsRegistered.PLAYER_LOGOUT == "OnPlayerLogout", "PLAYER_LOGOUT must be registered")
		addonObj:OnPlayerLogout()
		-- Run real AceDB PLAYER_LOGOUT cleanup (strips defaults, preserves explicit non-defaults).
		if AceDB.frame and AceDB.frame.scripts and AceDB.frame.scripts.OnEvent then
			AceDB.frame.scripts.OnEvent(AceDB.frame, "PLAYER_LOGOUT")
		end
		-- Flush AceDB registry for this session so the next simulated reload starts cleanly.
		AceDB.db_registry[addonObj.db] = nil
		LibStub = realLibStub
		return deepCopy(MechanicDB)
	end

	local function getOpenOnLoginOption()
		return registeredOptions.Mechanic.args.general.args.openOnLogin
	end

	return {
		addon = addonObj,
		stats = stats,
		watchList = watchList,
		registeredAddons = registeredAddons,
		ldbObj = ldbObjects.Mechanic,
		chatCommands = chatCommands,
		getOpenedSettings = function()
			return openedSettings
		end,
		getOpenOnLoginOption = getOpenOnLoginOption,
		logout = logout,
		restoreLibStub = function()
			AceDB.db_registry[addonObj.db] = nil
			LibStub = realLibStub
		end,
	}
end

--------------------------------------------------------------------------------
-- 1. New user: default is on, window opens at login
--------------------------------------------------------------------------------
do
	local s = startSession({})
	assert(s.addon.db.profile.openOnLogin == true, "new user profile must default openOnLogin to true")
	assert(s.getOpenOnLoginOption().get() == true, "Settings getter must report true for new user")
	assert(s.addon.frame ~= nil and s.addon.frame:IsShown() == true, "new user login opens main window")
	assert(s.addon.frame:IsVisible() == true, "new user main window is visible")
	assert(s.stats.inspect.init == 1 and s.stats.inspect.show == 1, "default initial tab initialized and shown")
	assert(s.addon:GetDiagnosticOverheadSnapshot().active_tickers == 1, "shown inspect tab runs watch ticker")
	assert(s.watchList[tostring(s.addon.frame)] ~= nil, "self watch frames populated on login")
	s.restoreLibStub()
end

--------------------------------------------------------------------------------
-- 2. Existing user without openOnLogin key in SavedVariables: default on
--------------------------------------------------------------------------------
do
	local existingSV = {
		profileKeys = { ["Tester - TestRealm"] = "Default" },
		profiles = {
			Default = {
				activeTab = "perf",
				bufferSize = 500,
			},
		},
	}
	local s = startSession(existingSV)
	assert(s.addon.db.profile.openOnLogin == true, "existing profile missing key must default openOnLogin to true")
	assert(s.addon.db.profile.bufferSize == 500, "existing profile settings must be preserved")
	assert(s.getOpenOnLoginOption().get() == true, "Settings getter must report true for existing user")
	assert(s.addon.frame ~= nil and s.addon.frame:IsShown() == true, "existing user login opens main window")
	assert(s.stats.perf.init == 1 and s.stats.perf.show == 1, "existing user's saved tab initializes and shows")
	assert(s.stats.perf.tickersCreated == 1, "shown perf tab starts auto-refresh ticker")
	s.restoreLibStub()
end

--------------------------------------------------------------------------------
-- 3. Toggle off in Settings -> PLAYER_LOGOUT -> /reload keeps window initialized
--    but hidden, with zero active tickers, background capture & sync intact
--------------------------------------------------------------------------------
local svAfterDisable
do
	local s = startSession({
		profileKeys = { ["Tester - TestRealm"] = "Default" },
		profiles = {
			Default = {
				activeTab = "perf",
				autoRefresh = true,
			},
		},
	})
	local opt = s.getOpenOnLoginOption()
	assert(opt.type == "toggle" and opt.get() == true)
	opt.set(nil, false)
	assert(s.addon.db.profile.openOnLogin == false, "setting toggle off stores boolean false")
	assert(opt.get() == false, "Settings getter returns false after disabling")
	-- Disabling the login setting should not unexpectedly close an already-open window.
	assert(s.addon.frame:IsShown() == true, "changing setting does not forcibly close open window")

	-- Log something so reload persistence can be verified too.
	s.addon:OnLog("MyAddon", "before reload", "[Core]")
	svAfterDisable = s.logout()
	assert(
		svAfterDisable.profiles.Default.openOnLogin == false,
		"AceDB logout must persist openOnLogin = false in SavedVariables"
	)
end

-- Simulated /reload with openOnLogin = false
do
	local s = startSession(svAfterDisable)
	assert(s.addon.db.profile.openOnLogin == false, "reloaded profile keeps openOnLogin = false")
	assert(s.getOpenOnLoginOption().get() == false, "Settings getter keeps false after reload")

	-- Frame and sub-widgets are initialized, but hidden.
	assert(s.addon.frame ~= nil, "main frame must still be created when hidden")
	assert(s.addon.frame.tabs ~= nil and s.addon.frame.moduleContent ~= nil and s.addon.frame.statusBar ~= nil)
	assert(s.addon.frame:IsShown() == false and s.addon.frame:IsVisible() == false, "main window stays hidden on reload")
	assert(s.addon.Perf.frame ~= nil and s.addon.Perf.frame:IsShown() == true, "initial tab frame initialized for later Show()")

	-- Zero module OnShow calls and zero active tickers while hidden!
	assert(s.stats.perf.init == 1 and s.stats.perf.show == 0, "hidden startup must not call module OnShow")
	assert(s.stats.perf.tickersCreated == 0, "hidden startup must not start perf ticker")
	assert(s.addon:GetDiagnosticOverheadSnapshot().active_tickers == 0, "zero active tickers while hidden")

	-- Background capture, self-registration, watch frames, error badge, and minimap icon work while hidden.
	assert(s.stats.errors.enabled == true, "Errors module enabled in background")
	assert(s.stats.console.enabled == true, "Console module enabled in background")
	assert(s.stats.console.restored >= 1, "Console restored persisted logs on reload while hidden")
	assert(s.watchList[tostring(s.addon.frame)] ~= nil, "self watch frames still registered while hidden")

	s.addon:OnLog("BgAddon", "captured while hidden", "[Trigger]")
	local foundBgLog = false
	for _, entry in ipairs(s.stats.console.logs) do
		if entry.source == "BgAddon" and entry.message == "captured while hidden" then
			foundBgLog = true
		end
	end
	assert(foundBgLog, "console captures logs in background while hidden")

	-- Simulate an error arriving while hidden -> minimap icon + hidden tab badge update cleanly.
	table.insert(s.addon.Errors.errors, { message = "boom" })
	s.addon:UpdateMinimapIcon()
	assert(s.ldbObj.icon:find("error", 1, true), "minimap icon reflects errors while hidden")
	assert(s.addon.frame.tabs.badges.errors and s.addon.frame.tabs.badges.errors.text == "(1)", "error badge updates while hidden")

	-- Register a third-party addon and verify PLAYER_LOGOUT syncs everything even if window never opened.
	local MechanicLib = LibStub("MechanicLib-1.0")
	MechanicLib:Register("WorkerAddon", {
		version = "2.1.0",
		getDebugBuffer = function()
			return { "line 1", "line 2" }
		end,
		tests = {
			getAll = function()
				return { { id = "t1", name = "Smoke", category = "Core" } }
			end,
			getResult = function()
				return { passed = true }
			end,
		},
		performance = {
			getSubMetrics = function()
				return { { name = "Work", ms = 0.2 } }
			end,
		},
	})
	assert(s.addon.frame:IsShown() == false, "background addon registration does not pop open hidden window")

	local svAfterHiddenLogout = s.logout()
	local synced = svAfterHiddenLogout.profiles.Default.addonData
	assert(synced and synced.WorkerAddon and synced.WorkerAddon.version == "2.1.0", "hub sync runs on logout while hidden")
	assert(#synced.WorkerAddon.logs == 2, "hub sync collects logs while hidden")
	assert(synced.WorkerAddon.tests.t1 and synced.WorkerAddon.tests.t1.passed == true, "hub sync collects tests while hidden")
	assert(svAfterHiddenLogout.profiles.Default.lastSync > 0, "lastSync timestamp updated while hidden")
	assert(svAfterHiddenLogout.profiles.Default.diagnosticOverhead.active_tickers == 0, "zero tickers recorded on hidden logout")
	assert(#svAfterHiddenLogout.profiles.Default.consoleBuffer >= 2, "console buffer persisted on hidden logout")
	assert(svAfterHiddenLogout.profiles.Default.openOnLogin == false, "openOnLogin = false survives subsequent reloads")
end

--------------------------------------------------------------------------------
-- 4. Manual opens from hidden state: /mech, /mech <tab>, minimap, keybind toggle
--------------------------------------------------------------------------------
do
	local s = startSession(svAfterDisable)
	assert(s.addon.frame:IsShown() == false, "starts hidden")
	assert(s.stats.perf.show == 0 and s.stats.perf.tickersCreated == 0)

	-- 4a. /mech opens hidden window and invokes active tab OnShow once.
	s.addon:SlashCommand("")
	assert(s.addon.frame:IsShown() == true, "/mech opens hidden main window")
	assert(s.stats.perf.show == 1 and s.stats.perf.tickersCreated == 1, "/mech runs active tab OnShow once")

	-- Second /mech hides window and invokes OnHide (cancels ticker).
	s.addon:SlashCommand("")
	assert(s.addon.frame:IsShown() == false, "second /mech hides main window")
	assert(s.stats.perf.hide == 1 and s.stats.perf.tickersCancelled == 1, "hiding cancels perf ticker")

	-- 4b. /mech <different tab> from hidden switches tab BEFORE showing so old tab OnShow does NOT fire!
	s.addon:SlashCommand("console")
	assert(s.addon.frame:IsShown() == true, "/mech console opens main window")
	assert(s.addon.db.profile.activeTab == "console", "/mech console updates activeTab")
	assert(s.addon.frame.tabs.selectedKey == "console", "/mech console selects console tab")
	assert(s.stats.console.init == 1 and s.stats.console.show == 1, "/mech console initializes and shows console once")
	assert(s.stats.perf.show == 1 and s.stats.perf.tickersCreated == 1, "/mech console must not wake old perf tab")

	-- Hide, then /mech <same tab> from hidden shows window and invokes console OnShow once.
	s.addon:ToggleMainFrame()
	assert(s.addon.frame:IsShown() == false and s.stats.console.hide == 1)
	s.addon:SlashCommand("console")
	assert(s.addon.frame:IsShown() == true and s.stats.console.show == 2, "/mech console reopens same tab cleanly")

	-- /mech <other tab> while already open switches cleanly without double-showing.
	s.addon:SlashCommand("errors")
	assert(s.addon.frame:IsShown() == true)
	assert(s.addon.db.profile.activeTab == "errors")
	assert(s.stats.console.hide == 2, "switching tab hides previous tab")
	assert(s.stats.errors.init == 1 and s.stats.errors.show == 1, "switching tab shows errors once")

	-- 4c. Minimap icon clicks: LeftButton toggles, RightButton opens settings without opening main window.
	s.ldbObj.OnClick(nil, "LeftButton")
	assert(s.addon.frame:IsShown() == false and s.stats.errors.hide == 1, "minimap left-click hides open window")

	s.ldbObj.OnClick(nil, "RightButton")
	assert(s.getOpenedSettings() == "!Mechanic", "minimap right-click opens settings")
	assert(s.addon.frame:IsShown() == false, "minimap right-click leaves main window hidden")

	s.ldbObj.OnClick(nil, "LeftButton")
	assert(s.addon.frame:IsShown() == true and s.stats.errors.show == 2, "minimap left-click opens hidden window")

	s.restoreLibStub()
end

--------------------------------------------------------------------------------
-- 5. Re-enabling openOnLogin and per-profile independence
--------------------------------------------------------------------------------
do
	-- Start with Default disabled, switch to a fresh profile ("Debugging") which inherits default true.
	local s = startSession(svAfterDisable)
	assert(s.addon.db.profile.openOnLogin == false)
	s.addon.db:SetProfile("Debugging")
	assert(s.addon.db.profile.openOnLogin == true, "new profile defaults openOnLogin to true independently of Default")

	-- Switch back to Default, re-enable openOnLogin, logout, and verify reload opens again.
	s.addon.db:SetProfile("Default")
	assert(s.addon.db.profile.openOnLogin == false, "Default profile retains false")
	s.getOpenOnLoginOption().set(nil, true)
	assert(s.addon.db.profile.openOnLogin == true)
	local svReenabled = s.logout()

	local s2 = startSession(svReenabled)
	assert(s2.addon.db.profile.openOnLogin == true, "re-enabled profile defaults openOnLogin to true after reload")
	assert(s2.addon.frame:IsShown() == true, "re-enabled profile opens main window on reload")
	s2.restoreLibStub()
end

--------------------------------------------------------------------------------
-- 6. Direct ToggleMainFrame / ShowTab when self.frame was not yet created and openOnLogin = false
--------------------------------------------------------------------------------
do
	local s = startSession(svAfterDisable)
	-- Simulate deferred frame creation (e.g. if a caller invokes ToggleMainFrame/ShowTab before frame exists).
	s.addon.frame = nil
	s.addon.Perf.frame = nil
	s.addon.Console.frame = nil
	s.stats.perf.show = 0
	s.stats.console.show = 0

	s.addon:ShowTab("console")
	assert(s.addon.frame ~= nil and s.addon.frame:IsShown() == true, "ShowTab creates and opens frame even when openOnLogin=false")
	assert(s.addon.db.profile.activeTab == "console")
	assert(s.stats.console.show == 1 and s.stats.perf.show == 0, "ShowTab does not fire OnShow on previous tab")

	s.addon.frame = nil
	s.addon.Console.frame = nil
	s.stats.console.show = 0
	s.addon:ToggleMainFrame()
	assert(s.addon.frame ~= nil and s.addon.frame:IsShown() == true, "ToggleMainFrame creates and opens frame even when openOnLogin=false")
	assert(s.stats.console.show == 1, "ToggleMainFrame runs active tab OnShow once")
	s.restoreLibStub()
end

print("Open-on-login regression checks passed")
