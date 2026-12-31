-- Shiza v14 / aimbot: silent aim rewritten on the Vape/Aether/Universal pattern
-- (single __namecall hook dispatching per method + Ray.new function hook + ControlScript/ControlModule ignore list
--  + RaycastParams whitelist guard + per-call target pick), camera aimbot, degree FOV (0..90)

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local unpack = unpack or table.unpack
local nc = newcclosure or function(f) return f end
local typeof = typeof or type

local Aim = {}
local S = {
    silent = { target = nil, char = nil, part = nil, pos = nil },
    cam    = { target = nil, char = nil, part = nil, root = nil, pos = nil, dist = nil, held = false, toggled = false },
    circle = nil, snap = nil, camsnap = nil, lock = nil,
    oldIndex = nil, oldNamecall = nil, oldNewIndex = nil, hooked = false,
    inputHooked = false,
    camRef = nil, camCF = nil, camLook = nil,
    hits = { raycast = 0, ray = 0, camray = 0, rayfn = 0 },
    camWriters = setmetatable({}, { __mode = "k" }),
    whitelistParams = nil,
}

-- scripts whose rays must never be touched (camera controller etc.)
local IGNORED_SCRIPTS = {
    "ControlScript", "ControlModule", "CameraScript", "CameraModule", "PlayerScripts",
}

local RayNew = Ray.new
local RaycastParamsNew = RaycastParams and RaycastParams.new
local EnumRayFilter = (Enum and Enum.RaycastFilterType) or {}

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

-- picks the closest-to-crosshair valid enemy; origin is only used for wall check
local function pickTarget(origin, hitbox, fovDeg, wallcheck, teamCheck, targets)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local radius = math.max(fovRadius(fovDeg), 1)
    local lpRoot = U.root(LP)
    local fromPos = origin or cam.CFrame.Position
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
                            if wallcheck then visible = U.visible(fromPos, part.Position) end
                            if visible then
                                e.part = part
                                e.root = root
                                e.screen = d
                                e.hp = healthOf(e.char)
                                best, bestD = e, d
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function silentTargetAt(origin)
    if not Cfg.silent then return nil end
    if math.random(1, 100) > (Cfg.silent_hitchance or 100) then return nil end
    return pickTarget(origin, Cfg.silent_hitbox, Cfg.silent_fov, Cfg.silent_wallcheck, Cfg.silent_team, Cfg.silent_targets)
end

local function isCallerOurs()
    return checkcaller and checkcaller()
end

-- true for camera/controls scripts and for any script that writes camera.CFrame
local function ignoredCaller()
    if type(getcallingscript) ~= "function" then return false end
    local ok, sc = pcall(getcallingscript)
    if not ok or not sc then return false end
    if S.camWriters[sc] then return true end
    local label = sc
    local okn, n2 = pcall(function() return sc.Name end)
    if okn and type(n2) == "string" then label = n2 end
    local name = string.lower(tostring(label))
    for _, ig in ipairs(IGNORED_SCRIPTS) do
        if string.find(name, string.lower(ig), 1, true) then return true end
    end
    return false
end

-- skip non-shot rays: too short, or pointing away from where the player is looking
local function plausibleShot(origin, direction)
    if not origin or not direction then return false end
    local len = direction.Magnitude
    if not len or len < 20 then return false end
    local cam = workspace.CurrentCamera
    local camPos = cam and cam.CFrame.Position
    if camPos and (origin - camPos).Magnitude > 40 then
        local ch = LP and LP.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local head = ch and ch:FindFirstChild("Head")
        local nearRoot = root and (origin - root.Position).Magnitude <= 25
        local nearHead = head and (origin - head.Position).Magnitude <= 25
        if not nearRoot and not nearHead then return false end
    end
    if cam then
        local ok, dot = pcall(function() return (direction / len):Dot(cam.CFrame.LookVector) end)
        if ok and dot ~= nil then
            local cos = math.cos(math.rad(math.clamp(Cfg.silent_fov or 20, 0, 90) + 15))
            return dot >= cos
        end
    end
    return true
end

-- aimed direction with the original ray length
local function aimedDir(origin, direction, part)
    if not origin or not direction or not part then return nil end
    local d = part.Position - origin
    if d.Magnitude < 0.01 then return nil end
    return d.Unit * direction.Magnitude
end

-- ============ hook dispatch (Vape/Aether style) ============
-- args[1] = first call arg (self stripped). Returns replacement values, or nil to let the original call run.
local Hooks = {}

local function wallbangResult(part, origin)
    local closest = part.Position
    if part.GetClosestPointOnSurface then
        local ok, p = pcall(function() return part:GetClosestPointOnSurface(origin) end)
        if ok and p then closest = p end
    end
    -- FindPartOnRay* return: part, position, normal, material
    return { part, closest, (closest - origin).Unit, part.Material or Enum.Material.Plastic }
end

Hooks.Raycast = function(args)
    local origin, direction, params = args[1], args[2], args[3]
    if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" then return nil end
    -- skip whitelist-style queries (game's own checks)
    if params and params.FilterType ~= nil and EnumRayFilter.Exclude and params.FilterType ~= EnumRayFilter.Exclude then
        return nil
    end
    if not plausibleShot(origin, direction) then return nil end
    local e = silentTargetAt(origin)
    if not e then return nil end
    local dir = aimedDir(origin, direction, e.part)
    if not dir then return nil end
    if Cfg.silent_wallbang and RaycastParamsNew then
        local p = RaycastParamsNew()
        p.FilterType = EnumRayFilter.Include
        p.FilterDescendantsInstances = { e.part }
        args[3] = p
    end
    args[2] = dir
    S.hits.raycast = S.hits.raycast + 1
    return nil
end

local function rayHook(args)
    local ray = args[1]
    if not ray or typeof(ray) ~= "Ray" then return nil end
    local origin, direction = ray.Origin, ray.Direction
    if not plausibleShot(origin, direction) then return nil end
    local e = silentTargetAt(origin)
    if not e then return nil end
    if Cfg.silent_wallbang then
        S.hits.ray = S.hits.ray + 1
        return wallbangResult(e.part, origin)
    end
    local dir = aimedDir(origin, direction, e.part)
    if not dir then return nil end
    args[1] = RayNew(origin, dir)
    S.hits.ray = S.hits.ray + 1
    return nil
end

Hooks.FindPartOnRay = rayHook
Hooks.FindPartOnRayWithIgnoreList = rayHook
Hooks.FindPartOnRayWithWhitelist = rayHook

local function cameraRayHook(args)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local e = silentTargetAt(cam.CFrame.Position)
    if not e then return nil end
    local dir = e.part.Position - cam.CFrame.Position
    if dir.Magnitude < 0.01 then return nil end
    S.hits.camray = S.hits.camray + 1
    return { RayNew(cam.CFrame.Position, dir.Unit) }
end

Hooks.ScreenPointToRay = cameraRayHook
Hooks.ViewportPointToRay = cameraRayHook

local HOOKED_METHODS = {}
for k in pairs(Hooks) do HOOKED_METHODS[k] = true end

-- ============ hook installation ============
local function installNamecall()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", nc(function(...)
        if not Cfg.silent or isCallerOurs() then return oldNamecall(...) end
        local method = getnamecallmethod and getnamecallmethod()
        if not method or not HOOKED_METHODS[method] then return oldNamecall(...) end
        if ignoredCaller() then return oldNamecall(...) end

        local self = ...
        if (method == "ScreenPointToRay" or method == "ViewportPointToRay") and self ~= workspace.CurrentCamera then
            return oldNamecall(...)
        end
        local args = { select(2, ...) }
        local fn = Hooks[method]
        local res = fn(args)
        if res then return unpack(res) end
        if method == "ScreenPointToRay" or method == "ViewportPointToRay" then
            return oldNamecall(...)
        end
        return oldNamecall(self, unpack(args))
    end))
    S.oldNamecall = oldNamecall
end

-- Ray.new hook: games that build the ray themselves then cast it
local function installRayNew()
    if type(hookfunction) ~= "function" then return end
    pcall(function()
        hookfunction(RayNew, nc(function(origin, direction)
            if isCallerOurs() or not Cfg.silent then return RayNew(origin, direction) end
            if ignoredCaller() then return RayNew(origin, direction) end
            if typeof(origin) == "Vector3" and typeof(direction) == "Vector3" and plausibleShot(origin, direction) then
                local e = silentTargetAt(origin)
                if e then
                    local dir = aimedDir(origin, direction, e.part)
                    if dir then
                        S.hits.rayfn = S.hits.rayfn + 1
                        return RayNew(origin, dir)
                    end
                end
            end
            return RayNew(origin, direction)
        end))
    end)
end

-- track scripts that write camera.CFrame -> camera controller
local function installNewindex()
    local oldNewIndex
    oldNewIndex = hookmetamethod(game, "__newindex", nc(function(self, key, value)
        if key == "CFrame" and self == workspace.CurrentCamera and not isCallerOurs() then
            if type(getcallingscript) == "function" then
                local ok, sc = pcall(getcallingscript)
                if ok and sc then S.camWriters[sc] = true end
            end
        end
        return oldNewIndex(self, key, value)
    end))
    S.oldNewIndex = oldNewIndex
end

local function installHooks()
    if S.hooked or not hookmetamethod then return end
    S.hooked = true
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then S.camRef = cam; S.camCF = cam.CFrame; S.camLook = cam.CFrame.LookVector end
    end)
    pcall(installNamecall)
    pcall(installNewindex)
    pcall(installRayNew)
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
    local mode = Cfg.aimbot_mode or "Always"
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
            if (Cfg.aimbot_mode or "Always") == "Toggle Key" then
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

local function pickAimTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local radius = math.max(fovRadius(Cfg.aimbot_fov or 25), 1)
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

-- ============ overlays ============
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
    local cam = workspace.CurrentCamera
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
                    .. string.format(" [cast %d ray %d cam %d rayfn %d]", h.raycast, h.ray, h.camray, h.rayfn)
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

    -- silent aim: preview target for overlay (hooks pick their own target at call time)
    if Cfg.silent then
        local t = pickTarget(cam.CFrame.Position, Cfg.silent_hitbox, Cfg.silent_fov, Cfg.silent_wallcheck, Cfg.silent_team, Cfg.silent_targets)
        S.silent.target = t
        S.silent.char = t and t.char or nil
        S.silent.part = t and t.part or nil
        S.silent.pos = t and t.part and t.part.Position or nil
    else
        S.silent.target, S.silent.char, S.silent.part, S.silent.pos = nil, nil, nil, nil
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
    if S.oldNamecall then pcall(function() hookmetamethod(game, "__namecall", S.oldNamecall) end) end
    if S.oldNewIndex then pcall(function() hookmetamethod(game, "__newindex", S.oldNewIndex) end) end
    pcall(function() U.RunService:UnbindFromRenderStep("ShizaAim") end)
end

return Aim
