local client = require("client")
local promises = require("promises")

local await_promise = promises.await_promise
local format_error = promises.format_error

local function print_help()
	print("Commands:")
	print("  balance                     Show your currency balance")
	print("  send <peerId> <message>     Send an encrypted P2P message")
	print("  ping <peerId>               Send an encrypted P2P ping RPC")
	print("  pay <clientId> <amt> [note] Transfer currency to a client")
	print("  help                        Show this help message")
	print("  quit                        Exit the program")
end

---@param input string|nil
---@return string
local function trim(input)
	if not input then
		return ""
	end
	return (input:gsub("^%s+", ""):gsub("%s+$", ""))
end

---@param input string
---@return string[]
local function split_tokens(input)
	local tokens = {}
	for token in input:gmatch("%S+") do
		tokens[#tokens + 1] = token
	end
	return tokens
end

local function main()
	local ok_connect, api_or_err = pcall(client.connect)
	if not ok_connect then
		printError("Failed to connect: " .. format_error(api_or_err))
		return
	end

	---@type ClientAPI
	local api = api_or_err
	print("Connected on computer #" .. tostring(os.computerID()) .. ".")

	api:onP2PMessage(function(src, payload)
		print(
			string.format(
				"\n[P2P %s] (%s) %s",
				tostring(src),
				tostring(payload.contentType),
				tostring(payload.content)
			)
		)
	end)

	api:onP2PRequest(function(src, action, params)
		if action == "ping" then
			return {
				pong = true,
				computerId = os.computerID()
			}
		end
		print("\n[RPC " .. tostring(src) .. "] Unhandled action: " .. tostring(action))
		return {
			ok = false,
			error = "Unknown action: " .. tostring(action),
			receivedParams = params
		}
	end)

	local function run_repl()
		local ok_init, init_bal = await_promise(api:getBalance())
		if ok_init then
			print("Balance: " .. tostring(init_bal) .. " currency")
		else
			print("Warning: could not fetch initial balance (" .. tostring(init_bal) .. ")")
		end

		print_help()

		while true do
			write("> ")
			local line = trim(read())
			if line ~= "" then
				local parts = split_tokens(line)
				local cmd = string.lower(parts[1])

				if cmd == "quit" or cmd == "exit" then
					print("Goodbye!")
					return
				elseif cmd == "help" then
					print_help()
				elseif cmd == "balance" then
					local ok, balance = await_promise(api:getBalance())
					if ok then
						print("Balance: " .. tostring(balance) .. " currency")
					else
						print("Error: " .. tostring(balance))
					end
				elseif cmd == "send" then
					local peer_id = parts[2]
					local message = table.concat(parts, " ", 3)
					if not peer_id or message == "" then
						print("Usage: send <peerId> <message>")
					else
						local ok, err = await_promise(api:sendP2P(peer_id, message))
						if ok then
							print("Sent message to " .. peer_id .. ".")
						else
							print("Error: " .. tostring(err))
						end
					end
				elseif cmd == "ping" then
					local peer_id = parts[2]
					if not peer_id then
						print("Usage: ping <peerId>")
					else
						local ok, res = await_promise(
							api:requestP2P(peer_id, "ping", { fromComputerId = os.computerID() })
						)
						if ok then
							if type(res) == "table" and res.pong then
								print("Pong from " .. peer_id .. " (computer #" .. tostring(res.computerId or "?") .. ")")
							else
								print("Ping response from " .. peer_id)
							end
						else
							print("Error: " .. tostring(res))
						end
					end
				elseif cmd == "pay" then
					local target_id = parts[2]
					local amount = tonumber(parts[3] or "")
					local note = table.concat(parts, " ", 4)
					if not target_id or not amount or amount <= 0 then
						print("Usage: pay <clientId> <amount> [note]")
					else
						local ok, res = await_promise(api:transfer(target_id, amount, note ~= "" and note or nil))
						if not ok then
							print("Error: " .. tostring(res))
						elseif type(res) == "table" and res.success then
							print("Transferred " .. tostring(amount) .. " currency to " .. target_id .. ".")
						elseif type(res) == "table" and res.error then
							print("Transfer failed: " .. tostring(res.error))
						else
							print("Transfer failed.")
						end
					end
				else
					print('Unknown command "' .. cmd .. '". Type "help" for a list of commands.')
				end
			end
		end
	end

	parallel.waitForAny(function()
		api:listen()
	end, run_repl)
end

main()
