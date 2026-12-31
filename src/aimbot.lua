-- Shiza v10 / aimbot: universal silent aim (mouse, camera ray, camera CFrame read for non-camera scripts, workspace Raycast/FindPartOnRay*/Spherecast/Blockcast + method-value wrappers), camera aimbot, degree FOV (0..90)

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local unpack = unpack or table.unpack
local nc = newcclosure or function(f) return f end

local Aim = {}
local S = {
    silent = { target = nil, char = nil, part = nil, pos = nil, chosen = nil, ok = true },
    cam    = { target = nil, char = nil, part = nil, pos = nil },
    circle = nil, snap = nil, lock = nil,
    oldIndex = nil, oldNamecall = nil, oldNewIndex = nil, hooked = false,
    mouse = nil,
    camRef = nil, camCF = nil, camLook = nil,
    hits = { mouse = 0, camray = 0, raycast = 0, camcf = 0 },
    camWriters = setmetatable({}, { __mode = "k" }),
    reads = setmetatable({}, { __mode = "k" }),
}

-- workspace methods that carry a ballistic ray
local RAYCAST_METHODS = { Raycast = true, RaycastCached = true }
local RAY_METHODS = { FindPartOnRay = true, FindPartOnRayWithIgnoreList = true, FindPartOnRayWithWhitelist = true }
local SPHERECAST_METHODS = { Spherecast = true, Blockcast = true }
local ANY_CAST = {}
for k in pairs(RAYCAST_METHODS) do ANY_CAST[k] = true end
for k in pairs(RAY_METHODS) do ANY_CAST[k] = true end
for k in pairs(SPHERECAST_METHODS) do ANY_CAST[k] = true end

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

local function isCallerOurs()
    return checkcaller and checkcaller()
end

-- direction from origin to the current silent target, keeping the original ray length
local function aimDir(origin, direction)
    local pos = S.silent.pos
    if not pos or not origin then return nil end
    local d = pos - origin
    if d.Magnitude < 0.01 then return nil end
    return d.Unit * (direction and direction.Magnitude or 1000)
end

-- skip non-shot rays: ground checks, short probes, camera collision (pointing back at us)
local function isShotRay(origin, direction)
    if not origin or not direction then return false end
    local len = direction.Magnitude
    if not len or len < 8 then return false end
    if S.camLook then
        local ok, dot = pcall(function() return (direction / len):Dot(S.camLook) end)
        if ok and dot ~= nil then return dot > 0.2 end
    end
    return true
end

-- ============ camera CFrame read spoof ============
-- Returns true if this caller script looks like weapon/game code rather than the camera controller.
-- Camera controllers write camera.CFrame every frame (flagged in __newindex); per-frame readers are exempt too.
local function callerScript()
    if type(getcallingscript) ~= "function" then return nil end
    local ok, sc = pcall(getcallingscript)
    if ok then return sc end
    return nil
end

local function shouldSpoofCam(sc)
    if not sc then return false end
    if S.camWriters[sc] then return false end
    local now = os.clock()
    local st = S.reads[sc]
    if not st then
        st = { t0 = now, n = 0, fast = false }
        S.reads[sc] = st
    end
    if now - st.t0 > 0.5 then
        st.n = 0
        st.t0 = now
    end
    st.n = st.n + 1
    if st.n > 15 then st.fast = true end
    return not st.fast
end

-- args table: a[1] = self, a[2..] = call args. Mutates direction/ray in place.
local function redirectCast(method, a)
    if RAYCAST_METHODS[method] then
        local origin, direction = a[2], a[3]
        if origin and direction and isShotRay(origin, direction) then
            local dir = aimDir(origin, direction)
            if dir then a[3] = dir; S.hits.raycast = S.hits.raycast + 1; return true end
        end
    elseif RAY_METHODS[method] then
        local ray = a[2]
        if ray and ray.Origin and ray.Direction and isShotRay(ray.Origin, ray.Direction) then
            local dir = aimDir(ray.Origin, ray.Direction)
            if dir then a[2] = Ray.new(ray.Origin, dir); S.hits.raycast = S.hits.raycast + 1; return true end
        end
    elseif SPHERECAST_METHODS[method] then
        local origin, direction = a[2], a[4]
        if method == "Blockcast" and origin and origin.Position then origin = origin.Position end
        if origin and direction and isShotRay(origin, direction) then
            local dir = aimDir(origin, direction)
            if dir then a[4] = dir; S.hits.raycast = S.hits.raycast + 1; return true end
        end
    end
    return false
end

local function camRayResult(orig, ...)
    local ok, ray = pcall(orig, ...)
    if ok and ray and ray.Origin and ray.Direction then
        local dir = aimDir(ray.Origin, ray.Direction)
        if dir then S.hits.camray = S.hits.camray + 1; return Ray.new(ray.Origin, dir) end
        return ray
    end
    return nil
end

-- ============ hooks ============
local function installNamecall()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", nc(function(self, ...)
        if not active() or isCallerOurs() then return oldNamecall(self, ...) end
        local method = getnamecallmethod and getnamecallmethod()
        if not method then return oldNamecall(self, ...) end

        if Cfg.silent_camray and (method == "ScreenPointToRay" or method == "ViewportPointToRay") and self == S.camRef then
            local res = camRayResult(oldNamecall, self, ...)
            if res then return res end
            return oldNamecall(self, ...)
        end

        if Cfg.silent_raycast and self == workspace and ANY_CAST[method] then
            local a = { self, ... }
            if redirectCast(method, a) then
                return oldNamecall(unpack(a))
            end
        end

        return oldNamecall(self, ...)
    end))
    S.oldNamecall = oldNamecall
end

-- remember scripts that write camera.CFrame -> real camera controllers
local function installNewindex()
    local oldNewIndex
    oldNewIndex = hookmetamethod(game, "__newindex", nc(function(self, key, value)
        if key == "CFrame" and self == S.camRef and not isCallerOurs() then
            local sc = callerScript()
            if sc then S.camWriters[sc] = true end
        end
        return oldNewIndex(self, key, value)
    end))
    S.oldNewIndex = oldNewIndex
end

local function installIndex()
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", nc(function(self, key)
        if active() and not isCallerOurs() then
            -- 1. camera CFrame read: hand an aimed CFrame to non-controller scripts
            if Cfg.silent_camcf and key == "CFrame" and self == S.camRef and S.camCF then
                local sc = callerScript()
                if sc and shouldSpoofCam(sc) then
                    local ok, aimed = pcall(CFrame.lookAt, S.camCF.Position, S.silent.pos)
                    if ok and aimed then
                        S.hits.camcf = S.hits.camcf + 1
                        return aimed
                    end
                end
            end

            -- 2. camera ray methods grabbed as values: local f = camera.ViewportPointToRay; f(camera, x, y)
            if Cfg.silent_camray and (key == "ScreenPointToRay" or key == "ViewportPointToRay") and self == S.camRef then
                local orig = oldIndex(self, key)
                if type(orig) == "function" then
                    return nc(function(obj, ...)
                        if active() and not isCallerOurs() then
                            local res = camRayResult(orig, obj, ...)
                            if res then return res end
                        end
                        return orig(obj, ...)
                    end)
                end
            end

            -- 3. workspace cast methods grabbed as values: local c = workspace.Raycast; c(workspace, ...)
            if Cfg.silent_raycast and self == workspace and ANY_CAST[key] then
                local orig = oldIndex(self, key)
                if type(orig) == "function" then
                    return nc(function(obj, ...)
                        if active() and not isCallerOurs() then
                            local a = { obj, ... }
                            if redirectCast(key, a) then return orig(unpack(a)) end
                        end
                        return orig(obj, ...)
                    end)
                end
            end

            -- 4. Mouse.Hit / HitPosition / Target / UnitRay
            if Cfg.silent_mouse then
                local mouse = S.mouse
                if mouse and self == mouse then
                    if key == "Hit" then S.hits.mouse = S.hits.mouse + 1; return CFrame.new(S.silent.pos) end
                    if key == "HitPosition" then S.hits.mouse = S.hits.mouse + 1; return S.silent.pos end
                    if key == "Target" then S.hits.mouse = S.hits.mouse + 1; return S.silent.part end
                    if key == "UnitRay" then
                        local base = S.camCF and S.camCF.Position or S.silent.pos
                        local dir = S.silent.pos - base
                        if dir.Magnitude > 0.01 then
                            S.hits.mouse = S.hits.mouse + 1
                            return Ray.new(base, dir.Unit)
                        end
                    end
                end
            end
        end
        return oldIndex(self, key)
    end))
    S.oldIndex = oldIndex
end

local function installHooks()
    if S.hooked or not hookmetamethod then return end
    S.hooked = true
    pcall(function() S.mouse = LP:GetMouse() end)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then S.camRef = cam; S.camCF = cam.CFrame; S.camLook = cam.CFrame.LookVector end
    end)
    pcall(installIndex)
    pcall(installNamecall)
    pcall(installNewindex)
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

        local t = Drawing.new("Text")
        t.Size = 13
        t.Center = true
        t.Outline = true
        t.OutlineColor = Color3.fromRGB(0, 0, 0)
        t.Transparency = 0.9
        S.lock = t
    end
    local cam = S.camRef
    if not cam then return end
    local vp = cam.ViewportSize
    local acc = Cfg.accent or Color3.fromRGB(175, 120, 255)
    local locked = S.silent.target ~= nil

    local silentCircle = Cfg.silent and Cfg.silent_show_fov
    local aimCircle = Cfg.aimbot and Cfg.aimbot_show_fov
    local c = S.circle
    c.Visible = silentCircle or aimCircle
    if c.Visible then
        local deg = silentCircle and Cfg.silent_fov or Cfg.aimbot_fov
        c.Position = Vector2.new(vp.X / 2, vp.Y / 2)
        c.Radius = math.max(fovRadius(deg), 1)
        c.Color = (silentCircle and locked and Color3.fromRGB(120, 255, 150)) or acc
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

    local txt = S.lock
    local showLock = (Cfg.silent and Cfg.silent_show_fov) and true or false
    txt.Visible = showLock
    if showLock then
        local h = S.hits
        local counters = string.format(" [mouse %d ray %d cast %d cam %d]", h.mouse, h.camray, h.raycast, h.camcf)
        if locked then
            txt.Text = "SILENT LOCK · " .. tostring(S.silent.target.name) .. counters
            txt.Color = Color3.fromRGB(120, 255, 150)
        else
            txt.Text = "SILENT · no target"
            txt.Color = Color3.fromRGB(160, 164, 176)
        end
        txt.Position = Vector2.new(vp.X / 2, vp.Y / 2 + math.max(fovRadius(Cfg.silent_fov), 1) + 12)
    end
end

local function refresh()
    local cam = workspace.CurrentCamera
    if not cam then return end
    S.camRef = cam
    S.camCF = cam.CFrame
    S.camLook = cam.CFrame.LookVector

    -- silent aim target
    if Cfg.silent then
        local t = pickTarget(Cfg.silent_hitbox, Cfg.silent_fov, Cfg.silent_wallcheck, Cfg.silent_team, Cfg.silent_targets)
        if t then
            local prev = S.silent.chosen
            if not prev or prev.char ~= t.char then
                S.silent.ok = (math.random(1, 100) <= (Cfg.silent_hitchance or 100))
            end
        end
        S.silent.chosen = t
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
    installHooks()
    U.RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
end

function Aim.Cleanup()
    for _, o in ipairs({ S.circle, S.snap, S.lock }) do
        if o and o.Remove then pcall(function() o:Remove() end) end
    end
    if S.oldIndex then pcall(function() hookmetamethod(game, "__index", S.oldIndex) end) end
    if S.oldNamecall then pcall(function() hookmetamethod(game, "__namecall", S.oldNamecall) end) end
    if S.oldNewIndex then pcall(function() hookmetamethod(game, "__newindex", S.oldNewIndex) end) end
end

return Aim
