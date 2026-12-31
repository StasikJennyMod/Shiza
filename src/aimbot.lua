-- Shiza v7 / aimbot: silent aim (mouse + camera ray hooks) + camera aimbot + degree FOV (0..90)

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local Aim = {}
local S = {
    silent = { target = nil, char = nil, part = nil, pos = nil, chosen = nil, ok = true },
    cam    = { target = nil, char = nil, part = nil, pos = nil },
    circle = nil, snap = nil,
    oldIndex = nil, oldNamecall = nil, hooked = false,
}

local function isAlive(model)
    if not model then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function getPart(model, hitbox)
    if not model then return nil end
    return model:FindFirstChild(hitbox or "Head")
        or model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
end

local function collect(targets)
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            out[#out + 1] = { char = plr.Character, plr = plr, name = plr.Name }
        end
    end
    if targets == "Players + NPCs" then
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
                if obj:FindFirstChildOfClass("Humanoid") and obj:FindFirstChild("HumanoidRootPart") then
                    out[#out + 1] = { char = obj, name = obj.Name, npc = true }
                end
            end
        end
    end
    return out
end

-- angle (deg from screen center, 0..90) -> pixel radius for current camera FOV
local function fovRadius(deg)
    local cam = workspace.CurrentCamera
    if not cam then return 0 end
    deg = math.clamp(deg or 0, 0, 90)
    local vp = cam.ViewportSize
    local camFov = math.rad(math.clamp(cam.FieldOfView or 70, 1, 120))
    local half = vp.Y / 2
    if deg >= 89.5 then
        return half / math.tan(camFov / 2)
    end
    return half * math.tan(math.rad(deg)) / math.tan(camFov / 2)
end

local function pickTarget(hitbox, fovDeg, wallcheck, teamCheck, targets)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local radius = math.max(fovRadius(fovDeg), 1)
    local lpRoot = U.root(LP)
    local camPos = cam.CFrame.Position
    local best, bestD = nil, radius

    for _, e in ipairs(collect(targets)) do
        if isAlive(e.char) and not (e.plr and e.plr == LP) then
            if not (teamCheck and e.plr and U.sameTeam(e.plr)) then
                local part = getPart(e.char, hitbox)
                local root = e.char:FindFirstChild("HumanoidRootPart")
                if part and root and lpRoot and (root.Position - lpRoot.Position).Magnitude <= 1500 then
                    local sp, on = cam:WorldToViewportPoint(part.Position)
                    if on then
                        local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if d <= bestD then
                            local visible = true
                            if wallcheck then visible = U.visible(camPos, part.Position) end
                            if visible then best, bestD = e, d end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function active()
    return Cfg.silent and S.silent.pos ~= nil
end

local function hookMouse(mouse)
    if not hookmetamethod or S.hooked then return end
    S.hooked = true

    -- mouse.Hit / HitPosition / Target / UnitRay
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if self == mouse and active() and not (checkcaller and checkcaller()) then
            if key == "Hit" then return CFrame.new(S.silent.pos) end
            if key == "HitPosition" then return S.silent.pos end
            if key == "Target" then return S.silent.part end
            if key == "UnitRay" then
                local cam = workspace.CurrentCamera
                local origin = cam and cam.CFrame.Position or S.silent.pos
                local dir = S.silent.pos - origin
                if dir.Magnitude > 0.01 then return Ray.new(origin, dir.Unit) end
            end
        end
        return oldIndex(self, key)
    end)
    S.oldIndex = oldIndex

    -- camera:ScreenPointToRay / ViewportPointToRay — redirect ray direction to target
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        if active() and not (checkcaller and checkcaller()) and getnamecallmethod then
            local method = getnamecallmethod()
            local cam = workspace.CurrentCamera
            if self == cam and (method == "ScreenPointToRay" or method == "ViewportPointToRay") then
                local ok, ray = pcall(oldNamecall, self, ...)
                if ok and ray and ray.Origin and ray.Direction then
                    local dir = S.silent.pos - ray.Origin
                    if dir.Magnitude > 0.01 then
                        return Ray.new(ray.Origin, dir.Unit * math.max(ray.Direction.Magnitude, 1))
                    end
                    return ray
                end
                return oldNamecall(self, ...)
            end
        end
        return oldNamecall(self, ...)
    end)
    S.oldNamecall = oldNamecall
end

local function overlays()
    if not Drawing then return end
    if not S.circle then
        local c = Drawing.new("Circle")
        c.Filled = false
        c.Thickness = 1
        c.NumbPoints = 48
        c.Transparency = 0.75
        S.circle = c

        local s = Drawing.new("Line")
        s.Thickness = 1
        s.Transparency = 0.85
        S.snap = s
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local acc = Cfg.accent or Color3.fromRGB(175, 120, 255)

    local silentCircle = Cfg.silent and Cfg.silent_show_fov
    local aimCircle = Cfg.aimbot and Cfg.aimbot_show_fov
    local c = S.circle
    c.Visible = silentCircle or aimCircle
    if c.Visible then
        local deg = silentCircle and Cfg.silent_fov or Cfg.aimbot_fov
        c.Position = Vector2.new(vp.X / 2, vp.Y / 2)
        c.Radius = math.max(fovRadius(deg), 1)
        c.Color = acc
    end

    local tpos = S.silent.pos or S.cam.pos
    local s = S.snap
    local showSnap = Cfg.silent and Cfg.silent_snapline and tpos ~= nil
    s.Visible = showSnap
    if showSnap then
        local sp, on = cam:WorldToViewportPoint(tpos)
        if on then
            s.From = Vector2.new(vp.X / 2, vp.Y / 2)
            s.To = Vector2.new(sp.X, sp.Y)
            s.Color = acc
        else
            s.Visible = false
        end
    end
end

local function refresh()
    local cam = workspace.CurrentCamera
    if not cam then return end

    -- silent aim target
    if Cfg.silent then
        local t = pickTarget(Cfg.silent_hitbox, Cfg.silent_fov, Cfg.silent_wallcheck, Cfg.silent_team, Cfg.silent_targets)
        if t ~= S.silent.chosen then
            S.silent.chosen = t
            S.silent.ok = (math.random(1, 100) <= (Cfg.silent_hitchance or 100))
        end
        local use = (t and S.silent.ok) and t or nil
        S.silent.target = use
        S.silent.char = use and use.char or nil
        S.silent.part = use and getPart(use.char, Cfg.silent_hitbox) or nil
        S.silent.pos = S.silent.part and S.silent.part.Position or nil
    else
        S.silent.target, S.silent.char, S.silent.part, S.silent.pos, S.silent.chosen = nil, nil, nil, nil, nil
    end

    -- camera aimbot
    if Cfg.aimbot then
        local t = pickTarget(Cfg.aimbot_hitbox, Cfg.aimbot_fov, Cfg.aimbot_wallcheck, Cfg.aimbot_team, Cfg.aimbot_targets)
        S.cam.target = t
        S.cam.char = t and t.char or nil
        S.cam.part = t and getPart(t.char, Cfg.aimbot_hitbox) or nil
        S.cam.pos = S.cam.part and S.cam.part.Position or nil
        if S.cam.pos then
            local want = CFrame.lookAt(cam.CFrame.Position, S.cam.pos)
            local sm = Cfg.aimbot_smooth or 0
            if sm > 0 then
                cam.CFrame = cam.CFrame:Lerp(want, math.clamp(sm, 0.01, 1))
            else
                cam.CFrame = want
            end
        end
    else
        S.cam.target, S.cam.char, S.cam.part, S.cam.pos = nil, nil, nil, nil
    end
end

function Aim.Step(dt)
    refresh()
    overlays()
end

-- current target info for the overlay
function Aim.GetTarget()
    local ch = S.silent.char or S.cam.char
    if not ch then return nil end
    local tgt = S.silent.char and S.silent.target or S.cam.target
    local hum = ch:FindFirstChildOfClass("Humanoid")
    local root = ch:FindFirstChild("HumanoidRootPart")
    local head = ch:FindFirstChild("Head")
    local cam = workspace.CurrentCamera
    local lpRoot = U.root(LP)
    return {
        char = ch,
        name = tgt and tgt.name or ch.Name,
        health = hum and math.floor(hum.Health) or 0,
        distance = (root and lpRoot) and math.floor((root.Position - lpRoot.Position).Magnitude) or 0,
        visible = (head and cam) and U.visible(cam.CFrame.Position, head.Position) or false,
        weapon = (ch:FindFirstChildOfClass("Tool") and ch:FindFirstChildOfClass("Tool").Name) or "None",
    }
end

function Aim.Init(cfg)
    Cfg = cfg
    pcall(function()
        local mouse = LP:GetMouse()
        if mouse then hookMouse(mouse) end
    end)
    U.RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
end

function Aim.Cleanup()
    for _, o in ipairs({ S.circle, S.snap }) do
        if o and o.Remove then pcall(function() o:Remove() end) end
    end
    if S.oldIndex then pcall(function() hookmetamethod(game, "__index", S.oldIndex) end) end
    if S.oldNamecall then pcall(function() hookmetamethod(game, "__namecall", S.oldNamecall) end) end
end

return Aim
