-- Shiza v8 / misc: fly, speed, noclip, inf jump, tp, anti-afk, fps, rejoin

local Util, Cfg = ...
local U = Util
local LP = U.LP
local UIS = U.UIS

local Misc = {}
local state = { flyVel = nil, lastAfk = 0, savedPos = nil, spiderVel = nil, climbing = false }

-- ===== speed: 10 levels + full bypass =====
-- real WalkSpeed per level 1..10
local SPEED_LEVELS = { 20, 26, 33, 41, 50, 60, 72, 85, 100, 120 }
local bypass = { installed = false, writing = false, fake = 16, wasOn = false, oldIndex = nil, oldNewIndex = nil }

function Misc.SpeedValue()
    local lvl = math.clamp(math.floor((Cfg.speed_level or 1) + 0.5), 1, 10)
    return SPEED_LEVELS[lvl] or 16
end

local function isMyHumanoid(self, oldIndex)
    if not self then return false end
    if oldIndex(self, "ClassName") ~= "Humanoid" then return false end
    local ch = LP.Character
    return ch ~= nil and oldIndex(self, "Parent") == ch
end

local function installBypass()
    if bypass.installed or not hookmetamethod then return end
    bypass.installed = true

    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not bypass.writing and not (checkcaller and checkcaller()) then
            if key == "WalkSpeed" then
                local ok, mine = pcall(isMyHumanoid, self, oldIndex)
                if ok and mine and Cfg.speed then
                    return bypass.fake
                end
            elseif key == "PlatformStand" and state.climbing then
                local ok, mine = pcall(isMyHumanoid, self, oldIndex)
                if ok and mine then return false end
            elseif key == "GetState" and state.climbing then
                local ok, mine = pcall(isMyHumanoid, self, oldIndex)
                if ok and mine then
                    -- game reading Humanoid:GetState() sees a normal falling state
                    return function() return Enum.HumanoidStateType.Freefall end
                end
            end
        end
        return oldIndex(self, key)
    end)

    local oldNewIndex
    oldNewIndex = hookmetamethod(game, "__newindex", function(self, key, value)
        if not bypass.writing and not (checkcaller and checkcaller()) then
            if key == "WalkSpeed" and Cfg.speed then
                local ok, mine = pcall(isMyHumanoid, self, oldIndex)
                if ok and mine then
                    return -- swallow anti-cheat / server WalkSpeed resets
                end
            elseif key == "PlatformStand" and state.climbing then
                local ok, mine = pcall(isMyHumanoid, self, oldIndex)
                if ok and mine then return end -- keep PlatformStand=true while climbing
            end
        end
        return oldNewIndex(self, key, value)
    end)

    bypass.oldIndex, bypass.oldNewIndex = oldIndex, oldNewIndex
end

local function writeRealSpeed(hum, v)
    bypass.writing = true
    pcall(function() hum.WalkSpeed = v end)
    bypass.writing = false
end

-- own write that must reach the engine even while the hooks are armed
local function writePlatformStand(hum, v)
    bypass.writing = true
    pcall(function() hum.PlatformStand = v end)
    bypass.writing = false
end

function Misc.ApplySpeed()
    local hum = U.humanoid(LP)
    if not hum then return end
    installBypass()
    if Cfg.speed then
        if not bypass.wasOn then
            local real = nil
            if bypass.oldIndex then
                local ok, v = pcall(bypass.oldIndex, hum, "WalkSpeed")
                if ok and type(v) == "number" then real = v end
            end
            if real == nil then real = hum.WalkSpeed end
            bypass.fake = real or 16
        end
        writeRealSpeed(hum, Misc.SpeedValue())
    else
        writeRealSpeed(hum, bypass.fake or 16)
    end
    bypass.wasOn = Cfg.speed
    pcall(function()
        hum.UseJumpPower = true
        hum.JumpPower = Cfg.jump_power
    end)
end

-- ===== spider climb: stick to walls and climb (PlatformStand + BodyVelocity, bypassed reads) =====
local function flatCamDir()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local lv = cam.CFrame.LookVector
    local f = Vector3.new(lv.X, 0, lv.Z)
    if f.Magnitude < 0.01 then return nil end
    return f.Unit
end

local function flatCamRight()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local rv = cam.CFrame.RightVector
    local r = Vector3.new(rv.X, 0, rv.Z)
    if r.Magnitude < 0.01 then return nil end
    return r.Unit
end

local function rayWall(origin, dir)
    local ch = LP.Character
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ch and { ch } or {}
    params.IgnoreWater = true
    local ok, res = pcall(function() return workspace:Raycast(origin, dir * 3.5, params) end)
    if not ok or not res or not res.Instance then return nil end
    local inst = res.Instance
    local ok2, part = pcall(function() return inst:IsA("BasePart") and inst.CanCollide and inst end)
    if not ok2 or not part then return nil end
    return res
end

local function findWall(hrp)
    local fwd = flatCamDir()
    if not fwd then return nil end
    local dirs = { fwd, Vector3.new(-fwd.Z, 0, fwd.X), Vector3.new(fwd.Z, 0, -fwd.X), -fwd }
    local best = nil
    local bestD = 3.5
    for _, d in ipairs(dirs) do
        local res = rayWall(hrp.Position, d)
        if res and res.Distance <= bestD then best, bestD = res, res.Distance end
    end
    return best
end

local function spiderDetach()
    if state.spiderVel then
        pcall(function() state.spiderVel:Destroy() end)
        state.spiderVel = nil
    end
    if state.climbing then
        state.climbing = false
        local hum = U.humanoid(LP)
        if hum then writePlatformStand(hum, false) end
    end
end

function Misc.SpiderStep(dt)
    local hrp, hum = U.root(LP), U.humanoid(LP)
    if not hrp or not hum then
        spiderDetach()
        return
    end
    if not Cfg.spider or Cfg.fly then
        if state.climbing or state.spiderVel then spiderDetach() end
        return
    end

    local wall = findWall(hrp)
    if not wall then
        if state.climbing or state.spiderVel then spiderDetach() end
        return
    end

    if not state.climbing or not state.spiderVel or state.spiderVel.Parent ~= hrp then
        state.climbing = true
        local bv = Instance.new("BodyVelocity")
        bv.Name = U.tag("s")
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        state.spiderVel = bv
        writePlatformStand(hum, true)
    end

    local normal = wall.Normal
    local right = flatCamRight() or Vector3.new(1, 0, 0)
    local strafe = right - normal * right:Dot(normal)
    if strafe.Magnitude > 0.01 then strafe = strafe.Unit else strafe = Vector3.zero end

    local speed = Cfg.spider_speed or 24
    local v = -normal * 8 -- press into the wall
    if UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Space) then
        v = v + Vector3.new(0, speed, 0)
    end
    if UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        v = v - Vector3.new(0, speed, 0)
    end
    if UIS:IsKeyDown(Enum.KeyCode.D) then v = v + strafe * speed end
    if UIS:IsKeyDown(Enum.KeyCode.A) then v = v - strafe * speed end

    state.spiderVel.Velocity = v
    state.spiderVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    writePlatformStand(hum, true)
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
    installBypass()
    U.RunService.RenderStepped:Connect(function(dt)
        Misc.FlyStep(dt)
        Misc.SpiderStep(dt)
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
            if hum then
                local target = Misc.SpeedValue()
                if hum.WalkSpeed ~= target then writeRealSpeed(hum, target) end
            end
        end
    end)
    LP.CharacterAdded:Connect(function()
        task.wait(0.4)
        Misc.ApplySpeed()
        if state.flyVel then state.flyVel:Destroy(); state.flyVel = nil end
    end)
end

function Misc.Cleanup()
    spiderDetach()
    if state.flyVel then state.flyVel:Destroy() end
    Cfg.speed = false
    local hum = U.humanoid(LP)
    if hum then writeRealSpeed(hum, bypass.fake or 16) end
    if bypass.oldIndex then pcall(function() hookmetamethod(game, "__index", bypass.oldIndex) end) end
    if bypass.oldNewIndex then pcall(function() hookmetamethod(game, "__newindex", bypass.oldNewIndex) end) end
    Misc.FpsCap(0)
end

return Misc
