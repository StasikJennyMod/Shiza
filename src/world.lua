-- Shiza v3 / world: fullbright, no fog, fov

local Util, Cfg = ...
local U = Util
local Lighting = game:GetService("Lighting")

local World = {}
local orig = nil

local FIELDS = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GlobalShadows", "FogEnd", "FogStart", "FogColor" }

local function snap()
    if orig then return end
    orig = {}
    for _, f in ipairs(FIELDS) do orig[f] = Lighting[f] end
end

local function unsnap()
    if not orig then return end
    for _, f in ipairs(FIELDS) do Lighting[f] = orig[f] end
    orig = nil
end

function World.Apply()
    local fb, nf = Cfg.fullbright, Cfg.nofog

    if not fb and not nf then
        unsnap()
    else
        snap()
        if fb then
            Lighting.Ambient = Color3.fromRGB(178, 178, 178)
            Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
            Lighting.Brightness = 2
            Lighting.ClockTime = 12
            Lighting.GlobalShadows = false
        else
            Lighting.Ambient = orig.Ambient
            Lighting.OutdoorAmbient = orig.OutdoorAmbient
            Lighting.Brightness = orig.Brightness
            Lighting.ClockTime = orig.ClockTime
            Lighting.GlobalShadows = orig.GlobalShadows
        end

        if nf then
            Lighting.FogEnd = 1e6
            Lighting.FogStart = 0
        else
            Lighting.FogEnd = orig.FogEnd
            Lighting.FogStart = orig.FogStart
            Lighting.FogColor = orig.FogColor
        end
    end

    local cam = workspace.CurrentCamera
    if cam then
        cam.FieldOfView = Cfg.fov_enabled and Cfg.fov_value or 70
    end
end

function World.Init(cfg)
    Cfg = cfg
    World.Apply()
    -- re-enforce in case game scripts overwrite lighting
    U.RunService.Heartbeat:Connect(function()
        if Cfg.fullbright and Lighting.Brightness < 2 then World.Apply() end
    end)
end

return World
