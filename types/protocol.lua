---@meta protocol

---@alias PacketCategory 1|2|3|4

---@class PacketHeader
---@field v number
---@field category PacketCategory
---@field src string
---@field dst string
---@field nonce string
---@field ts number
---@field ttl number
---@field enc boolean

---@class EncryptedPayload
---@field ciphertext string
---@field iv string

---@class WirePacket
---@field header PacketHeader
---@field payload EncryptedPayload

---@class DirectMessagePayload
---@field contentType "text"|"json"|"binary"
---@field content string

---@class RPCRequestPayload
---@field action string
---@field params? table<string, any>

---@class RPCResponsePayload
---@field replyToNonce string
---@field success boolean
---@field data? any
---@field error? string

---@class ProtocolEngine
local ProtocolEngine = {}

---@param targetId string
---@param payload DirectMessagePayload
---@param keyHex string
---@return WirePacket
function ProtocolEngine:createDataPacket(targetId, payload, keyHex) end

---@class ProtocolModule
---@field PacketCategory { DATA: 1, REQUEST: 2, RESPONSE: 3, SIGNAL: 4 }
---@field ProtocolEngine ProtocolEngine
local protocol = {}

return protocol
