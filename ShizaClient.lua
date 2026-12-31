--[[
    ShizaClient — loader
    Executor: Delta / syn-compatible
    Entry:    loadstring(game:HttpGet("<raw>/ShizaClient.lua"))()
--]]

local BASE = (getgenv and getgenv().SHIZA_BASE)
    or "https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/"

if getgenv then getgenv().SHIZA_BASE = BASE end

local ok, err = pcall(function()
    local src = game:HttpGet(BASE .. "src/init.lua")
    local chunk = assert(loadstring(src, "=ShizaInit"))
    return chunk()
end)

if not ok then
    warn("[Shiza] init failed: " .. tostring(err))
end
