-- Shiza v3 / misc: fly, speed, noclip, inf jump, tp, anti-afk, fps, rejoin

local Util, Cfg = ...
local U = Util
local LP = U.LP
local UIS = U.UIS

local Misc = {}
local state = { flyVel = nil, lastAfk = 0, savedPos = nil }

function Misc.ApplySpeed()
    local hum = U.humanoid(LP)
    if hum then
        hum.WalkSpeed = Cfg.speed and Cfg.speed_value or 16
        pcall(function()
            hum.UseJumpPower = true
            hum.JumpPower = Cfg.jump_power
        end)
    end
end

function Misc.FlyStep(dt)
    local hrp, hum = U.root(LP), U.humanoid(LP)
    if not hrp or not hum then
        if state.flyVel then state.flyVel:Destroy(); state.flyVel = nil end
        return
    end

    if not Cfg.fly then
        if state.flyVel then
            state.flyVel:Destroy()
            state.flyVel = nil
            pcall(function() hum.PlatformStand = false end)
        end
        return
    end

    if not state.flyVel or state.flyVel.Parent ~= hrp then
        state.flyVel = Instance.new("BodyVelocity")
        state.flyVel.Name = U.tag("v")
        state.flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        state.flyVel.Velocity = Vector3.zero
        state.flyVel.Parent = hrp
    end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local cf = cam.CFrame
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

    state.flyVel.Velocity = dir.Magnitude > 0 and dir.Unit * Cfg.fly_speed or Vector3.zero
    hum.PlatformStand = true
end

function Misc.AutoRunStep()
    if not Cfg.auto_run then return end
    local hum = U.humanoid(LP)
    local cam = workspace.CurrentCamera
    if hum and cam then
        local d = cam.CFrame.LookVector
        d = Vector3.new(d.X, 0, d.Z)
        if d.Magnitude > 0.01 then
            pcall(function() hum:Move(d.Unit, true) end)
        end
    end
end

function Misc.NoclipStep()
    local ch = LP.Character
    if not ch then return end
    for _, p in ipairs(ch:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = not Cfg.noclip end
    end
end

function Misc.InfJumpRequest()
    if not Cfg.infjump then return end
    local hum = U.humanoid(LP)
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end

function Misc.AntiAfk()
    if not Cfg.anti_afk then return end
    local now = tick()
    if now - state.lastAfk < 1 then return end
    state.lastAfk = now
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.zero)
    end)
end

function Misc.FpsCap(v)
    if setfpscap then pcall(setfpscap, v) end
end

function Misc.TeleportTo(pos)
    local hrp = U.root(LP)
    if hrp and pos then
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

function Misc.TeleportToPlayer(plr)
    local r = U.root(plr)
    if r then Misc.TeleportTo(r.Position) end
end

function Misc.SavePos()
    local hrp = U.root(LP)
    if hrp then state.savedPos = hrp.Position end
end

function Misc.LoadPos()
    if state.savedPos then Misc.TeleportTo(state.savedPos) end
end

function Misc.TpToCursor()
    local cam = workspace.CurrentCamera
    local pos = UIS:GetMouseLocation()
    -- best effort: ray through screen point
    local ok, res = pcall(function()
        local unitRay = cam:ScreenPointToRay(pos.X, pos.Y)
        local params = RaycastParams.new()
        local r = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, params)
        return r and r.Position
    end)
    if ok and res then Misc.TeleportTo(res) end
end

function Misc.Rejoin()
    local id = game.PlaceId
    pcall(function() U.TP:Teleport(id, LP) end)
end

function Misc.ServerHop()
    local TS = game:GetService("TeleportService")
    local ok, servers = pcall(function()
        return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
    end)
    if not ok or type(servers) ~= "string" then return end
    local ok2, data = pcall(function() return game:GetService("HttpService"):JSONDecode(servers) end)
    if not ok2 or not data or not data.data then return end
    for _, s in ipairs(data.data) do
        if s.id and s.id ~= game.JobId then
            pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
            break
        end
    end
end

function Misc.Init(cfg)
    Cfg = cfg
    U.RunService.RenderStepped:Connect(function(dt)
        Misc.FlyStep(dt)
        Misc.AutoRunStep()
    end)
    U.RunService.Stepped:Connect(function()
        if Cfg.noclip then Misc.NoclipStep() end
    end)
    UIS.JumpRequest:Connect(function() Misc.InfJumpRequest() end)
    U.RunService.Heartbeat:Connect(function()
        Misc.AntiAfk()
        if Cfg.speed then
            local hum = U.humanoid(LP)
            if hum and hum.WalkSpeed ~= Cfg.speed_value then hum.WalkSpeed = Cfg.speed_value end
        end
    end)
    LP.CharacterAdded:Connect(function()
        task.wait(0.4)
        Misc.ApplySpeed()
        if state.flyVel then state.flyVel:Destroy(); state.flyVel = nil end
    end)
end

function Misc.Cleanup()
    if state.flyVel then state.flyVel:Destroy() end
    Misc.FpsCap(0)
end

return Misc
