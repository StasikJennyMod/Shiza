-- Shiza v5 / init — AtlasHub-style hub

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
local Stats = fetch("stats")(U, Cfg)

local RunService, UIS = U.RunService, U.UIS
local LP = U.LP

local Win = GuiLib.new(Cfg)
Win:FloatButton()
local TI = Win:TargetInfo()

-- ================= HOME =================
local th = Win:Tab("Home", "your server and how it runs")
Win:Section(th, "Session")
local stFps = Win:Stat(th, "FPS", "60")
local stPing = Win:Stat(th, "Ping", "0 ms")
local stRange = Win:Stat(th, "FPS range", "min 0 · avg 0 · max 0")
local stExec = Win:Stat(th, "Executor", "Delta")
local stBuild = Win:Stat(th, "Build", "v12")

Win:Section(th, "Current game")
local stGame = Win:Stat(th, "Game", tostring(game.Name))
local stPlace = Win:Stat(th, "Place ID", tostring(game.PlaceId))
local stJob = Win:Stat(th, "Job ID", tostring(game.JobId):sub(1, 18) .. "…")
local stPlayers = Win:Stat(th, "Players", "0")
Win:Button(th, "Rejoin", function() Misc.Rejoin() end)
Win:Button(th, "Server Hop", function() Misc.ServerHop() end)

Win:Section(th, "Interface")
Win:Toggle(th, "Watermark", Cfg.watermark, function(v) Cfg.watermark = v end)
Win:Toggle(th, "Target Info", Cfg.target_info, function(v) Cfg.target_info = v end)

-- ================= COMBAT =================
local tc = Win:Tab("Combat", "aim and fight options")

Win:Section(tc, "Silent Aim")
local wgSilent = Win:Toggle(tc, "Silent Aim", Cfg.silent, function(v) Cfg.silent = v end)
Win:Keybind(tc, "Silent Aim Key", Cfg.silent_key, function(k) Cfg.silent_key = k end)
Win:Slider(tc, "Silent FOV (°)", Cfg.silent_fov, 0, 90, function(v) Cfg.silent_fov = v end)
Win:Toggle(tc, "Show FOV Circle", Cfg.silent_show_fov, function(v) Cfg.silent_show_fov = v end)
Win:Toggle(tc, "Snapline", Cfg.silent_snapline, function(v) Cfg.silent_snapline = v end)

Win:Section(tc, "Hooks")
Win:Toggle(tc, "Hook: Mouse", Cfg.silent_mouse, function(v) Cfg.silent_mouse = v end)
Win:Toggle(tc, "Hook: Camera Ray", Cfg.silent_camray, function(v) Cfg.silent_camray = v end)
Win:Toggle(tc, "Hook: Raycast", Cfg.silent_raycast, function(v) Cfg.silent_raycast = v end)
Win:Toggle(tc, "Hook: Camera CFrame", Cfg.silent_camcf, function(v) Cfg.silent_camcf = v end)
Win:Toggle(tc, "Hook: Remote Args", Cfg.silent_remote, function(v) Cfg.silent_remote = v end)

Win:Section(tc, "Targets")
Win:Dropdown(tc, "Target Mode", { "Players", "Players + NPCs" }, Cfg.silent_targets, function(v)
    Cfg.silent_targets = v
    Cfg.aimbot_targets = v
end)
Win:Dropdown(tc, "Hitbox", { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso" }, Cfg.silent_hitbox, function(v)
    Cfg.silent_hitbox = v
    Cfg.aimbot_hitbox = v
end)
Win:Slider(tc, "Hit Chance", Cfg.silent_hitchance, 1, 100, function(v) Cfg.silent_hitchance = v end)

Win:Section(tc, "Filters")
Win:Toggle(tc, "Wall Check", Cfg.silent_wallcheck, function(v)
    Cfg.silent_wallcheck = v
    Cfg.aimbot_wallcheck = v
end)
Win:Toggle(tc, "Team Check", Cfg.silent_team, function(v)
    Cfg.silent_team = v
    Cfg.aimbot_team = v
end)

Win:Section(tc, "Aimbot · Camera")
local wgAimbot = Win:Toggle(tc, "Aimbot", Cfg.aimbot, function(v) Cfg.aimbot = v end)
Win:Dropdown(tc, "Activation", { "Always", "Hold Key", "Toggle Key" }, Cfg.aimbot_mode, function(v) Cfg.aimbot_mode = v end)
Win:Keybind(tc, "Aimbot Key", Cfg.aimbot_key, function(k) Cfg.aimbot_key = k end)
Win:Slider(tc, "Aimbot FOV (°)", Cfg.aimbot_fov, 0, 90, function(v) Cfg.aimbot_fov = v end)
Win:Slider(tc, "Smoothness", Cfg.aimbot_smooth, 0.01, 1, function(v) Cfg.aimbot_smooth = v end)
Win:Dropdown(tc, "Aim Style", { "Ease", "Linear", "Humanized" }, Cfg.aimbot_style, function(v) Cfg.aimbot_style = v end)
Win:Dropdown(tc, "Priority", { "Crosshair", "Distance", "Health" }, Cfg.aimbot_priority, function(v) Cfg.aimbot_priority = v end)
Win:Toggle(tc, "Sticky Target", Cfg.aimbot_sticky, function(v) Cfg.aimbot_sticky = v end)
Win:Toggle(tc, "Prediction (Lead)", Cfg.aimbot_prediction, function(v) Cfg.aimbot_prediction = v end)
Win:Slider(tc, "Lead Mult", Cfg.aimbot_lead, 0, 3, function(v) Cfg.aimbot_lead = v end)
Win:Slider(tc, "Jitter (°)", Cfg.aimbot_jitter, 0, 5, function(v) Cfg.aimbot_jitter = v end)
Win:Slider(tc, "Max Distance", Cfg.aimbot_maxdist, 100, 1500, function(v) Cfg.aimbot_maxdist = v end)
Win:Toggle(tc, "Show Aimbot FOV", Cfg.aimbot_show_fov, function(v) Cfg.aimbot_show_fov = v end)
Win:Toggle(tc, "Aimbot Snapline", Cfg.aimbot_show_snap, function(v) Cfg.aimbot_show_snap = v end)

-- ================= VISUALS =================
local tv = Win:Tab("Visuals", "everything you can see")
Win:Section(tv, "Player ESP")
Win:Toggle(tv, "Enable ESP", Cfg.esp, function(v) Cfg.esp = v end)
Win:Toggle(tv, "Boxes", Cfg.esp_box, function(v) Cfg.esp_box = v end)
Win:Dropdown(tv, "Box Style", { "Full", "Corners" }, Cfg.esp_box_style, function(v) Cfg.esp_box_style = v end)
Win:Toggle(tv, "Box Fill", Cfg.esp_fill, function(v) Cfg.esp_fill = v end)
Win:Slider(tv, "Fill Transparency", Cfg.esp_fill_trans, 0, 100, function(v) Cfg.esp_fill_trans = v end)
Win:Toggle(tv, "Names", Cfg.esp_name, function(v) Cfg.esp_name = v end)
Win:Toggle(tv, "Distance", Cfg.esp_distance, function(v) Cfg.esp_distance = v end)
Win:Toggle(tv, "Weapon", Cfg.esp_weapon, function(v) Cfg.esp_weapon = v end)
Win:Toggle(tv, "Health Bar", Cfg.esp_health, function(v) Cfg.esp_health = v end)
Win:Toggle(tv, "Tracers", Cfg.esp_tracer, function(v) Cfg.esp_tracer = v end)
Win:Toggle(tv, "Tracer From Bottom", Cfg.esp_tracer_bottom, function(v) Cfg.esp_tracer_bottom = v end)

Win:Section(tv, "Chams")
Win:Toggle(tv, "Chams", Cfg.esp_chams, function(v) Cfg.esp_chams = v end)
Win:Toggle(tv, "Rainbow", Cfg.esp_rainbow, function(v) Cfg.esp_rainbow = v end)

Win:Section(tv, "Colors & Filters")
Win:Toggle(tv, "Visible Color", Cfg.esp_visible_color, function(v) Cfg.esp_visible_color = v end)
Win:Toggle(tv, "Show Team", Cfg.esp_team, function(v) Cfg.esp_team = v end)
Win:Slider(tv, "Max Distance", Cfg.esp_dist, 50, 2000, function(v) Cfg.esp_dist = v end)

-- ================= WORLD =================
local tw = Win:Tab("World", "light, fog and camera")
Win:Section(tw, "Lighting")
Win:Toggle(tw, "Fullbright", Cfg.fullbright, function(v) Cfg.fullbright = v; World.Apply() end)
Win:Toggle(tw, "No Fog", Cfg.nofog, function(v) Cfg.nofog = v; World.Apply() end)

Win:Section(tw, "Camera")
Win:Toggle(tw, "FOV Override", Cfg.fov_enabled, function(v) Cfg.fov_enabled = v; World.Apply() end)
Win:Slider(tw, "FOV", Cfg.fov_value, 40, 130, function(v) Cfg.fov_value = v; World.Apply() end)

-- ================= PLAYER =================
local tp = Win:Tab("Player", "your character")
Win:Section(tp, "Movement")
Win:Toggle(tp, "Speed", Cfg.speed, function(v) Cfg.speed = v; Misc.ApplySpeed() end)
Win:Slider(tp, "Speed Level", Cfg.speed_level, 1, 10, function(v) Cfg.speed_level = math.floor(v + 0.5); Misc.ApplySpeed() end, true)
local wgFly = Win:Toggle(tp, "Fly", Cfg.fly, function(v) Cfg.fly = v end)
Win:Keybind(tp, "Fly Button", Cfg.fly_key, function(k) Cfg.fly_key = k end)
Win:Slider(tp, "Fly Speed", Cfg.fly_speed, 10, 300, function(v) Cfg.fly_speed = v end)
local wgNoclip = Win:Toggle(tp, "Noclip", Cfg.noclip, function(v) Cfg.noclip = v end)
Win:Keybind(tp, "Noclip Button", Cfg.noclip_key, function(k) Cfg.noclip_key = k end)
local wgSpider = Win:Toggle(tp, "Spider Climb", Cfg.spider, function(v) Cfg.spider = v end)
Win:Keybind(tp, "Spider Climb Button", Cfg.spider_key, function(k) Cfg.spider_key = k end)
Win:Slider(tp, "Climb Speed", Cfg.spider_speed, 8, 60, function(v) Cfg.spider_speed = v end, true)
Win:Toggle(tp, "Infinite Jump", Cfg.infjump, function(v) Cfg.infjump = v end)
Win:Slider(tp, "Jump Height", Cfg.jump_power, 50, 300, function(v) Cfg.jump_power = v; Misc.ApplySpeed() end)
Win:Toggle(tp, "Auto Run", Cfg.auto_run, function(v) Cfg.auto_run = v end)

Win:Section(tp, "Teleport")
Win:Button(tp, "Save Position", function() Misc.SavePos() end)
Win:Button(tp, "Load Position", function() Misc.LoadPos() end)
Win:Button(tp, "Teleport To Cursor", function() Misc.TpToCursor() end)
Win:Button(tp, "Teleport To Nearest Player", function()
    local best, bd = nil, math.huge
    for _, plr in ipairs(U.Players:GetPlayers()) do
        if plr ~= LP and U.alive(plr) then
            local d = U.dist(LP, plr)
            if d < bd then best, bd = plr, d end
        end
    end
    if best then Misc.TeleportToPlayer(best) end
end)

-- ================= SETTINGS =================
local ts = Win:Tab("Settings", "menu, sounds and configs")
Win:Section(ts, "HUD")
Win:Slider(ts, "FPS Cap", Cfg.fps_cap, 0, 240, function(v) Cfg.fps_cap = math.floor(v); Misc.FpsCap(Cfg.fps_cap) end)
Win:Keybind(ts, "Hide GUI Button", Cfg.hide_gui_key, function(k) Cfg.hide_gui_key = k end)

Win:Section(ts, "Panels")
Win:Toggle(ts, "Target Info", Cfg.target_info, function(v) Cfg.target_info = v end)
Win:Toggle(ts, "Anti AFK", Cfg.anti_afk, function(v) Cfg.anti_afk = v end)

Win:Section(ts, "Session")
Win:Button(ts, "Rejoin", function() Misc.Rejoin() end)
Win:Button(ts, "Server Hop", function() Misc.ServerHop() end)
Win:Button(ts, "Destroy UI", function()
    Esp.Cleanup()
    Misc.Cleanup()
    Aim.Cleanup()
    World.Destroy()
    Win.sg:Destroy()
end)

-- ================= MODULES =================
Esp.Init(Cfg)
Aim.Init(Cfg)
Misc.Init(Cfg)
World.Init(Cfg)
Stats.Init()

RunService.RenderStepped:Connect(function()
    if Cfg.esp then Esp.Update() end
end)

-- ================= HUD LOOPS =================
task.spawn(function()
    while true do
        task.wait(1)
        local ping = Stats.ping
        local fps = Stats.fps
        stFps.set(fps)
        stPing.set(ping .. " ms")
        stRange.set(string.format("min %d · avg %d · max %d", Stats.minFps == 999 and fps or Stats.minFps, Stats.AvgFps(), Stats.maxFps))
        stExec.set(identifyexecutor and identifyexecutor() or "Delta")
        stPlayers.set(#U.Players:GetPlayers() .. " / " .. (U.Players.MaxPlayers or 100))
        local clock = os.date("%H:%M:%S")
        if Cfg.watermark then
            Win:SetStats(fps, ping, clock)
            Win.stripLbl.Parent.Visible = true
        else
            Win.stripLbl.Parent.Visible = false
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.15)
        local info = Aim.GetTarget()
        if not info then
            local best, bd = nil, math.huge
            for _, plr in ipairs(U.Players:GetPlayers()) do
                if plr ~= LP and U.alive(plr) then
                    local d = U.dist(LP, plr)
                    if d < bd then best, bd = best and best or plr, d end
                end
            end
            if best then
                local ch = best.Character
                local hum = U.humanoid(best)
                local head = ch and ch:FindFirstChild("Head")
                info = {
                    name = best.Name,
                    health = hum and math.floor(hum.Health) or 0,
                    distance = bd ~= math.huge and math.floor(bd) or 0,
                    visible = head and U.visible(workspace.CurrentCamera.CFrame.Position, head.Position) or false,
                    weapon = (ch and ch:FindFirstChildOfClass("Tool") and ch:FindFirstChildOfClass("Tool").Name) or "None",
                }
            end
        end
        TI.Show(Cfg.target_info)
        if info then
            TI.Set({
                Name = info.name,
                Visible = info.visible and "yes" or "no",
                Health = tostring(info.health),
                Distance = tostring(info.distance) .. "m",
                Weapon = info.weapon or "None",
            })
        else
            TI.Set({ Name = "-", Visible = "-", Health = "-", Distance = "-", Weapon = "-" })
        end
    end
end)

-- ================= HOTKEYS =================
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    local k = input.KeyCode
    if k == Cfg.silent_key then
        Cfg.silent = not Cfg.silent
        wgSilent.set(Cfg.silent)
    elseif k == Cfg.aimbot_key and (Cfg.aimbot_mode or "Hold Key") == "Always" then
        Cfg.aimbot = not Cfg.aimbot
        wgAimbot.set(Cfg.aimbot)
    elseif k == Cfg.fly_key then
        Cfg.fly = not Cfg.fly
        wgFly.set(Cfg.fly)
    elseif k == Cfg.noclip_key then
        Cfg.noclip = not Cfg.noclip
        wgNoclip.set(Cfg.noclip)
    elseif k == Cfg.spider_key then
        Cfg.spider = not Cfg.spider
        wgSpider.set(Cfg.spider)
    elseif k == Cfg.hide_gui_key then
        Win:ToggleVisible()
    end
end)

Misc.ApplySpeed()
return Win
