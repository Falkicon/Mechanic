-- Shared offline queue round-trip contract for both !Mechanic/Bootstrap.lua
-- and Mechanic/Queues.lua. Each entry point supplies a small adapter that runs
-- a Lua queue under the given target/queueId/identity and returns the saved
-- profile table where luaEvalResults and processedQueueIds are written.
--
-- Adapter contract:
--   run(opts) -> savedProfileDB
--     opts = {
--       queue = { ... },
--       queueId = string or nil,
--       target = any (optional),
--       useDiagnosticTarget = boolean (optional; sets MECHANIC_DIAGNOSTIC_TARGET instead of MECHANIC_LUA_TARGET),
--       character = string or nil (player name; nil simulates unknown identity),
--       realm = string or nil (defaults to "Realm" when character is set),
--       profile = string (active profile name, defaults to "Default"),
--       resetDB = boolean (optional; start with fresh profile state),
--       evictWith = number (optional; mark N synthetic api-* IDs processed before running),
--     }
--   markProcessed(db, queueId, timestamp) -> marks a queueId processed on db

local function countChar(text, ch)
	local count = 0
	for _ in text:gmatch(ch) do
		count = count + 1
	end
	return count
end

local function makeSizedTableSnippet(n)
	local parts = {}
	for i = 1, n do
		parts[#parts + 1] = "k" .. i .. "=" .. i
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

return function(name, adapter)
	local function fail(msg)
		error("[" .. name .. "] " .. msg, 2)
	end
	local function check(cond, msg)
		if not cond then
			fail(msg)
		end
	end

	local prevSecret = _G.issecretvalue
	local prevSideEffect = _G.ROUNDTRIP_SIDE_EFFECT
	local prevSecretVal = _G.ROUNDTRIP_SECRET

	local ok, err = pcall(function()
		_G.ROUNDTRIP_SECRET = "s3cret-roundtrip"
		_G.issecretvalue = function(value)
			return value == _G.ROUNDTRIP_SECRET
		end
		_G.ROUNDTRIP_SIDE_EFFECT = 0

		local queue = {
			{ label = "duplicate", code = "1 + 2" },
			{ label = "duplicate", code = "false" },
			{ label = "stmt", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 1" },
			{ label = "cycle", code = "local t = {}; t.self = t; return t" },
			{ label = "ten_keys", code = makeSizedTableSnippet(10) },
			{ label = "many_keys", code = makeSizedTableSnippet(25) },
			{ label = "fn", code = "function() end" },
			{ label = "secret", code = "ROUNDTRIP_SECRET" },
			{
				label = "hostile_table",
				code = "{setmetatable({}, {__tostring = function() error('no') end})}",
			},
			{
				label = "hostile_error",
				code = "error(setmetatable({}, {__tostring = function() error('no') end}))",
			},
			{ label = "runtime_error", code = "error('expected')" },
			{ label = "compile_error", code = "local =" },
			{ label = "empty", code = "" },
			{ label = "invalid" },
			{ code = "40 + 2" },
		}

		-- 1. Core evaluation + bounded serialization round trip (matching target)
		local matchingTarget = { character = "Player - Realm", profile = "Default" }
		local db = adapter.run({
			queue = queue,
			queueId = "rt-lua-1",
			target = matchingTarget,
			character = "Player",
			realm = "Realm",
			profile = "Default",
			resetDB = true,
		})

		check(_G.MECHANIC_LUA_QUEUE == nil, "MECHANIC_LUA_QUEUE must be consumed")
		check(_G.MECHANIC_LUA_QUEUE_ID == nil, "MECHANIC_LUA_QUEUE_ID must be consumed")
		check(_G.MECHANIC_LUA_TARGET == nil, "MECHANIC_LUA_TARGET must be consumed")

		local saved = db and db.luaEvalResults
		check(type(saved) == "table", "luaEvalResults envelope must be saved")
		check(saved.lastRun == date(), "lastRun must match date()")
		check(saved.queueId == "rt-lua-1", "queueId must be preserved on envelope")
		check(type(saved.results) == "table" and #saved.results == #queue, "all snippet results must be recorded in order")

		-- Expression + duplicate label order
		local r1 = saved.results[1]
		check(r1.label == "duplicate" and r1.success == true and r1.result == "3" and r1.resultType == "number",
			"first duplicate expression result mismatch")
		check(r1.code == "1 + 2" and r1.executedAt == date(), "result metadata mismatch")

		-- False boolean result (must not be dropped as falsy)
		local r2 = saved.results[2]
		check(r2.label == "duplicate" and r2.success == true and r2.result == "false" and r2.resultType == "boolean",
			"second duplicate boolean result mismatch")

		-- Statement fallback
		local r3 = saved.results[3]
		check(r3.success == true and r3.result == "nil" and r3.resultType == "nil", "statement snippet must succeed")
		check(_G.ROUNDTRIP_SIDE_EFFECT == 1, "statement snippet must execute once")

		-- Cyclic table serialized safely as string
		local r4 = saved.results[4]
		check(r4.success == true and r4.resultType == "table" and type(r4.result) == "string",
			"cyclic table must serialize to a string")
		check(r4.result:find("self=", 1, true) ~= nil, "cyclic table serialization must include self key")

		-- Exact 10-entry table: all 10 entries, no truncation marker
		local r5 = saved.results[5]
		check(r5.success == true and r5.resultType == "table" and type(r5.result) == "string",
			"10-entry table must serialize to a string")
		check(countChar(r5.result, "=") == 10, "10-entry table must serialize all 10 entries: " .. tostring(r5.result))
		check(r5.result:sub(-5) ~= ", ...}", "10-entry table must not be truncated: " .. tostring(r5.result))

		-- Bounded serialization: 25-entry table stops at 10 entries + "..."
		local r6 = saved.results[6]
		check(r6.success == true and r6.resultType == "table" and type(r6.result) == "string",
			"25-entry table must serialize to a string")
		check(countChar(r6.result, "=") == 10, "large table must be bounded to 10 entries: " .. tostring(r6.result))
		check(r6.result:sub(-6) == ", ...}", "large table must end with bounded ', ...}': " .. tostring(r6.result))

		-- Function return serialized safely as string
		local r7 = saved.results[7]
		check(r7.success == true and r7.resultType == "function" and type(r7.result) == "string",
			"function return must serialize to a string")

		-- Secret value masked
		local r8 = saved.results[8]
		check(r8.success == true and r8.result == "[secret]", "secret value must serialize as [secret]")

		-- Hostile __tostring inside table
		local r9 = saved.results[9]
		check(r9.success == true and r9.result == "{1=[unprintable]}",
			"hostile __tostring in table must serialize as [unprintable], got: " .. tostring(r9.result))

		-- Hostile __tostring thrown as runtime error
		local r10 = saved.results[10]
		check(r10.success == false and r10.error == "Runtime error: [unprintable]",
			"hostile runtime error mismatch: " .. tostring(r10.error))

		-- Normal runtime error
		local r11 = saved.results[11]
		check(r11.success == false and type(r11.error) == "string"
			and r11.error:sub(1, 15) == "Runtime error: "
			and r11.error:find("expected", 1, true) ~= nil,
			"runtime error format mismatch: " .. tostring(r11.error))

		-- Compile error
		local r12 = saved.results[12]
		check(r12.success == false and type(r12.error) == "string"
			and r12.error:sub(1, 15) == "Compile error: ",
			"compile error format mismatch: " .. tostring(r12.error))

		-- Empty and missing code
		local r13 = saved.results[13]
		check(r13.success == false and r13.error == "Empty or invalid code snippet" and r13.code == "",
			"empty code error mismatch: " .. tostring(r13.error))
		local r14 = saved.results[14]
		check(r14.success == false and r14.error == "Empty or invalid code snippet",
			"invalid code error mismatch: " .. tostring(r14.error))

		-- Default label when omitted
		local r15 = saved.results[15]
		check(r15.label == "snippet_15" and r15.success == true and r15.result == "42",
			"default label mismatch: " .. tostring(r15.label))

		-- 2. Processed queue deduplication (same queueId must not re-run)
		adapter.run({
			queue = { { label = "replay", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 10" } },
			queueId = "rt-lua-1",
			target = matchingTarget,
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 1, "already-processed queueId must not re-run")

		-- 3. Last Lua acknowledgement survives >50 history churn in processedQueueIds
		for i = 1, 55 do
			adapter.markProcessed(db, "api-churn-" .. i, "2026-09-06 12:00:00")
		end
		check(db.processedQueueIds["rt-lua-1"] == nil, "history churn must evict rt-lua-1 from processedQueueIds")
		adapter.run({
			queue = { { label = "replay2", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 10" } },
			queueId = "rt-lua-1",
			target = matchingTarget,
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 1, "last luaEvalResults.queueId must survive processedQueueIds eviction")

		-- 4. New queueId runs normally
		adapter.run({
			queue = { { label = "next", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 1" } },
			queueId = "rt-lua-2",
			target = matchingTarget,
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2 and db.luaEvalResults.queueId == "rt-lua-2",
			"new queueId must execute normally")

		-- 5. Character, profile, unknown identity, and malformed target guards
		adapter.run({
			queue = { { label = "wrong_char", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 100" } },
			queueId = "rt-lua-3",
			target = { character = "Other - Realm", profile = "Default" },
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2, "wrong character must be blocked")

		adapter.run({
			queue = { { label = "wrong_profile", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 100" } },
			queueId = "rt-lua-4",
			target = { character = "Player - Realm", profile = "Raid" },
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2, "wrong profile must be blocked")

		adapter.run({
			queue = { { label = "unknown_id", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 100" } },
			queueId = "rt-lua-5",
			target = { character = "Player - Realm", profile = "Default" },
			character = nil,
			realm = nil,
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2, "unknown identity must fail closed")

		adapter.run({
			queue = { { label = "bad_target", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 100" } },
			queueId = "rt-lua-6",
			target = "not-a-table",
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2, "string target must fail closed")

		adapter.run({
			queue = { { label = "false_target", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 100" } },
			queueId = "rt-lua-7",
			target = false,
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 2, "boolean false target must fail closed")

		-- 6. Fallback to MECHANIC_DIAGNOSTIC_TARGET when MECHANIC_LUA_TARGET is nil
		adapter.run({
			queue = { { label = "diag_fallback", code = "ROUNDTRIP_SIDE_EFFECT = ROUNDTRIP_SIDE_EFFECT + 1" } },
			queueId = "rt-lua-8",
			target = matchingTarget,
			useDiagnosticTarget = true,
			character = "Player",
			realm = "Realm",
			profile = "Default",
		})
		check(_G.ROUNDTRIP_SIDE_EFFECT == 3 and db.luaEvalResults.queueId == "rt-lua-8",
			"MECHANIC_DIAGNOSTIC_TARGET fallback must match")
	end)

	_G.issecretvalue = prevSecret
	_G.ROUNDTRIP_SIDE_EFFECT = prevSideEffect
	_G.ROUNDTRIP_SECRET = prevSecretVal

	if not ok then
		error(err, 0)
	end
end
