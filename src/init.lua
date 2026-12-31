-- Shiza v3 / init

local BASE = (getgenv and getgenv().SHIZA_BASE)
    or "https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/"

local function fetch(name)
    local src = game:HttpGet(BASE .. "src/" .. name .. ".lua")
    return assert(loadstring(src, "=Shiza_" .. name))
end

local U = fetch("util")()
local Cfg = fetch("config")()
local GuiLib = fetch("gui")()
local Esp = fetch("esp")(U, Cfg)
local Aim = fetch("aimbot")(U, Cfg)
local Misc = fetch("misc")(U, Cfg)
local World = fetch("world")(U, Cfg)

local RunService, UIS = U.RunService, U.UIS

-- ============ GUI ============
local Win = GuiLib.new(Cfg)
Win:FloatButton()

-- Visuals
local tv = Win:Tab("Visuals")
Win:Section(tv, "ESP")
Win:Toggle(tv, "ESP Master", Cfg.esp, function(v) Cfg.esp = v end)
Win:Toggle(tv, "Box", Cfg.esp_box, function(v) Cfg.esp_box = v end)
Win:Toggle(tv, "Fill", Cfg.esp_fill, function(v) Cfg.esp_fill = v end)
Win:Toggle(tv, "Health Bar", Cfg.esp_health, function(v) Cfg.esp_health = v end)
Win:Toggle(tv, "Name", Cfg.esp_name, function(v) Cfg.esp_name = v end)
Win:Toggle(tv, "Distance", Cfg.esp_distance, function(v) Cfg.esp_distance = v end)
Win:Toggle(tv, "Tracer", Cfg.esp_tracer, function(v) Cfg.esp_tracer = v end)
Win:Toggle(tv, "Tracer From Bottom", Cfg.esp_tracer_bottom, function(v) Cfg.esp_tracer_bottom = v end)
Win:Toggle(tv, "Chams", Cfg.esp_chams, function(v) Cfg.esp_chams = v end)
Win:Toggle(tv, "Show Team", Cfg.esp_team, function(v) Cfg.esp_team = v end)
Win:Slider(tv, "Max Distance", Cfg.esp_dist, 50, 2000, function(v) Cfg.esp_dist = v end)

Win:Section(tv, "World")
Win:Toggle(tv, "Fullbright", Cfg.fullbright, function(v) Cfg.fullbright = v; World.Apply() end)
Win:Toggle(tv, "No Fog", Cfg.nofog, function(v) Cfg.nofog = v; World.Apply() end)
Win:Toggle(tv, "FOV Override", Cfg.fov_enabled, function(v) Cfg.fov_enabled = v; World.Apply() end)
Win:Slider(tv, "FOV", Cfg.fov_value, 40, 130, function(v) Cfg.fov_value = v; World.Apply() end)

-- Aimbot
local ta = Win:Tab("Aimbot")
Win:Section(ta, "Aim")
Win:Toggle(ta, "Aimbot Master", Cfg.aimbot, function(v) Cfg.aimbot = v end)
Win:Toggle(ta, "Silent Aim", Cfg.aimbot_silent, function(v) Cfg.aimbot_silent = v end)
Win:Keybind(ta, "Toggle Key", Cfg.aimbot_key, function(k) Cfg.aimbot_key = k end)
Win:Slider(ta, "FOV Radius", Cfg.aimbot_fov, 10, 600, function(v) Cfg.aimbot_fov = v end)
Win:Slider(ta, "Smooth", Cfg.aimbot_smooth, 0.01, 1, function(v) Cfg.aimbot_smooth = v end)
Win:Dropdown(ta, "Part", { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" }, Cfg.aimbot_part, function(v) Cfg.aimbot_part = v end)
Win:Toggle(ta, "Ignore Team", Cfg.aimbot_team, function(v) Cfg.aimbot_team = v end)
Win:Toggle(ta, "Visible Only", Cfg.aimbot_visible, function(v) Cfg.aimbot_visible = v end)
Win:Toggle(ta, "FOV Circle", Cfg.aimbot_circle, function(v) Cfg.aimbot_circle = v end)

-- Move
local tm = Win:Tab("Move")
Win:Section(tm, "Movement")
Win:Toggle(tm, "Fly", Cfg.fly, function(v) Cfg.fly = v end)
Win:Keybind(tm, "Fly Key", Cfg.fly_key, function(k) Cfg.fly_key = k end)
Win:Slider(tm, "Fly Speed", Cfg.fly_speed, 10, 300, function(v) Cfg.fly_speed = v end)
Win:Toggle(tm, "Speed", Cfg.speed, function(v) Cfg.speed = v; Misc.ApplySpeed() end)
Win:Slider(tm, "WalkSpeed", Cfg.speed_value, 16, 200, function(v) Cfg.speed_value = v; Misc.ApplySpeed() end)
Win:Toggle(tm, "Noclip", Cfg.noclip, function(v) Cfg.noclip = v end)
Win:Keybind(tm, "Noclip Key", Cfg.noclip_key, function(k) Cfg.noclip_key = k end)
Win:Toggle(tm, "Infinite Jump", Cfg.infjump, function(v) Cfg.infjump = v end)
Win:Slider(tm, "Jump Power", Cfg.jump_power, 50, 300, function(v) Cfg.jump_power = v; Misc.ApplySpeed() end)

Win:Section(tm, "Teleport")
Win:Button(tm, "Save Position", function() Misc.SavePos() end)
Win:Button(tm, "Load Position", function() Misc.LoadPos() end)
Win:Button(tm, "Teleport To Cursor", function() Misc.TpToCursor() end)
Win:Button(tm, "Teleport To Nearest Player", function()
    local best, bd = nil, math.huge
    for _, plr in ipairs(U.Players:GetPlayers()) do
        if plr ~= U.LP and U.alive(plr) then
            local d = U.dist(U.LP, plr)
            if d < bd then best, bd = plr, d end
        end
    end
    if best then Misc.TeleportToPlayer(best) end
end)

-- Misc
local tx = Win:Tab("Misc")
Win:Section(tx, "Utility")
Win:Toggle(tx, "Anti AFK", Cfg.anti_afk, function(v) Cfg.anti_afk = v end)
Win:Slider(tx, "FPS Cap", Cfg.fps_cap, 0, 240, function(v) Cfg.fps_cap = math.floor(v); Misc.FpsCap(Cfg.fps_cap) end)
Win:Toggle(tx, "Watermark", Cfg.watermark, function(v) Cfg.watermark = v end)
Win:Button(tx, "Rejoin", function() Misc.Rejoin() end)
Win:Button(tx, "Server Hop", function() Misc.ServerHop() end)

-- Config
local tc = Win:Tab("Config")
Win:Section(tc, "Session")
Win:Keybind(tc, "Hide GUI Key", Cfg.hide_gui_key, function(k) Cfg.hide_gui_key = k end)
Win:Button(tc, "Destroy UI", function()
    Esp.Cleanup()
    Aim.Cleanup()
    Misc.Cleanup()
    World.Apply()
    Win.sg:Destroy()
end)

-- ============ MODULES ============
Esp.Init(Cfg)
Aim.Init(Cfg)
Misc.Init(Cfg)
World.Init(Cfg)

RunService.RenderStepped:Connect(function()
    if Cfg.esp then Esp.Update() end
end)

-- ============ HOTKEYS ============
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    local k = input.KeyCode
    if k == Cfg.aimbot_key then
        Cfg.aimbot = not Cfg.aimbot
    elseif k == Cfg.fly_key then
        Cfg.fly = not Cfg.fly
    elseif k == Cfg.noclip_key then
        Cfg.noclip = not Cfg.noclip
    elseif k == Cfg.hide_gui_key then
        Win:Toggle()
    end
end)

Misc.ApplySpeed()
return Win
