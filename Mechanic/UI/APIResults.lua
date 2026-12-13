-- API Test Bench reporting and SavedVariables persistence.
local addonName, ns = ...
local Mechanic = LibStub("AceAddon-3.0"):GetAddon(addonName)
local APIModule = Mechanic.API
local API_DEFINITIONS = ns.APIDefinitions
local GetAPINamespace = APIModule.GetAPINamespace
local CountSecrets = APIModule.CountSecrets
local IsSecret = APIModule.IsSecret

--------------------------------------------------------------------------------
-- Copy Report
--------------------------------------------------------------------------------

function APIModule:CopyAPIReport(apiDef)
	local lines = {}

	table.insert(lines, string.format("=== Mechanic API Report: %s ===", tostring(apiDef.funcPath or "Unknown")))
	local header = Mechanic:GetEnvironmentHeader()
	if header then
		table.insert(lines, header)
	end
	table.insert(lines, "---")

	table.insert(lines, string.format("API: %s", tostring(apiDef.funcPath or "Unknown")))
	table.insert(lines, string.format("Namespace: %s", GetAPINamespace(apiDef.key)))
	table.insert(lines, string.format("Category: %s", tostring(apiDef.category or "Unknown")))
	table.insert(lines, string.format("Midnight Impact: %s", tostring(apiDef.midnightImpact or "Unknown")))
	if apiDef.midnightNote then
		table.insert(lines, string.format("Note: %s", tostring(apiDef.midnightNote)))
	end
	table.insert(lines, "")

	local resultData = self.lastResults[apiDef.key]
	if resultData then
		table.insert(lines, "Last Test:")
		table.insert(lines, string.format("  Duration: %.2fms", resultData.duration or 0))
		table.insert(lines, string.format("  Status: %s", (resultData.success and "SUCCESS" or "ERROR")))
		table.insert(lines, string.format("  Secret Values: %d", CountSecrets(resultData.results or {})))
		table.insert(lines, "")
		table.insert(lines, "Results:")

		if not resultData.success then
			table.insert(lines, string.format("  Error: %s", tostring(resultData.results[1] or "Unknown Error")))
		else
			for i, retDef in ipairs(apiDef.returns) do
				local value = resultData.results[i]
				local valueStr = Mechanic.Utils:FormatValue(value, { fields = retDef.fields, plain = true })
				table.insert(
					lines,
					string.format("  %s = %s", tostring(retDef.name or "Unknown"), tostring(valueStr or "nil"))
				)
			end
		end
	else
		table.insert(lines, "Not yet tested.")
	end

	local notes = Mechanic.db.profile.apiNotes and Mechanic.db.profile.apiNotes[apiDef.key]
	if notes and notes ~= "" then
		table.insert(lines, "")
		table.insert(lines, "Notes:")
		table.insert(lines, notes)
	end

	Mechanic.Utils:ShowExportDialog("API Report", table.concat(lines, "\n"))
end

function APIModule:GetCategoryReport(namespace)
	local lines = {}
	local nsName = ns.APICategoryLookup[namespace] and ns.APICategoryLookup[namespace].name or namespace

	table.insert(lines, string.format("=== Mechanic API Report: %s ===", tostring(nsName or "Unknown")))
	local header = Mechanic:GetEnvironmentHeader()
	if header then
		table.insert(lines, header)
	end
	table.insert(lines, "---")

	local passCount, secretCount, errorCount, untestedCount = 0, 0, 0, 0
	local apis = {}
	for apiKey, apiDef in pairs(API_DEFINITIONS) do
		if GetAPINamespace(apiKey) == namespace then
			table.insert(apis, apiDef)
		end
	end
	table.sort(apis, function(a, b)
		return (a.name or a.funcPath or "") < (b.name or b.funcPath or "")
	end)

	for _, apiDef in ipairs(apis) do
		local resultData = self.lastResults[apiDef.key]
		local status
		if not resultData then
			status = "----"
			untestedCount = untestedCount + 1
		elseif not resultData.success then
			status = "FAIL"
			errorCount = errorCount + 1
		elseif CountSecrets(resultData.results or {}) > 0 then
			status = "SCRT"
			secretCount = secretCount + 1
		else
			status = "PASS"
			passCount = passCount + 1
		end
		table.insert(lines, string.format("[%s] %s", status, tostring(apiDef.funcPath or "Unknown")))
	end

	table.insert(lines, "---")
	table.insert(
		lines,
		string.format(
			"Summary: %d PASS, %d SECRET, %d FAIL, %d untested",
			passCount or 0,
			secretCount or 0,
			errorCount or 0,
			untestedCount or 0
		)
	)

	return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Persistence
--------------------------------------------------------------------------------

--- Serialize a value for SavedVariables (handles functions, userdata, etc.)
local function SerializeForSV(value, depth)
	depth = depth or 0
	if depth > 10 then
		return "<max depth>"
	end

	-- Secret values must never be indexed, measured or stored; keep only a marker
	if IsSecret(value) then
		return "<secret>"
	end
	local isSecretTable = _G.issecrettable
	if type(value) == "table" and isSecretTable and isSecretTable(value) then
		return "<secret>"
	end

	local vtype = type(value)
	if vtype == "nil" then
		return nil
	elseif vtype == "boolean" or vtype == "number" then
		return value
	elseif vtype == "string" then
		-- Truncate very long strings
		if #value > 1000 then
			return value:sub(1, 1000) .. "...[truncated]"
		end
		return value
	elseif vtype == "table" then
		local result = {}
		local count = 0
		for k, v in pairs(value) do
			count = count + 1
			if count > 50 then
				result["_truncated"] = true
				break
			end
			if IsSecret(k) then
				local safeKey = result["[secret]"] == nil and "[secret]" or ("[secret:" .. count .. "]")
				result[safeKey] = SerializeForSV(v, depth + 1)
			else
				local keyType = type(k)
				if keyType == "string" or keyType == "number" then
					result[k] = SerializeForSV(v, depth + 1)
				end
			end
		end
		return result
	elseif vtype == "function" then
		return "<function>"
	elseif vtype == "userdata" then
		return "<userdata>"
	else
		return tostring(value)
	end
end
APIModule.SerializeForSV = SerializeForSV

--- Serialize inside pcall so one odd value can never abort a run or a queue.
local function SafeSerializeForSV(value)
	local ok, serialized = pcall(SerializeForSV, value)
	if ok then
		return serialized
	end
	return "<unserializable>"
end

function APIModule:SaveAPIResult(apiKey, resultData)
	Mechanic.db.profile.apiTests = Mechanic.db.profile.apiTests or {}
	Mechanic.db.profile.apiTests[apiKey] = Mechanic.db.profile.apiTests[apiKey] or {}

	local saved = Mechanic.db.profile.apiTests[apiKey]
	local secretCount = CountSecrets(resultData.results or {})

	saved.lastRun = resultData.timestamp
	saved.lastRunTime = date("%Y-%m-%d %H:%M:%S")
	saved.duration = resultData.duration
	saved.success = resultData.success

	-- Handle explicit status (protected, missing_func) or derive from results
	if resultData.status then
		saved.status = resultData.status
	else
		saved.status = resultData.success
				and (secretCount > 0 and "secret" or "pass")
			or "error"
	end

	saved.secretCount = secretCount
	saved.lastParams = resultData.params

	-- Store Midnight metadata for protected APIs
	if resultData.midnightImpact then
		saved.midnightImpact = resultData.midnightImpact
	end
	if resultData.midnightNote then
		saved.midnightNote = resultData.midnightNote
	end

	-- Store serialized results (safe for SavedVariables)
	if resultData.results then
		saved.results = SafeSerializeForSV(resultData.results)
	end

	-- Store API definition info for agent-friendly output
	local apiDef = ns.APIDefinitions and ns.APIDefinitions[apiKey]
	if apiDef then
		-- Build signature string: (param1: type, param2: type) -> return1: type, return2: type
		local paramParts = {}
		for _, p in ipairs(apiDef.params or {}) do
			local pStr = p.name .. ": " .. (p.type or "any")
			if p.default ~= nil then
				pStr = pStr .. " = " .. tostring(p.default)
			end
			table.insert(paramParts, pStr)
		end

		local returnParts = {}
		for _, r in ipairs(apiDef.returns or {}) do
			local rStr = r.name .. ": " .. (r.type or "any")
			if r.nilable then
				rStr = rStr .. "?"
			end
			table.insert(returnParts, rStr)
		end

		local signature = "(" .. table.concat(paramParts, ", ") .. ")"
		if #returnParts > 0 then
			signature = signature .. " -> " .. table.concat(returnParts, ", ")
		end

		saved.signature = signature
		saved.params_def = apiDef.params  -- Full param definitions
		saved.returns_def = apiDef.returns  -- Full return definitions
		saved.funcPath = apiDef.funcPath or apiKey
		saved.category = apiDef.category
	end

	-- Cap total stored results to prevent SV bloat
	local count = 0
	for _ in pairs(Mechanic.db.profile.apiTests) do
		count = count + 1
	end
	if count > 200 then
		-- Remove oldest entries
		local oldest = nil
		local oldestTime = math.huge
		for key, data in pairs(Mechanic.db.profile.apiTests) do
			if data.lastRun and data.lastRun < oldestTime then
				oldestTime = data.lastRun
				oldest = key
			end
		end
		if oldest then
			Mechanic.db.profile.apiTests[oldest] = nil
		end
	end
end

function APIModule:SaveNotes(apiKey, notes)
	Mechanic.db.profile.apiNotes = Mechanic.db.profile.apiNotes or {}
	Mechanic.db.profile.apiNotes[apiKey] = notes
end

--- Get all API test results for CLI/agent export
--- @return table Summary of all API test results
function APIModule:GetAPIResults()
	local results = {
		timestamp = date("%Y-%m-%d %H:%M:%S"),
		gameVersion = GetBuildInfo(),
		totalAPIs = 0,
		testedAPIs = 0,
		summary = {
			pass = 0,
			secret = 0,
			error = 0,
		},
		tests = {},
	}

	-- Count total APIs from definitions
	for _ in pairs(API_DEFINITIONS) do
		results.totalAPIs = results.totalAPIs + 1
	end

	-- Collect test results
	local apiTests = Mechanic.db.profile.apiTests or {}
	for apiKey, data in pairs(apiTests) do
		if data.lastRun then
			results.testedAPIs = results.testedAPIs + 1

			local status = data.status or "unknown"
			if results.summary[status] then
				results.summary[status] = results.summary[status] + 1
			end

			local namespace = GetAPINamespace(apiKey)

			results.tests[apiKey] = {
				namespace = namespace,
				status = status,
				success = data.success,
				duration = data.duration,
				secretCount = data.secretCount,
				lastRunTime = data.lastRunTime,
				params = data.lastParams,
				results = data.results,
			}
		end
	end

	return results
end

--- Clear all stored API test results
function APIModule:ClearAPIResults()
	Mechanic.db.profile.apiTests = {}
	Mechanic:Print("API test results cleared.")
end
