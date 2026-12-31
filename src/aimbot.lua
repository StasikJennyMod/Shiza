-- ShizaClient / aimbot: camera aim + silent aim (mouse hook)

local Util = ...
local U = Util
local Cfg = ...

local Players, RunService, UIS = U.Players, U.RunService, U.UIS
local LP = U.LP
local Camera = workspace.CurrentCamera

local Aim = {}

local state = {
    target = nil,
    targetPos = nil,
    targetPart = nil,
    fovCircle = nil,
    hookOn = false,
    original = nil,
    getMouse = nil,
}

local function getPart(plr)
    local ch = plr.Character
    if not ch then return nil end
    local pname = Cfg.aimbot_part or "Head"
    return ch:FindFirstChild(pname) or ch:FindFirstChild("HumanoidRootPart")
end

local function validTarget(plr)
    if not plr or plr == LP then return false end
    if not U.alive(plr) then return false end
    if Cfg.aimbot_team and U.sameTeam(plr) then return false end
    local root = U.root(plr)
    local lpRoot = U.root(LP)
    if not root or not lpRoot then return false end
    if (root.Position - lpRoot.Position).Magnitude > 1500 then return false end
    if Cfg.aimbot_visible then
        local part = getPart(plr)
        if not part then return false end
        local camPos = Camera.CFrame.Position
        if not U.visible(camPos, part.Position) then
            -- fallback: try head
            local h = plr.Character and plr.Character:FindFirstChild("Head")
            if not h or not U.visible(camPos, h.Position) then return false end
        end
    end
    return true
end

-- nearest to crosshair within FOV (radius = aimbot_fov/2)
local function findTarget()
    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local fov = Cfg.aimbot_fov / 2
    local best, bestD = nil, fov

    for _, plr in ipairs(Players:GetPlayers()) do
        if validTarget(plr) then
            local part = getPart(plr)
            if part then
                local sp, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestD then
                        best, bestD = plr, d
                    end
                end
            end
        end
    end
    return best
end

-- ===== silent aim hook (Mouse.Hit / Target / HitPosition) =====
local function silentHook()
    if state.hookOn then return end
    if not hookmetamethod then return end
    state.hookOn = true

    local old
    local mouse = state.mouse
    old = hookmetamethod(game, "__index", function(self, key)
        if not (checkcaller and checkcaller()) then
            if self == mouse or tostring(self) == tostring(mouse) then
                if Cfg.aimbot and Cfg.aimbot_silent and state.targetPos then
                    if key == "Hit" then
                        return CFrame.new(state.targetPos)
                    elseif key == "HitPosition" then
                        return state.targetPos
                    elseif key == "Target" then
                        return state.targetPart
                    end
                end
            end
        end
        return old(self, key)
    end)
    state.original = old
end

local function ensureFovCircle()
    if not Drawing then return end
    if not state.fovCircle then
        local c = Drawing.new("Circle")
        c.Filled = false
        c.Thickness = 1
        c.NumbPoints = 64
        c.Transparency = 0.8
        state.fovCircle = c
    end
    local c = state.fovCircle
    c.Visible = Cfg.aimbot
    if Cfg.aimbot then
        c.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        c.Radius = Cfg.aimbot_fov / 2
        c.Color = Cfg.accent or Color3.fromRGB(255, 72, 92)
    end
end

function Aim.Step(dt)
    if not Camera then return end

    -- refresh target
    if Cfg.aimbot then
        local t = findTarget()
        state.target = t
        if t then
            local part = getPart(t)
            state.targetPart = part
            state.targetPos = part and part.Position or nil
        else
            state.targetPart = nil
            state.targetPos = nil
        end
    else
        state.target = nil
        state.targetPart = nil
        state.targetPos = nil
    end

    ensureFovCircle()

    -- camera aim (non-silent mode, or silent still moves camera if desired? no)
    if Cfg.aimbot and not Cfg.aimbot_silent and state.targetPos then
        local want = CFrame.lookAt(Camera.CFrame.Position, state.targetPos)
        local s = Cfg.aimbot_smooth or 0.2
        Camera.CFrame = s > 0 and Camera.CFrame:Lerp(want, s) or want
    end
end

function Aim.Init(cfg)
    Cfg = cfg
    state.mouse = LP:GetMouse()
    silentHook()
    Aim.Step_connected = RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
end

function Aim.ToggleSilent(on)
    Cfg.aimbot_silent = on
end

function Aim.Cleanup()
    if state.fovCircle and state.fovCircle.Remove then state.fovCircle:Remove() end
    if state.original then
        hookmetamethod(game, "__index", state.original)
    end
end

return Aim
