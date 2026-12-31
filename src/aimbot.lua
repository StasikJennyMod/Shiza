-- Shiza v3 / aimbot: camera aim + silent aim (Mouse hook) + FOV circle

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local Aim = {}
local state = { target = nil, targetPart = nil, targetPos = nil, circle = nil, original = nil, mouse = nil, hooked = false }

local function getPart(plr)
    local ch = plr.Character
    if not ch then return nil end
    return ch:FindFirstChild(Cfg.aimbot_part or "Head") or ch:FindFirstChild("HumanoidRootPart")
end

local function valid(plr)
    if not plr or plr == LP then return false end
    if not U.alive(plr) then return false end
    if Cfg.aimbot_team and U.sameTeam(plr) then return false end
    local r, lr = U.root(plr), U.root(LP)
    if not r or not lr then return false end
    if (r.Position - lr.Position).Magnitude > 1500 then return false end
    if Cfg.aimbot_visible then
        local cam = workspace.CurrentCamera
        local part = getPart(plr)
        if not part then return false end
        if not U.visible(cam.CFrame.Position, part.Position) then
            local h = plr.Character and plr.Character:FindFirstChild("Head")
            if not h or not U.visible(cam.CFrame.Position, h.Position) then return false end
        end
    end
    return true
end

local function findTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestD = nil, Cfg.aimbot_fov / 2

    for _, plr in ipairs(Players:GetPlayers()) do
        if valid(plr) then
            local part = getPart(plr)
            if part then
                local sp, on = cam:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestD then best, bestD = plr, d end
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
    state.mouse = mouse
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

local function circleStep()
    if not Drawing then return end
    if not state.circle then
        local c = Drawing.new("Circle")
        c.Filled = false
        c.Thickness = 1
        c.NumbPoints = 48
        c.Transparency = 0.7
        state.circle = c
    end
    local c = state.circle
    local cam = workspace.CurrentCamera
    if not cam then c.Visible = false return end
    c.Visible = Cfg.aimbot and Cfg.aimbot_circle
    if c.Visible then
        c.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        c.Radius = Cfg.aimbot_fov / 2
        c.Color = Cfg.accent or Color3.fromRGB(255, 59, 92)
    end
end

function Aim.Step(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end

    if Cfg.aimbot then
        local t = findTarget()
        state.target = t
        state.targetPart = t and getPart(t) or nil
        state.targetPos = state.targetPart and state.targetPart.Position or nil
    else
        state.target, state.targetPart, state.targetPos = nil, nil, nil
    end

    circleStep()

    if Cfg.aimbot and not Cfg.aimbot_silent and state.targetPos then
        local want = CFrame.lookAt(cam.CFrame.Position, state.targetPos)
        local s = Cfg.aimbot_smooth or 0
        cam.CFrame = s > 0 and cam.CFrame:Lerp(want, s) or want
    end
end

function Aim.Init(cfg)
    Cfg = cfg
    installHook()
    U.RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
end

function Aim.Cleanup()
    if state.circle and state.circle.Remove then pcall(function() state.circle:Remove() end) end
    if state.original then pcall(function() hookmetamethod(game, "__index", state.original) end) end
end

return Aim
