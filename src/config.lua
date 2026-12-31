-- Shiza v5 / config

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

    -- AIM
    aimbot = false,
    aimbot_silent = true,
    aimbot_key = Enum.KeyCode.F,
    aimbot_fov = 130,
    aimbot_smooth = 0.22,
    aimbot_part = "Head",
    aimbot_team = false,
    aimbot_visible = false,
    aimbot_circle = true,
    aimbot_snapline = true,
    aimbot_targets = "Players",  -- Players | Players + NPCs
    aimbot_hitchance = 100,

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
    speed_value = 32,
    noclip = false,
    noclip_key = Enum.KeyCode.N,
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
