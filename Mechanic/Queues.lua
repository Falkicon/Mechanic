-- Execution and acknowledgement of desktop Lua and API requests.
local _, ns = ...
local Mechanic = _G.Mechanic
local describeValue = ns.DescribeValue

--------------------------------------------------------------------------------
-- API Test Queue Processing (CLI-driven automation)
--------------------------------------------------------------------------------

local MAX_PROCESSED_QUEUE_IDS = 50

function Mechanic:IsQueueProcessed(queueId)
	if type(queueId) ~= "string" or queueId == "" then
		return false
	end
	local profile = self.db and self.db.profile
	if type(profile) ~= "table" then return false end
	-- Keep the last acknowledgement for each section independent of history eviction.
	return profile.apiTestQueueLastId == queueId
		or (type(profile.luaEvalResults) == "table" and profile.luaEvalResults.queueId == queueId)
		or (type(profile.processedQueueIds) == "table" and profile.processedQueueIds[queueId] ~= nil)
end

function Mechanic:MarkQueueProcessed(queueId, timestamp)
	if type(queueId) ~= "string" or queueId == "" then
		return
	end
	local profile = self.db and self.db.profile
	if type(profile) ~= "table" then
		return
	end
	if type(profile.processedQueueIds) ~= "table" then
		profile.processedQueueIds = {}
	end
	profile.processedQueueIds[queueId] = timestamp or date("%Y-%m-%d %H:%M:%S")
	local keys = {}
	for id in pairs(profile.processedQueueIds) do
		keys[#keys + 1] = id
	end
	if #keys > MAX_PROCESSED_QUEUE_IDS then
		table.sort(keys, function(a, b)
			local ta = tostring(profile.processedQueueIds[a] or "")
			local tb = tostring(profile.processedQueueIds[b] or "")
			if ta ~= tb then
				return ta < tb
			end
			return tostring(a) < tostring(b)
		end)
		for i = 1, #keys - MAX_PROCESSED_QUEUE_IDS do
			profile.processedQueueIds[keys[i]] = nil
		end
	end
end

--- Recheck identity after AceDB initialization and again at delayed execution.
function Mechanic:DiagnosticTargetMatches(target)
	if target == nil then
		target = _G.MECHANIC_DIAGNOSTIC_TARGET
	end
	if target == nil then return true end
	if type(target) ~= "table" then return false end
	local name = UnitName and UnitName("player")
	local realm = GetRealmName and GetRealmName()
	local character = name and realm and (name .. " - " .. realm)
	if target.character and target.character ~= character then return false end
	if target.profile then
		local profile = self.db and self.db.GetCurrentProfile and self.db:GetCurrentProfile()
		if target.profile ~= profile then return false end
	end
	return true
end

function Mechanic:ProcessAPITestQueue()
	local target = _G.MECHANIC_API_TARGET
	if target == nil then
		target = _G.MECHANIC_DIAGNOSTIC_TARGET
	end
	local queue = _G.MECHANIC_API_QUEUE
	local queueId = _G.MECHANIC_API_QUEUE_ID

	-- Clear globals immediately so stale values are not re-read
	_G.MECHANIC_API_QUEUE = nil
	_G.MECHANIC_API_QUEUE_ID = nil
	_G.MECHANIC_API_TARGET = nil

	if not self:DiagnosticTargetMatches(target) then
		return
	end
	if not queue or #queue == 0 then
		return
	end
	if self:IsQueueProcessed(queueId) then
		return
	end

	-- Defer execution slightly to ensure API module is loaded
	C_Timer.After(0.5, function()
		self:ExecuteAPITestQueue(queue, target, queueId)
	end)
end

function Mechanic:ExecuteAPITestQueue(queue, target, queueId)
	if not self:DiagnosticTargetMatches(target) then return end
	if self:IsQueueProcessed(queueId) then return end
	if not self.API then
		self:Print("|cFFFF6666[Queue] API module not loaded|r")
		return
	end

	if not self.API.ExecuteAPITest then
		self:Print("|cFFFF6666[Queue] API module missing ExecuteAPITest|r")
		return
	end

	local count = #queue
	self:Print(string.format("|cFF00FF00[Queue] Processing %d API test(s) from CLI...|r", count))

	local passed, failed = 0, 0
	for i, item in ipairs(queue) do
		local apiName = item.api
		local params = item.params or {}

		-- Find the API definition
		local apiDef = ns.APIDefinitions and ns.APIDefinitions[apiName]

		if apiDef then
			-- Execute the test via API module
			local success, result = pcall(function()
				return self.API:ExecuteAPITest(apiDef, params)
			end)

			if success and result and result.success then
				passed = passed + 1
			else
				failed = failed + 1
				local errMsg = not success and tostring(result) or (result and result.error or "Unknown")
				self:Print(string.format("|cFFFF6666[Queue] %s → FAIL: %s|r", apiName, errMsg))
			end
		else
			failed = failed + 1
			self:Print(string.format("|cFFFFFF00[Queue] API not found: %s|r", apiName))
		end
	end

	if queueId then
		self:MarkQueueProcessed(queueId)
		if self.db and self.db.profile then
			self.db.profile.apiTestQueueLastId = queueId
		end
	end

	-- Summary
	self:Print(string.format("|cFF00FF00[Queue] Completed: %d passed, %d failed. /reload to save.|r", passed, failed))
end

--------------------------------------------------------------------------------
-- Lua Eval Queue Processing (CLI-driven automation)
--------------------------------------------------------------------------------

function Mechanic:ProcessLuaEvalQueue()
	local target = _G.MECHANIC_LUA_TARGET
	if target == nil then
		target = _G.MECHANIC_DIAGNOSTIC_TARGET
	end
	local queue = _G.MECHANIC_LUA_QUEUE
	local queueId = _G.MECHANIC_LUA_QUEUE_ID

	-- Clear globals immediately so stale values are not re-read
	_G.MECHANIC_LUA_QUEUE = nil
	_G.MECHANIC_LUA_QUEUE_ID = nil
	_G.MECHANIC_LUA_TARGET = nil

	if not self:DiagnosticTargetMatches(target) then
		return
	end
	if not queue or #queue == 0 then
		return
	end
	if self:IsQueueProcessed(queueId) then
		return
	end

	-- Defer execution slightly to ensure everything is loaded
	C_Timer.After(0.5, function()
		self:ExecuteLuaEvalQueue(queue, target, queueId)
	end)
end

function Mechanic:ExecuteLuaEvalQueue(queue, target, queueId)
	if not self:DiagnosticTargetMatches(target) then return end
	if self:IsQueueProcessed(queueId) then return end
	local count = #queue
	self:Print(string.format("|cFF00FFFF[Lua Eval] Processing %d snippet(s) from CLI...|r", count))

	local lastRun = date("%Y-%m-%d %H:%M:%S")
	-- Initialize results storage
	local evaluation = {
		results = {},
		lastRun = lastRun,
		queueId = queueId,
	}

	local succeeded, failed = 0, 0

	for i, item in ipairs(queue) do
		local label = item.label or ("snippet_" .. i)
		local code = item.code

		if type(code) ~= "string" or code == "" then
			failed = failed + 1
			table.insert(evaluation.results, {
				label = label,
				success = false,
				error = "Empty code snippet",
				executedAt = lastRun,
			})
		else
			-- Try expression form first; fall back to statement chunk (e.g., x = 1)
			local func, compileErr = loadstring("return " .. code, label)
			if not func then
				func, compileErr = loadstring(code, label)
			end

			if not func then
				failed = failed + 1
				self:Print(string.format("|cFFFF6666[Lua Eval] %s → COMPILE ERROR: %s|r", label, describeValue(compileErr)))
				table.insert(evaluation.results, {
					label = label,
					success = false,
					error = "Compile error: " .. describeValue(compileErr),
					code = code,
					executedAt = lastRun,
				})
			else
				-- Execute in protected mode
				local ok, result = pcall(func)

				if ok then
					succeeded = succeeded + 1
					-- Serialize result for storage
					local resultStr = describeValue(result)
					local resultType = type(result)

					-- For tables, try to serialize more usefully
					if resultType == "table" and not (issecretvalue and issecretvalue(result)) then
						local parts = {}
						local tblCount = 0
						for k, v in pairs(result) do
							tblCount = tblCount + 1
							if tblCount <= 10 then
								table.insert(parts, describeValue(k) .. "=" .. describeValue(v))
							end
						end
						if tblCount > 10 then
							table.insert(parts, "...+" .. (tblCount - 10) .. " more")
						end
						resultStr = "{" .. table.concat(parts, ", ") .. "}"
					end

					self:Print(string.format("|cFF00FF00[Lua Eval] %s → %s|r", label, resultStr))
					table.insert(evaluation.results, {
						label = label,
						success = true,
						result = resultStr,
						resultType = resultType,
						code = code,
						executedAt = lastRun,
					})
				else
					failed = failed + 1
					self:Print(string.format("|cFFFF6666[Lua Eval] %s → RUNTIME ERROR: %s|r", label, describeValue(result)))
					table.insert(evaluation.results, {
						label = label,
						success = false,
						error = "Runtime error: " .. describeValue(result),
						code = code,
						executedAt = lastRun,
					})
				end
			end
		end
	end

	self.db.profile.luaEvalResults = evaluation
	self:MarkQueueProcessed(queueId, lastRun)

	-- Summary
	self:Print(string.format("|cFF00FFFF[Lua Eval] Completed: %d succeeded, %d failed. /reload to save.|r", succeeded, failed))
end
