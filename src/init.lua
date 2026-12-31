-- ShizaClient / init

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

local Players = U.Players
local RunService = U.RunService
local UIS = U.UIS
local LP = U.LP

-- ===================== GUI =====================
local Win = GuiLib.new(Cfg)
Win:FloatButton()

-- ---------- ESP ----------
local tabVisuals = Win:Tab("Visuals")
Win:Section(tabVisuals, "ESP")
Win:Toggle(tabVisuals, "ESP Master", Cfg.esp, function(v) Cfg.esp = v end)
Win:Toggle(tabVisuals, "Show Team", Cfg.esp_team, function(v) Cfg.esp_team = v end)
Win:Slider(tabVisuals, "Max Distance", Cfg.esp_dist, 50, 2000, function(v) Cfg.esp_dist = v end)
Win:Toggle(tabVisuals, "Box", Cfg.esp_box, function(v) Cfg.esp_box = v end)
Win:Toggle(tabVisuals, "Fill Box", Cfg.esp_fill, function(v) Cfg.esp_fill = v end)
Win:Toggle(tabVisuals, "Health Bar", Cfg.esp_health, function(v) Cfg.esp_health = v end)
Win:Toggle(tabVisuals, "Name", Cfg.esp_name, function(v) Cfg.esp_name = v end)
Win:Toggle(tabVisuals, "Distance", Cfg.esp_distance, function(v) Cfg.esp_distance = v end)
Win:Toggle(tabVisuals, "Tracer", Cfg.esp_tracer, function(v) Cfg.esp_tracer = v end)
Win:Toggle(tabVisuals, "Tracer From Bottom", Cfg.esp_tracer_bottom, function(v) Cfg.esp_tracer_bottom = v end)

-- ---------- AIMBOT ----------
local tabAim = Win:Tab("Aimbot")
Win:Section(tabAim, "Aimbot / Silent")
Win:Toggle(tabAim, "Aimbot Master", Cfg.aimbot, function(v) Cfg.aimbot = v end)
Win:Toggle(tabAim, "Silent Aim (Mouse Hook)", Cfg.aimbot_silent, function(v) Cfg.aimbot_silent = v end)
Win:Keybind(tabAim, "Toggle Key", Cfg.aimbot_key, function(k) Cfg.aimbot_key = k end)
Win:Slider(tabAim, "FOV Radius", Cfg.aimbot_fov, 10, 600, function(v) Cfg.aimbot_fov = v end)
Win:Slider(tabAim, "Smoothness", Cfg.aimbot_smooth, 0.01, 1, function(v) Cfg.aimbot_smooth = v end)
Win:Dropdown(tabAim, "Target Part", { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" }, Cfg.aimbot_part, function(v) Cfg.aimbot_part = v end)
Win:Toggle(tabAim, "Ignore Team", Cfg.aimbot_team, function(v) Cfg.aimbot_team = v end)
Win:Toggle(tabAim, "Visible Only", Cfg.aimbot_visible, function(v) Cfg.aimbot_visible = v end)

-- ---------- MISC ----------
local tabMisc = Win:Tab("Misc")
Win:Section(tabMisc, "Movement")
Win:Toggle(tabMisc, "Fly", Cfg.fly, function(v) Cfg.fly = v end)
Win:Keybind(tabMisc, "Fly Key", Cfg.fly_key, function(k) Cfg.fly_key = k end)
Win:Slider(tabMisc, "Fly Speed", Cfg.fly_speed, 10, 300, function(v) Cfg.fly_speed = v end)
Win:Toggle(tabMisc, "Speed Hack", Cfg.speed, function(v) Cfg.speed = v; Misc.ApplySpeed() end)
Win:Slider(tabMisc, "WalkSpeed", Cfg.speed_value, 16, 200, function(v) Cfg.speed_value = v; Misc.ApplySpeed() end)
Win:Toggle(tabMisc, "Noclip", Cfg.noclip, function(v) Cfg.noclip = v end)
Win:Keybind(tabMisc, "Noclip Key", Cfg.noclip_key, function(k) Cfg.noclip_key = k end)

Win:Section(tabMisc, "Utility")
Win:Toggle(tabMisc, "Anti AFK", Cfg.anti_afk, function(v) Cfg.anti_afk = v end)
Win:Slider(tabMisc, "FPS Cap (0 = off)", Cfg.fps_cap, 0, 240, function(v)
    Cfg.fps_cap = math.floor(v)
    Misc.FpsCap(Cfg.fps_cap)
end)

-- ---------- CONFIG ----------
local tabCfg = Win:Tab("Config")
Win:Section(tabCfg, "Session")
Win:Keybind(tabCfg, "Hide GUI Key", Cfg.hide_gui_key, function(k) Cfg.hide_gui_key = k end)
Win:Button(tabCfg, "Save Config (this session)", function()
    if getgenv then getgenv().SHIZA_CFG = Cfg end
end)
Win:Button(tabCfg, "Reload Script", function()
    local base = BASE
    task.spawn(function()
        -- reload via loader
        local src = game:HttpGet(base .. "src/init.lua")
        local f = loadstring(src, "=ShizaReload")
        if f then f() end
    end)
end)
Win:Button(tabCfg, "Destroy", function()
    Esp.Cleanup()
    Aim.Cleanup()
    Misc.Cleanup()
    Win.sg:Destroy()
end)

-- ===================== MODULES =====================
Esp.Init(Cfg)
Aim.Init(Cfg)
Misc.Init(Cfg)

RunService.RenderStepped:Connect(function()
    if Cfg.esp then
        Esp.Update()
    end
end)

-- ===================== HOTKEYS =====================
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    local k = input.KeyCode

    if k == Cfg.aimbot_key then
        Cfg.aimbot = not Cfg.aimbot
    elseif k == Cfg.fly_key then
        Cfg.fly = not Cfg.fly
        if not Cfg.fly then
            local hum = U.myHumanoid()
            if hum then hum.PlatformStand = false end
        end
    elseif k == Cfg.noclip_key then
        Cfg.noclip = not Cfg.noclip
    elseif k == Cfg.hide_gui_key then
        Win:Toggle()
    end
end)

-- keep FOV circle in sync + initial speed
Misc.ApplySpeed()
return Win
