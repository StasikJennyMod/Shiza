-- Shiza v7 / config

local Cfg = {
    accent = Color3.fromRGB(175, 120, 255),
    accent2 = Color3.fromRGB(255, 122, 92),

    -- ESP
    esp = true,
    esp_team = false,
    esp_dist = 900,
    esp_box = true,
    esp_box_style = "Full",      -- Full | Corners
    esp_fill = false,
    esp_fill_trans = 60,
    esp_health = true,
    esp_name = true,
    esp_distance = true,
    esp_weapon = true,
    esp_tracer = true,
    esp_tracer_bottom = true,
    esp_chams = false,
    esp_rainbow = false,
    esp_visible_color = true,

    -- SILENT AIM (FOV in degrees, 0..90)
    silent = false,
    silent_key = Enum.KeyCode.F,
    silent_fov = 20,
    silent_show_fov = true,
    silent_snapline = true,
    silent_hitbox = "Head",
    silent_hitchance = 100,
    silent_wallcheck = false,
    silent_team = false,
    silent_targets = "Players",  -- Players | Players + NPCs
    silent_mouse = false,        -- hook Mouse.Hit / HitPosition / Target / UnitRay
    silent_camray = true,        -- hook Camera:ScreenPointToRay / ViewportPointToRay
    silent_raycast = true,       -- hook workspace:Raycast / FindPartOnRay* / Spherecast / Blockcast
    silent_camcf = false,        -- spoof Camera.CFrame read for non-camera scripts (aim direction from camera)
    silent_remote = true,        -- rewrite RemoteEvent FireServer/InvokeServer Vector3/CFrame/Ray args inside the aim cone

    -- AIMBOT (camera, FOV in degrees, 0..90)
    aimbot = false,
    aimbot_key = Enum.KeyCode.E,
    aimbot_fov = 25,
    aimbot_smooth = 0.35,
    aimbot_hitbox = "Head",
    aimbot_wallcheck = false,
    aimbot_team = false,
    aimbot_targets = "Players",
    aimbot_show_fov = true,
    aimbot_show_snap = true,
    aimbot_mode = "Always",       -- Always | Hold Key | Toggle Key
    aimbot_priority = "Crosshair", -- Crosshair | Distance | Health
    aimbot_sticky = true,
    aimbot_prediction = false,
    aimbot_lead = 1,              -- ping multiplier 0..3
    aimbot_style = "Ease",        -- Ease | Linear | Humanized
    aimbot_jitter = 0,            -- degrees offset added to aim point
    aimbot_maxdist = 800,

    -- WORLD
    fullbright = false,
    nofog = false,
    fov_enabled = false,
    fov_value = 70,

    -- MOVE
    fly = false,
    fly_key = Enum.KeyCode.X,
    fly_speed = 70,
    speed = false,
    speed_level = 3,   -- 1..10
    noclip = false,
    noclip_key = Enum.KeyCode.N,
    spider = false,
    spider_key = Enum.KeyCode.G,
    spider_speed = 24,
    infjump = false,
    jump_power = 50,
    auto_run = false,
    anti_afk = true,

    -- HUD
    fps_cap = 0,
    watermark = true,
    target_info = true,
    hide_gui_key = Enum.KeyCode.RightShift,
}

return Cfg
