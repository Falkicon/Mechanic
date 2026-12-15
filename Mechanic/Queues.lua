-- Execution and acknowledgement of desktop Lua and API requests.
-- Shared evaluation, bounded serialization, target matching, and processed-queue
-- tracking live in !Mechanic/Bootstrap.lua (exported on _G.MechanicNS).
local _, ns = ...
local Mechanic = _G.Mechanic

local function getBootstrapNS()
	return _G.MechanicNS
end

local function describeValue(value)
	local bootstrapNS = getBootstrapNS()
	if bootstrapNS and bootstrapNS.DescribeValue then
		return bootstrapNS.DescribeValue(value)
	end
	if ns.DescribeValue then
		return ns.DescribeValue(value)
	end
	if issecretvalue and issecretvalue(value) then
		return "[secret]"
	end
	local ok, text = pcall(tostring, value)
	return ok and text or "[unprintable]"
end

local function consumeGlobalQueue(kind)
	local bootstrapNS = getBootstrapNS()
	if bootstrapNS and bootstrapNS.ConsumeGlobalQueue then
		return bootstrapNS.ConsumeGlobalQueue(kind)
	end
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

--------------------------------------------------------------------------------
-- Shared Queue Guards (delegated to !Mechanic bootstrap)
--------------------------------------------------------------------------------

function Mechanic:IsQueueProcessed(queueId)
	local bootstrapNS = getBootstrapNS()
	if bootstrapNS and bootstrapNS.IsQueueProcessed then
		return bootstrapNS.IsQueueProcessed(self.db and self.db.profile, queueId)
	end
	return false
end

function Mechanic:MarkQueueProcessed(queueId, timestamp)
	local bootstrapNS = getBootstrapNS()
	if bootstrapNS and bootstrapNS.MarkQueueProcessed then
		bootstrapNS.MarkQueueProcessed(self.db and self.db.profile, queueId, timestamp)
	end
end

--- Recheck identity after AceDB initialization and again at delayed execution.
function Mechanic:DiagnosticTargetMatches(target)
	if target == nil then
		target = _G.MECHANIC_DIAGNOSTIC_TARGET
	end
	local bootstrapNS = getBootstrapNS()
	if bootstrapNS and bootstrapNS.TargetMatches and bootstrapNS.ResolveIdentity then
		local character = bootstrapNS.ResolveIdentity()
		local profile = self.db and self.db.GetCurrentProfile and self.db:GetCurrentProfile()
		return bootstrapNS.TargetMatches(target, character, profile)
	end
	-- Fail closed for any targeted request if bootstrap helpers are unavailable.
	return target == nil
end

--------------------------------------------------------------------------------
-- API Test Queue Processing (CLI-driven automation)
--------------------------------------------------------------------------------

function Mechanic:ProcessAPITestQueue()
	local queue, queueId, target = consumeGlobalQueue("API")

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
	for _, item in ipairs(queue) do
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
				local errMsg = not success and describeValue(result) or (result and result.error or "Unknown")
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
	local queue, queueId, target = consumeGlobalQueue("LUA")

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

	local bootstrapNS = getBootstrapNS()
	if not (bootstrapNS and bootstrapNS.EvaluateLuaQueue) then
		self:Print("|cFFFF6666[Lua Eval] Bootstrap queue executor not loaded|r")
		return
	end

	local count = #queue
	self:Print(string.format("|cFF00FFFF[Lua Eval] Processing %d snippet(s) from CLI...|r", count))

	local evaluation, succeeded, failed = bootstrapNS.EvaluateLuaQueue(
		queue,
		queueId,
		nil,
		function(entry, status, detail)
			if status == "compile" then
				self:Print(string.format("|cFFFF6666[Lua Eval] %s → COMPILE ERROR: %s|r", entry.label, detail))
			elseif status == "ok" then
				self:Print(string.format("|cFF00FF00[Lua Eval] %s → %s|r", entry.label, entry.result))
			elseif status == "runtime" then
				self:Print(string.format("|cFFFF6666[Lua Eval] %s → RUNTIME ERROR: %s|r", entry.label, detail))
			end
		end
	)

	if self.db and self.db.profile then
		self.db.profile.luaEvalResults = evaluation
	end
	self:MarkQueueProcessed(queueId, evaluation.lastRun)

	-- Summary
	self:Print(string.format("|cFF00FFFF[Lua Eval] Completed: %d succeeded, %d failed. /reload to save.|r", succeeded, failed))
end
