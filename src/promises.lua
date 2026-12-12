local M = {}

---@param err any
---@return string
function M.format_error(err)
	if type(err) == "string" then
		return err
	end
	if type(err) == "table" and type(err.message) == "string" then
		return err.message
	end
	return tostring(err)
end

---Polls a TSTL Promise returned by `client` until it settles or `timeout_seconds` elapses.
---Note: TSTL's `__TS__Promise:then` invokes callbacks as `fn(nil, value)` / `fn(nil, err)`.
---@generic T
---@param promise TSPromise<T>
---@param timeout_seconds? number
---@return boolean ok
---@return T|string result_or_error
function M.await_promise(promise, timeout_seconds)
	local timeout = timeout_seconds or 10
	local done = false
	local ok = false
	local result = "Request timed out"

	promise["then"](
		promise,
		function(_, value)
			ok = true
			result = value
			done = true
		end,
		function(_, err)
			ok = false
			result = M.format_error(err)
			done = true
		end
	)

	local deadline = os.clock() + timeout
	while not done and os.clock() < deadline do
		os.sleep(0.05)
	end

	return ok, result
end

return M
