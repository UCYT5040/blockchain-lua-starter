---@meta crypto

---@class CryptoModule
---@field SPECK_KEY_BYTES number
---@field SPECK_IV_BYTES number
---@field SALT_BYTES number
---@field BLAKE2S_DIGEST_BYTES number
---@field DEFAULT_KEY_DERIVATION_ROUNDS number
local crypto = {}

---@param x number
---@param n number
---@return number
function crypto.rotr32(x, n) end

---@param x number
---@param n number
---@return number
function crypto.rotl32(x, n) end

---@param str string
---@return number[]
function crypto.stringToBytes(str) end

---@param bytes number[]
---@return string
function crypto.bytesToString(bytes) end

---@param bytes number[]
---@return string
function crypto.bytesToHex(bytes) end

---@param hex string
---@return number[]
function crypto.hexToBytes(hex) end

---@param a string
---@param b string
---@return boolean
function crypto.constantTimeCompare(a, b) end

---@param byteCount number
---@return string
function crypto.generateRandomHex(byteCount) end

---@return string
function crypto.generateKey() end

---@return string
function crypto.generateIV() end

---@return string
function crypto.generateSalt() end

---@param dataBytes number[]
---@param keyHex string
---@param ivHex string
---@return number[]
function crypto.speckCTR(dataBytes, keyHex, ivHex) end

---@param input string|number[]
---@param keyHex? string
---@return string
function crypto.blake2s(input, keyHex) end

---@param passphrase string
---@param saltHex string
---@param rounds? number
---@return string
function crypto.deriveKey(passphrase, saltHex, rounds) end

---@param plaintext string
---@param keyHex string
---@param ivHex string
---@return string
function crypto.encryptText(plaintext, keyHex, ivHex) end

---@param ciphertextHex string
---@param keyHex string
---@param ivHex string
---@return string
function crypto.decryptText(ciphertextHex, keyHex, ivHex) end

return crypto
