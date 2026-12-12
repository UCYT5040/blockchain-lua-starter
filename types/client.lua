---@meta client

---@class TSPromise<T>
---@field ["then"] fun(self: TSPromise<any>, onFulfilled?: (fun(_: nil, value: any): any), onRejected?: (fun(_: nil, err: any): any)): TSPromise<any>
---@field catch fun(self: TSPromise<any>, onRejected: fun(_: nil, err: any): any): TSPromise<any>
---@field finally fun(self: TSPromise<any>, onFinally: fun(_: nil): nil): TSPromise<any>

---@class SessionEntry
---@field sessionKey string
---@field expiresAt number|nil

---@class SessionManager
local SessionManager = {}

---@param peerId string
---@param sessionKey string
---@param ttlMs? number
function SessionManager:setSessionKey(peerId, sessionKey, ttlMs) end

---@param peerId string
---@return string|nil
function SessionManager:getSessionKey(peerId) end

---@param peerId string
---@return boolean
function SessionManager:hasSession(peerId) end

---@param peerId string
---@return boolean
function SessionManager:isExpired(peerId) end

---@param peerId string
function SessionManager:removeSession(peerId) end

---@class StoredClientConfig
---@field clientId string
---@field masterKeyEncrypted string
---@field serverAddress string
---@field salt string
---@field iv string
---@field mac string

---@class RuntimeClientConfig
---@field clientId string
---@field serverAddress string
---@field masterKey string
---@field masterKeyEncrypted string|nil
---@field salt string|nil
---@field iv string|nil
---@field mac string|nil

---@class ConnectOptions
---@field terminal? table
---@field password? string
---@field serverAddress? string
---@field allowRegister? boolean

---@class CurrencyTransaction
---@field transactionId string
---@field note string
---@field fromName string|nil
---@field toName string|nil
---@field fromSlackId string
---@field toSlackId string
---@field amount number
---@field needsAuth boolean
---@field authorized boolean
---@field processed boolean
---@field createdAt string

---@class CurrencyListResponse
---@field balance number
---@field transactions CurrencyTransaction[]

---@class CurrencyActionResult
---@field success? boolean
---@field error? string

---@class AutostartListResponse
---@field computerIds number[]
---@field maxComputers number

---@class AutostartActionResult
---@field success boolean
---@field computerIds? number[]
---@field maxComputers? number
---@field error? string

---@class ClientAPI
local ClientAPI = {}

---@return SessionManager
function ClientAPI:getSessionManager() end

---@param handler fun(src: string, action: string, params: table<string, any>): any
function ClientAPI:onP2PRequest(handler) end

---@param handler fun(src: string, payload: DirectMessagePayload)
function ClientAPI:onP2PMessage(handler) end

---@param peerId string
---@return TSPromise<string>
function ClientAPI:establishP2PSession(peerId) end

function ClientAPI:listen() end

---@param action string
---@param params? table<string, any>
---@return TSPromise<any>
function ClientAPI:request(action, params) end

---@param peerId string
---@param action string
---@param params? table<string, any>
---@return TSPromise<any>
function ClientAPI:requestP2P(peerId, action, params) end

---@param peerId string
---@param content string|DirectMessagePayload
---@return TSPromise<nil>
function ClientAPI:sendP2P(peerId, content) end

---@return TSPromise<CurrencyListResponse>
function ClientAPI:listCurrency() end

---@return TSPromise<number>
function ClientAPI:getBalance() end

---@param toClientId string
---@param amount number
---@param note? string
---@return TSPromise<CurrencyActionResult>
function ClientAPI:transfer(toClientId, amount, note) end

---@param toClientId string
---@param amount number
---@param note? string
---@param fromClientId? string
---@return TSPromise<CurrencyActionResult>
function ClientAPI:createTransaction(toClientId, amount, note, fromClientId) end

---@param transactionId string
---@return TSPromise<CurrencyActionResult>
function ClientAPI:authorizeTransaction(transactionId) end

---@param transactionId string
---@return TSPromise<CurrencyActionResult>
function ClientAPI:processTransaction(transactionId) end

---@return TSPromise<AutostartListResponse>
function ClientAPI:listAutostart() end

---@param computerId? number
---@return TSPromise<AutostartActionResult>
function ClientAPI:registerAutostart(computerId) end

---@param computerId? number
---@return TSPromise<AutostartActionResult>
function ClientAPI:unregisterAutostart(computerId) end

---@class ClientModule
---@field REGISTRATION_SITE string
local client = {}

---@return boolean
function client.hasConfig() end

---@return StoredClientConfig|nil
function client.loadConfig() end

---@param config StoredClientConfig
function client.saveConfig(config) end

---@param terminal? table
---@param password? string
---@return RuntimeClientConfig|nil
function client.getRuntimeConfig(terminal, password) end

---@param config RuntimeClientConfig
---@param terminal? table
---@param password? string
function client.saveRuntimeConfig(config, terminal, password) end

---@param terminal? table
---@return RuntimeClientConfig|nil
function client.unlockConfig(terminal) end

---@param terminal? table
---@return RuntimeClientConfig|nil
function client.registerConfig(terminal) end

---@param options? ConnectOptions
---@return ClientAPI
function client.connect(options) end

client.SessionManager = SessionManager
client.ClientAPI = ClientAPI

return client
