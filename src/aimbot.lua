-- Shiza v5 / aimbot: camera aim + silent aim (Mouse hook) + FOV circle + snapline + NPC

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local Aim = {}
local state = {
    target = nil, targetPos = nil, targetPart = nil,
    circle = nil, snap = nil, original = nil, hooked = false,
    chosen = nil, chosenOk = true, lastPart = nil,
}

local function getPart(model)
    if not model then return nil end
    return model:FindFirstChild(Cfg.aimbot_part or "Head") or model:FindFirstChild("HumanoidRootPart")
end

local function modelAlive(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function validEntry(e)
    if not e or not modelAlive(e.char) then return false end
    if e.plr then
        if e.plr == LP then return false end
        if Cfg.aimbot_team and U.sameTeam(e.plr) then return false end
    end
    local root = e.char:FindFirstChild("HumanoidRootPart")
    local lr = U.root(LP)
    if not root or not lr then return false end
    if (root.Position - lr.Position).Magnitude > 1500 then return false end
    if Cfg.aimbot_visible then
        local cam = workspace.CurrentCamera
        local part = getPart(e.char)
        if not part then return false end
        if not U.visible(cam.CFrame.Position, part.Position) then
            local h = e.char:FindFirstChild("Head")
            if not h or not U.visible(cam.CFrame.Position, h.Position) then return false end
        end
    end
    return true
end

local function collect()
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            out[#out + 1] = { char = plr.Character, plr = plr, name = plr.Name }
        end
    end
    if Cfg.aimbot_targets == "Players + NPCs" then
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

local function findTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestD = nil, Cfg.aimbot_fov / 2

    for _, e in ipairs(collect()) do
        if validEntry(e) then
            local part = getPart(e.char)
            if part then
                local sp, on = cam:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestD then best, bestD = e, d end
                end
            end
        end
    end
    return best
end

local function installHook()
    if state.hooked then return end
    if not hookmetamethod then return end
    state.hooked = true
    local mouse = LP:GetMouse()
    local old
    old = hookmetamethod(game, "__index", function(self, key)
        if not (checkcaller and checkcaller()) then
            if self == mouse then
                if Cfg.aimbot and Cfg.aimbot_silent and state.targetPos then
                    if key == "Hit" then return CFrame.new(state.targetPos) end
                    if key == "HitPosition" then return state.targetPos end
                    if key == "Target" then return state.targetPart end
                end
            end
        end
        return old(self, key)
    end)
    state.original = old
end

local function overlays()
    if not Drawing then return end
    if not state.circle then
        local c = Drawing.new("Circle")
        c.Filled = false
        c.Thickness = 1
        c.NumbPoints = 48
        c.Transparency = 0.7
        state.circle = c

        local s = Drawing.new("Line")
        s.Thickness = 1
        s.Transparency = 0.8
        state.snap = s
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local acc = Cfg.accent or Color3.fromRGB(175, 120, 255)

    local c = state.circle
    c.Visible = Cfg.aimbot and Cfg.aimbot_circle
    if c.Visible then
        c.Position = Vector2.new(vp.X / 2, vp.Y / 2)
        c.Radius = Cfg.aimbot_fov / 2
        c.Color = acc
    end

    local s = state.snap
    local showSnap = Cfg.aimbot and Cfg.aimbot_snapline and state.targetPos ~= nil
    s.Visible = showSnap
    if showSnap then
        local sp, on = cam:WorldToViewportPoint(state.targetPos)
        s.From = Vector2.new(vp.X / 2, vp.Y / 2)
        s.To = Vector2.new(sp.X, sp.Y)
        s.Color = acc
        if not on then s.Visible = false end
    end
end

function Aim.Step(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end

    if Cfg.aimbot then
        local t = findTarget()
        if t ~= state.chosen then
            state.chosen = t
            state.chosenOk = (math.random(1, 100) <= (Cfg.aimbot_hitchance or 100))
        end
        local use = (state.chosen and state.chosenOk) and state.chosen or nil
        state.target = use
        state.targetPart = use and getPart(use.char) or nil
        state.targetPos = state.targetPart and state.targetPart.Position or nil
        state.targetChar = use and use.char or nil
    else
        state.target, state.targetPart, state.targetPos, state.targetChar = nil, nil, nil, nil
    end

    overlays()

    if Cfg.aimbot and not Cfg.aimbot_silent and state.targetPos then
        local want = CFrame.lookAt(cam.CFrame.Position, state.targetPos)
        local s = Cfg.aimbot_smooth or 0
        cam.CFrame = s > 0 and cam.CFrame:Lerp(want, s) or want
    end
end

-- for spreadsheet: current target info
function Aim.GetTarget()
    if not state.targetChar then return nil end
    local ch = state.targetChar
    local hum = ch:FindFirstChildOfClass("Humanoid")
    local root = ch:FindFirstChild("HumanoidRootPart")
    local head = ch:FindFirstChild("Head")
    local cam = workspace.CurrentCamera
    local lpRoot = U.root(LP)
    return {
        char = ch,
        name = state.target and state.target.name or ch.Name,
        health = hum and math.floor(hum.Health) or 0,
        distance = (root and lpRoot) and math.floor((root.Position - lpRoot.Position).Magnitude) or 0,
        visible = (head and cam) and U.visible(cam.CFrame.Position, head.Position) or false,
        weapon = (ch:FindFirstChildOfClass("Tool") and ch:FindFirstChildOfClass("Tool").Name) or "None",
    }
end

function Aim.Init(cfg)
    Cfg = cfg
    installHook()
    U.RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
end

function Aim.Cleanup()
    for _, o in ipairs({ state.circle, state.snap }) do
        if o and o.Remove then pcall(function() o:Remove() end) end
    end
    if state.original then pcall(function() hookmetamethod(game, "__index", state.original) end) end
end

return Aim
