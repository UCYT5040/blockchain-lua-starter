# BlockChain Lua Starter

Starter template for writing ComputerCraft programs in Lua on BlockChain, complete with LuaLS (LuaCATS) type definitions and an optional single-file bundler.

## Running Directly

Copy `src/promises.lua` and `src/main.lua` onto an in-game BlockChain computer (into `/`), then run `main`.

## Bundling Into a Single File (Optional)

```bash
lua scripts/build.lua
```

This outputs a single self-contained `dist/main.lua` you can drag and drop onto any BlockChain computer or CraftOS-PC.

## Editor Types (LuaLS / LuaCATS)

`.luarc.json` points [LuaLS](https://luals.github.io/) (`sumneko.lua` in VS Code / Neovim) at `types/`:

- `types/client.lua` — `client` module (`connect`, `ClientAPI`, `SessionManager`, currency & autostart response shapes)
- `types/crypto.lua` — `crypto` module (`speckCTR`, `blake2s`, `encryptText`, `decryptText`, etc.)
- `types/protocol.lua` — `protocol` module (`PacketCategory`, `ProtocolEngine`, packet payload types)
- `types/craftos.lua` — CraftOS globals (`os`, `parallel`, `textutils`, `read`, `write`, `print`, etc.)

## Important Notes for BlockChain in Lua

- Top-level helpers in `require("client")` use dot calls: `client.connect()`.
- Instance methods on the returned `ClientAPI` object use colon calls: `api:listen()`, `api:getBalance()`, `api:sendP2P(...)`, `api:onP2PMessage(...)`, `api:onP2PRequest(...)`.
- Async `ClientAPI` methods return TSTL `__TS__Promise` objects whose `:then` passes `nil` as the first argument (`function(_, value)`). See `src/promises.lua` (`await_promise`).

## Testing

```bash
lua scripts/build.lua
luajit tests/run_tests.lua
lua tests/run_tests.lua
```
