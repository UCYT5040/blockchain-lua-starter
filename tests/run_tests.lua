-- Automated runtime test for both src/main.lua and bundled dist/main.lua
-- under a ComputerCraft + BlockChain mock matching cc/dist/client.lua.

local orig_print = print
local orig_package_path = package.path

local function assert_eq(actual, expected, label)
	if actual ~= expected then
		error(string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)), 2)
	end
end

local function assert_true(cond, label)
	if not cond then
		error("Assertion failed: " .. label, 2)
	end
end

local function make_resolved_promise(value)
	local p = {}
	p["then"] = function(self, onFulfilled, _onRejected)
		if onFulfilled then
			local ok, next_val = pcall(onFulfilled, nil, value)
			if not ok then
				return make_resolved_promise(nil)
			end
			return make_resolved_promise(next_val)
		end
		return self
	end
	function p:catch(_onRejected)
		return self
	end
	return p
end

local function run_scenario(entry_path, use_src_path)
	local printed = {}
	local calls = {
		connect = 0,
		listen = 0,
		getBalance = 0,
		sendP2P = {},
		requestP2P = {},
		transfer = {}
	}
	local input_queue = {
		"balance",
		"send peer-2 hello lua",
		"ping peer-2",
		"pay peer-3 30 coffee",
		"quit"
	}
	local input_index = 0
	local clock_time = 0
	local registered_p2p_msg = nil
	local registered_p2p_req = nil

	package.loaded["client"] = nil
	package.loaded["promises"] = nil
	package.preload["promises"] = nil
	package.path = use_src_path and ("src/?.lua;" .. orig_package_path) or ""

	_G.os = {
		clock = function()
			return clock_time
		end,
		sleep = function(dt)
			clock_time = clock_time + (dt or 0.05)
		end,
		computerID = function()
			return 17
		end
	}

	_G.print = function(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		printed[#printed + 1] = table.concat(parts, "\t")
	end

	_G.printError = function(...)
		_G.print(...)
	end

	_G.write = function(_text) end

	_G.read = function()
		input_index = input_index + 1
		return input_queue[input_index] or "quit"
	end

	_G.parallel = {
		waitForAny = function(...)
			local fns = { ... }
			local co_listen = coroutine.create(fns[1])
			local co_repl = coroutine.create(fns[2])

			local ok1, err1 = coroutine.resume(co_listen)
			assert_true(ok1, "listener coroutine failed: " .. tostring(err1))
			assert_true(registered_p2p_msg ~= nil, "onP2PMessage callback should be registered")
			assert_true(registered_p2p_req ~= nil, "onP2PRequest callback should be registered")

			registered_p2p_msg("peer-8", { contentType = "text", content = "lua msg!" })
			local ping_reply = registered_p2p_req("peer-8", "ping", { ts = 456 })
			assert_eq(ping_reply.pong, true, "ping reply pong")
			assert_eq(ping_reply.computerId, 17, "ping reply computerId")

			local ok2, err2 = coroutine.resume(co_repl)
			assert_true(ok2, "repl coroutine failed: " .. tostring(err2))
		end
	}

	local ClientAPI = {}
	ClientAPI.__index = ClientAPI

	function ClientAPI:onP2PMessage(handler)
		registered_p2p_msg = handler
	end

	function ClientAPI:onP2PRequest(handler)
		registered_p2p_req = handler
	end

	function ClientAPI:listen()
		calls.listen = calls.listen + 1
		coroutine.yield()
	end

	function ClientAPI:getBalance()
		calls.getBalance = calls.getBalance + 1
		return make_resolved_promise(200)
	end

	function ClientAPI:sendP2P(peerId, content)
		calls.sendP2P[#calls.sendP2P + 1] = { peerId = peerId, content = content }
		return make_resolved_promise(nil)
	end

	function ClientAPI:requestP2P(peerId, action, params)
		calls.requestP2P[#calls.requestP2P + 1] = { peerId = peerId, action = action, params = params }
		return make_resolved_promise({ pong = true, computerId = 88 })
	end

	function ClientAPI:transfer(toClientId, amount, note)
		calls.transfer[#calls.transfer + 1] = {
			toClientId = toClientId,
			amount = amount,
			note = note
		}
		return make_resolved_promise({ success = true })
	end

	package.preload["client"] = function()
		return {
			connect = function(options)
				assert_true(options == nil or type(options) == "table", "connect must not receive self")
				calls.connect = calls.connect + 1
				return setmetatable({}, ClientAPI)
			end
		}
	end

	local chunk, load_err = loadfile(entry_path)
	assert_true(chunk ~= nil, "Failed to load " .. entry_path .. ": " .. tostring(load_err))
	chunk()

	assert_eq(calls.connect, 1, entry_path .. " connect count")
	assert_eq(calls.listen, 1, entry_path .. " listen count")
	assert_eq(calls.getBalance, 2, entry_path .. " getBalance count")
	assert_eq(#calls.sendP2P, 1, entry_path .. " sendP2P count")
	assert_eq(calls.sendP2P[1].content, "hello lua", entry_path .. " sendP2P message")
	assert_eq(#calls.requestP2P, 1, entry_path .. " requestP2P count")
	assert_eq(calls.requestP2P[1].action, "ping", entry_path .. " requestP2P action")
	assert_eq(#calls.transfer, 1, entry_path .. " transfer count")
	assert_eq(calls.transfer[1].amount, 30, entry_path .. " transfer amount")
	assert_eq(calls.transfer[1].note, "coffee", entry_path .. " transfer note")

	local output = table.concat(printed, "\n")
	assert_true(output:find("Balance: 200 currency", 1, true) ~= nil, entry_path .. " balance output")
	assert_true(output:find("[P2P peer-8] (text) lua msg!", 1, true) ~= nil, entry_path .. " P2P output")
	assert_true(output:find("Pong from peer-2 (computer #88)", 1, true) ~= nil, entry_path .. " pong output")
	assert_true(output:find("Transferred 30 currency to peer-3.", 1, true) ~= nil, entry_path .. " pay output")
	assert_true(output:find("Goodbye!", 1, true) ~= nil, entry_path .. " quit output")
end

run_scenario("src/main.lua", true)
run_scenario("dist/main.lua", false)

print = orig_print
package.path = orig_package_path
print("ALL_LUA_STARTER_TESTS_PASSED")
