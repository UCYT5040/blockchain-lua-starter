---@meta craftos

---@class CraftOS.OS
os = {}

---@return number
function os.clock() end

---@param time number
function os.sleep(time) end

---@return number
function os.computerID() end

---@class CraftOS.Parallel
parallel = {}

---@param ... fun()
function parallel.waitForAny(...) end

---@param ... fun()
function parallel.waitForAll(...) end

---@class CraftOS.TextUtils
textutils = {}

---@param value any
---@return string
function textutils.serialiseJSON(value) end

---@param json string
---@return any
function textutils.unserialiseJSON(json) end

---@param ... any
function print(...) end

---@param ... any
function printError(...) end

---@param text string
function write(text) end

---@param replaceChar? string
---@return string
function read(replaceChar) end

---@param time number
function sleep(time) end
