-- Shiza v13 / aimbot: universal silent aim + full camera aimbot (activation modes, priority, sticky, prediction/lead, styles, jitter, hitbox fallback)

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local unpack = unpack or table.unpack
local nc = newcclosure or function(f) return f end
local typeof = typeof or type

local Aim = {}
local S = {
    silent = { target = nil, char = nil, part = nil, pos = nil, chosen = nil, ok = true },
    cam    = { target = nil, char = nil, part = nil, root = nil, pos = nil, held = false, toggled = false },
    circle = nil, snap = nil, camsnap = nil, lock = nil,
    oldIndex = nil, oldNamecall = nil, oldNewIndex = nil, hooked = false,
    inputHooked = false,
    mouse = nil,
    camRef = nil, camCF = nil, camLook = nil,
    hits = { mouse = 0, camray = 0, raycast = 0, camcf = 0, remote = 0 },
    shotAt = -1,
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

local function healthOf(model)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health or math.huge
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

-- only real shot rays: long, from the camera or our own character, inside the aim cone
local function nearOwnOrigin(origin)
    local camCF = S.camCF
    if camCF and (origin - camCF.Position).Magnitude <= 15 then return true end
    if LP then
        local ch = LP.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        if root and (origin - root.Position).Magnitude <= 12 then return true end
        local head = ch and ch:FindFirstChild("Head")
        if head and (origin - head.Position).Magnitude <= 12 then return true end
    end
    return false
end

local function isShotRay(origin, direction)
    if not origin or not direction then return false end
    local len = direction.Magnitude
    if not len or len < 20 then return false end
    if not nearOwnOrigin(origin) then return false end
    if S.camLook then
        local ok, dot = pcall(function() return (direction / len):Dot(S.camLook) end)
        if ok and dot ~= nil then
            local cos = math.cos(math.rad(math.clamp(Cfg.silent_fov or 20, 0, 90) + 10))
            return dot >= cos
        end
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

-- 0.12s window after an outbound remote: any script reading camera.CFrame then gets the aimed CFrame
local function inShotWindow()
    return (os.clock() - (S.shotAt or -1)) < 0.12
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

-- RemoteEvent args rewrite: Vector3 / CFrame / Ray inside the aim cone -> aimed at the silent target
local REMOTE_METHODS = { FireServer = true, InvokeServer = true, Fire = true }
local pack = table.pack or function(...) return { n = select("#", ...), ... } end

local function redirectRemoteArgs(a, n)
    local pos = S.silent.pos
    local cam = S.camRef
    if not pos or not cam then return false end
    local camPos = S.camCF and S.camCF.Position or cam.CFrame.Position
    local look = S.camLook or cam.CFrame.LookVector
    local fovCos = math.cos(math.rad(math.clamp(Cfg.silent_fov or 20, 0, 90) + 2))
    local aimed = false
    for i = 2, n do
        local v = a[i]
        local t = typeof(v)
        if t == "Vector3" then
            local mag = v.Magnitude
            if mag > 0.01 then
                local isDir = mag <= 4
                local dir
                if isDir then
                    dir = v / mag
                else
                    local rel = v - camPos
                    -- skip our own position / short local vectors
                    if rel.Magnitude > 5 then dir = rel.Unit end
                end
                if dir and dir:Dot(look) >= fovCos then
                    local toT = pos - (isDir and camPos or camPos)
                    if toT.Magnitude > 0.01 then
                        a[i] = isDir and (toT.Unit * mag) or pos
                        aimed = true
                    end
                end
            end
        elseif t == "Ray" then
            local d = v.Direction
            local m = d.Magnitude
            if m > 0.01 and (d / m):Dot(look) >= fovCos then
                local toT = pos - v.Origin
                if toT.Magnitude > 0.01 then
                    a[i] = Ray.new(v.Origin, toT.Unit * m)
                    aimed = true
                end
            end
        end
    end
    if aimed then
        S.hits.remote = S.hits.remote + 1
        S.shotAt = os.clock()
    end
    return aimed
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

        if Cfg.silent_remote and REMOTE_METHODS[method] then
            local p = pack(...)
            if redirectRemoteArgs(p, p.n) then
                return oldNamecall(self, unpack(p, 1, p.n))
            end
            S.shotAt = os.clock() -- any outbound remote opens the shot window for camera.CFrame reads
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
                local allow
                if sc then
                    allow = shouldSpoofCam(sc)
                else
                    allow = inShotWindow()
                end
                if allow then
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

-- ============ camera aimbot ============
local StatsSvc = nil
local function pingSec()
    if StatsSvc == nil then
        pcall(function() StatsSvc = game:GetService("Stats") end)
        if StatsSvc == nil then StatsSvc = false end
    end
    if StatsSvc then
        local ok, v = pcall(function()
            return StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue() / 1000
        end)
        if ok and type(v) == "number" and v > 0 then
            return math.clamp(v, 0.01, 0.4)
        end
    end
    return 0.08
end

local function velOf(obj)
    if not obj then return nil end
    local ok, v = pcall(function() return obj.AssemblyLinearVelocity end)
    if ok and typeof(v) == "Vector3" then return v end
    local ok2, v2 = pcall(function() return obj.Velocity end)
    if ok2 and typeof(v2) == "Vector3" then return v2 end
    return nil
end

local function camActive()
    if not Cfg.aimbot then return false end
    local mode = Cfg.aimbot_mode or "Hold Key"
    if mode == "Always" then return true end
    if mode == "Toggle Key" then return S.cam.toggled end
    return S.cam.held
end

local function installInput()
    if S.inputHooked then return end
    S.inputHooked = true
    U.UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Cfg.aimbot_key then
            if (Cfg.aimbot_mode or "Hold Key") == "Toggle Key" then
                S.cam.toggled = not S.cam.toggled
            else
                S.cam.held = true
            end
        end
    end)
    U.UIS.InputEnded:Connect(function(input)
        if input.KeyCode == Cfg.aimbot_key then
            S.cam.held = false
        end
    end)
end

-- full candidate scan for the camera aimbot: filters, FOV, priority, sticky
local function pickAimTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local radius = math.max(fovRadius(Cfg.aimbot_fov or 20), 1)
    local lpRoot = U.root(LP)
    if not lpRoot then return nil end
    local camPos = cam.CFrame.Position
    local maxDist = Cfg.aimbot_maxdist or 800
    local list = {}

    for _, e in ipairs(collect(Cfg.aimbot_targets or "Players")) do
        if isAlive(e.char) and not (e.plr and e.plr == LP) then
            if not (Cfg.aimbot_team and e.plr and U.sameTeam(e.plr)) then
                local root = e.char:FindFirstChild("HumanoidRootPart")
                local part = getPart(e.char, Cfg.aimbot_hitbox)
                if root and part then
                    local dist = (root.Position - lpRoot.Position).Magnitude
                    if dist <= maxDist and dist <= 1500 then
                        local sp, on = cam:WorldToViewportPoint(part.Position)
                        if on then
                            local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if d <= radius then
                                local visible = true
                                if Cfg.aimbot_wallcheck then visible = U.visible(camPos, part.Position) end
                                if visible then
                                    e.part, e.root, e.dist, e.screen, e.hp = part, root, dist, d, healthOf(e.char)
                                    list[#list + 1] = e
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if #list == 0 then return nil end

    -- sticky: keep the current target while it is still valid
    if Cfg.aimbot_sticky and S.cam.char then
        for _, e in ipairs(list) do
            if e.char == S.cam.char then return e end
        end
    end

    local prio = Cfg.aimbot_priority or "Crosshair"
    local best, bestKey = nil, math.huge
    for _, e in ipairs(list) do
        local key
        if prio == "Distance" then
            key = e.dist
        elseif prio == "Health" then
            key = e.hp * 1000 + e.screen
        else
            key = e.screen
        end
        if key < bestKey then best, bestKey = e, key end
    end
    return best
end

local function leadTime()
    return pingSec() * math.clamp(Cfg.aimbot_lead or 1, 0, 3)
end

local function aimPoint(e)
    local pos = e.part.Position
    if Cfg.aimbot_prediction then
        local v = velOf(e.root) or velOf(e.part)
        if v then pos = pos + v * leadTime() end
    end
    return pos
end

local function aimCamera(cam, targetPos, dt)
    local camPos = cam.CFrame.Position
    local look = targetPos
    local jitter = Cfg.aimbot_jitter or 0
    if jitter > 0 then
        local dist = (targetPos - camPos).Magnitude
        local off = dist * math.tan(math.rad(jitter))
        local rnd = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2
        look = targetPos + rnd * off
    end
    local want = CFrame.lookAt(camPos, look)
    local sm = math.clamp(Cfg.aimbot_smooth or 0, 0, 1)
    if sm <= 0 then
        cam.CFrame = want
        return
    end
    local style = Cfg.aimbot_style or "Ease"
    local frame = math.clamp((dt or 1 / 60) * 60, 0.05, 4)
    local alpha
    if style == "Linear" then
        alpha = math.clamp(sm * frame, 0, 1)
    elseif style == "Humanized" then
        alpha = 1 - (1 - sm) ^ frame
        alpha = math.clamp(alpha * (0.8 + math.random() * 0.4), 0, 1)
    else
        alpha = 1 - (1 - sm) ^ frame
        local cur = cam.CFrame.LookVector
        local wantDir = (look - camPos)
        if wantDir.Magnitude > 0.01 then
            local ang = math.deg(math.acos(math.clamp(cur:Dot(wantDir.Unit), -1, 1)))
            if ang < 2 then
                alpha = alpha * (0.35 + ang / 2 * 0.65)
            end
        end
    end
    cam.CFrame = cam.CFrame:Lerp(want, math.clamp(alpha, 0.001, 1))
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

        local a = Drawing.new("Line")
        a.Thickness = 1
        a.Transparency = 0.85
        S.camsnap = a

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
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local acc = Cfg.accent or Color3.fromRGB(175, 120, 255)
    local green = Color3.fromRGB(120, 255, 150)
    local locked = S.silent.target ~= nil
    local aimLocked = S.cam.target ~= nil

    local silentCircle = Cfg.silent and Cfg.silent_show_fov
    local aimCircle = Cfg.aimbot and Cfg.aimbot_show_fov
    local c = S.circle
    c.Visible = silentCircle or aimCircle
    if c.Visible then
        local deg = silentCircle and Cfg.silent_fov or Cfg.aimbot_fov
        c.Position = center
        c.Radius = math.max(fovRadius(deg), 1)
        local hot = (silentCircle and locked) or (aimCircle and aimLocked)
        c.Color = hot and green or acc
    end

    local tpos = S.silent.pos or S.cam.pos
    local s = S.snap
    local showSnap = Cfg.silent and Cfg.silent_snapline and tpos ~= nil
    s.Visible = showSnap
    if showSnap then
        local sp, on = cam:WorldToViewportPoint(tpos)
        if on then
            s.From = center
            s.To = Vector2.new(sp.X, sp.Y)
            s.Color = acc
        else
            s.Visible = false
        end
    end

    local as = S.camsnap
    local showAimSnap = Cfg.aimbot and Cfg.aimbot_show_snap and S.cam.pos ~= nil
    as.Visible = showAimSnap
    if showAimSnap then
        local sp, on = cam:WorldToViewportPoint(S.cam.pos)
        if on then
            as.From = center
            as.To = Vector2.new(sp.X, sp.Y)
            as.Color = green
        else
            as.Visible = false
        end
    end

    local txt = S.lock
    local showSilentTxt = Cfg.silent and Cfg.silent_show_fov
    local showAimTxt = Cfg.aimbot and Cfg.aimbot_show_fov
    txt.Visible = showSilentTxt or showAimTxt
    if txt.Visible then
        local lines = {}
        if showSilentTxt then
            if locked then
                local h = S.hits
                lines[#lines + 1] = "SILENT LOCK · " .. tostring(S.silent.target.name)
                    .. string.format(" [mouse %d ray %d cast %d cam %d rem %d]", h.mouse, h.camray, h.raycast, h.camcf, h.remote)
            else
                lines[#lines + 1] = "SILENT · no target"
            end
        end
        if showAimTxt then
            if aimLocked then
                lines[#lines + 1] = "AIM LOCK · " .. tostring(S.cam.target.name)
                    .. " · " .. tostring(math.floor((S.cam.target.dist or 0) + 0.5)) .. "m"
            else
                lines[#lines + 1] = "AIM · no target"
            end
        end
        txt.Text = table.concat(lines, "\n")
        txt.Color = (locked or aimLocked) and green or Color3.fromRGB(160, 164, 176)
        local deg = silentCircle and Cfg.silent_fov or Cfg.aimbot_fov
        txt.Position = Vector2.new(center.X, center.Y + math.max(fovRadius(deg), 1) + 12)
    end
end

local function refresh(dt)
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
    if camActive() then
        local t = pickAimTarget()
        S.cam.target = t
        S.cam.char = t and t.char or nil
        S.cam.part = t and t.part or nil
        S.cam.root = t and t.root or nil
        S.cam.dist = t and t.dist or nil
        S.cam.pos = t and aimPoint(t) or nil
        if S.cam.pos then aimCamera(cam, S.cam.pos, dt) end
    else
        S.cam.target, S.cam.char, S.cam.part, S.cam.root, S.cam.pos, S.cam.dist = nil, nil, nil, nil, nil, nil
    end
end

function Aim.Step(dt)
    refresh(dt)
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
    installInput()
    local bound = pcall(function()
        local prio = 201
        if Enum and Enum.RenderPriority and Enum.RenderPriority.Camera then
            prio = Enum.RenderPriority.Camera.Value + 1
        end
        U.RunService:BindToRenderStep("ShizaAim", prio, function(dt) Aim.Step(dt) end)
    end)
    if not bound then
        U.RunService.RenderStepped:Connect(function(dt) Aim.Step(dt) end)
    end
end

function Aim.Cleanup()
    for _, o in ipairs({ S.circle, S.snap, S.camsnap, S.lock }) do
        if o and o.Remove then pcall(function() o:Remove() end) end
    end
    if S.oldIndex then pcall(function() hookmetamethod(game, "__index", S.oldIndex) end) end
    if S.oldNamecall then pcall(function() hookmetamethod(game, "__namecall", S.oldNamecall) end) end
    if S.oldNewIndex then pcall(function() hookmetamethod(game, "__newindex", S.oldNewIndex) end) end
    pcall(function() U.RunService:UnbindFromRenderStep("ShizaAim") end)
end

return Aim
