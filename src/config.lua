-- ShizaClient / config
-- Flat-ish table; GUI reads and mutates live.

local Cfg = {
    -- identity (randomized per session by util to stay off static signatures)
    accent = Color3.fromRGB(255, 72, 92),
    accent2 = Color3.fromRGB(255, 140, 70),

    -- ESP
    esp = true,
    esp_team = false,
    esp_dist = 900,
    esp_box = true,
    esp_fill = false,
    esp_health = true,
    esp_name = true,
    esp_distance = true,
    esp_tracer = true,
    esp_tracer_bottom = true,   -- tracers from bottom of screen vs from center
    esp_visible_only = false,

    -- Aimbot / Silent Aim
    aimbot = false,
    aimbot_silent = true,
    aimbot_key = Enum.KeyCode.F,
    aimbot_fov = 130,
    aimbot_smooth = 0.22,
    aimbot_part = "Head",
    aimbot_team = false,
    aimbot_visible = false,
    aimbot_wallcheck = false,

    -- Misc
    fly = false,
    fly_key = Enum.KeyCode.X,
    fly_speed = 70,
    speed = false,
    speed_value = 32,
    noclip = false,
    noclip_key = Enum.KeyCode.N,
    anti_afk = true,
    fps_cap = 0,
    hide_gui_key = Enum.KeyCode.RightShift,
}

return Cfg
