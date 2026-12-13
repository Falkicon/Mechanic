-- Core.lua
-- Main addon logic and initialization.

-- TODO: Search and replace 'TemplateAddon' with your addon name throughout this file.

local ADDON_NAME = ...
local TemplateAddon = LibStub("AceAddon-3.0"):NewAddon(ADDON_NAME, "AceConsole-3.0", "AceEvent-3.0", "AceHook-3.0")
_G[ADDON_NAME] = TemplateAddon

-- Localization
local L = LibStub("AceLocale-3.0"):GetLocale(ADDON_NAME)

-- Default settings
local defaults = {
	profile = {
		debug = false,
	},
}

function TemplateAddon:OnInitialize()
	-- Initialize database
	self.db = LibStub("AceDB-3.0"):New("TemplateAddonDB", defaults, true)

	-- Register slash commands
	self:RegisterChatCommand("ta", "SlashCommand")
	self:RegisterChatCommand("templateaddon", "SlashCommand")

	self:Print(L["Initialized. Type /ta for help."])

	local MechanicLib = LibStub("MechanicLib-1.0", true)
	if MechanicLib and MechanicLib:IsEnabled() then
		self:Print("|cffff0000" .. L["Development Mode Active"] .. "|r")
	end
end

function TemplateAddon:OnEnable()
	-- Optional: show up in Mechanic's Console/Tests/Performance tabs when Mechanic is installed.
	-- MechanicLib comes from the !Mechanic addon (no need to embed it); this is a no-op without it.
	local MechanicLib = LibStub("MechanicLib-1.0", true)
	if MechanicLib and MechanicLib:IsEnabled() then
		MechanicLib:Register(ADDON_NAME, {
			version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version"),
		})
	end
end

function TemplateAddon:OnDisable()
	-- Called when the addon is disabled
end

function TemplateAddon:SlashCommand(input)
	if not input or input:trim() == "" then
		self:Print(L["Usage: /ta [command]"])
		return
	end

	local command = self:GetArgs(input, 1)

	if command == "debug" then
		self.db.profile.debug = not self.db.profile.debug
		self:Print(L["Debug mode: %s"]:format(self.db.profile.debug and "|cff00ff00On|r" or "|cffff0000Off|r"))
	else
		self:Print(L["Unknown command: %s"]:format(command))
	end
end
