-- Shiza v7 / world: fullbright, no fog, camera FOV override (re-applied every frame)

local Util, Cfg = ...
local U = Util
local Lighting = game:GetService("Lighting")
local RunService = U.RunService

local World = {}

local snap = nil      -- lighting snapshot taken when a feature first turns on
local active = false  -- true while fullbright or nofog is on
local origFov = nil
local fovOn = false

local FB_FIELDS = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "TimeOfDay", "GlobalShadows" }
local FOG_FIELDS = { "FogEnd", "FogStart" }

local function atmosphere()
    local ok, a = pcall(function() return Lighting:FindFirstChildOfClass("Atmosphere") end)
    if ok then return a end
    return nil
end

local function takeSnap()
    if snap then return end
    snap = {}
    for _, f in ipairs(FB_FIELDS) do snap[f] = Lighting[f] end
    for _, f in ipairs(FOG_FIELDS) do snap[f] = Lighting[f] end
    local a = atmosphere()
    if a then
        local ok, d = pcall(function() return a.Density end)
        if ok then snap.AtmoDensity = d end
    end
end

local function applyFB()
    Lighting.Ambient = Color3.fromRGB(180, 180, 180)
    Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
    Lighting.Brightness = 2
    Lighting.ClockTime = 12
    pcall(function() Lighting.TimeOfDay = "12:00:00" end)
    Lighting.GlobalShadows = false
    local a = atmosphere()
    if a then pcall(function() a.Density = 0 end) end
end

local function restoreFB()
    if not snap then return end
    for _, f in ipairs(FB_FIELDS) do
        if snap[f] ~= nil then Lighting[f] = snap[f] end
    end
    local a = atmosphere()
    if a and snap.AtmoDensity ~= nil then pcall(function() a.Density = snap.AtmoDensity end) end
end

local function applyFog()
    Lighting.FogEnd = 1e7
    Lighting.FogStart = 0
end

local function restoreFog()
    if not snap then return end
    for _, f in ipairs(FOG_FIELDS) do
        if snap[f] ~= nil then Lighting[f] = snap[f] end
    end
end

local function applyFOV()
    local cam = workspace.CurrentCamera
    if not cam then return end
    if Cfg.fov_enabled then
        if not fovOn then
            fovOn = true
            origFov = cam.FieldOfView
        end
        if math.abs(cam.FieldOfView - Cfg.fov_value) > 0.01 then
            cam.FieldOfView = Cfg.fov_value
        end
    elseif fovOn then
        fovOn = false
        if origFov then cam.FieldOfView = origFov end
        origFov = nil
    end
end

-- called on any toggle change
function World.Apply()
    local want = Cfg.fullbright or Cfg.nofog
    if want and not active then
        active = true
        takeSnap()
    end

    if Cfg.fullbright then applyFB() elseif active then restoreFB() end
    if Cfg.nofog then applyFog() elseif active then restoreFog() end

    if not want and active then
        active = false
        snap = nil
    end

    applyFOV()
end

function World.Init(cfg)
    Cfg = cfg
    World.Apply()
    -- enforce every frame: game lighting/day-night scripts overwrite these
    RunService.Heartbeat:Connect(function()
        if Cfg.fullbright then applyFB() end
        if Cfg.nofog then applyFog() end
        if Cfg.fov_enabled then applyFOV() end
    end)
end

function World.Destroy()
    Cfg.fullbright = false
    Cfg.nofog = false
    Cfg.fov_enabled = false
    World.Apply()
end

return World
