-- ShizaClient / misc: fly, speed, noclip, anti-afk, fps cap

local Util = ...
local U = Util
local Cfg = ...

local RunService, UIS = U.RunService, U.UIS
local LP = U.LP

local Misc = {}
local state = { flyVel = nil, lastAfk = 0 }

function Misc.ApplySpeed()
    local hum = U.myHumanoid()
    if hum then
        hum.WalkSpeed = Cfg.speed and Cfg.speed_value or 16
    end
end

function Misc.FlyStep(dt)
    local hrp, hum = U.myRoot(), U.myHumanoid()
    if not hrp or not hum then return end

    if not Cfg.fly then
        if state.flyVel then
            state.flyVel:Destroy()
            state.flyVel = nil
        end
        return
    end

    if not state.flyVel or state.flyVel.Parent ~= hrp then
        state.flyVel = Instance.new("BodyVelocity")
        state.flyVel.Name = U.tag("shzV")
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

function Misc.NoclipStep()
    local ch = LP.Character
    if not ch then return end
    for _, p in ipairs(ch:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = not Cfg.noclip
        end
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

function Misc.Init(cfg)
    Cfg = cfg
    RunService.RenderStepped:Connect(function(dt)
        Misc.FlyStep(dt)
    end)
    RunService.Stepped:Connect(function()
        if Cfg.noclip then Misc.NoclipStep() end
    end)
    RunService.Heartbeat:Connect(function()
        Misc.AntiAfk()
        if Cfg.speed then
            local hum = U.myHumanoid()
            if hum and hum.WalkSpeed ~= Cfg.speed_value then
                hum.WalkSpeed = Cfg.speed_value
            end
        end
    end)
    LP.CharacterAdded:Connect(function()
        task.wait(0.4)
        Misc.ApplySpeed()
        if Cfg.fly and state.flyVel then
            state.flyVel:Destroy()
            state.flyVel = nil
        end
    end)
end

function Misc.Cleanup()
    if state.flyVel then state.flyVel:Destroy() end
    Misc.FpsCap(0)
end

return Misc
