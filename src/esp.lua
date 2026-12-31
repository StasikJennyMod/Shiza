-- Shiza v3 / esp (Drawing) + chams (Highlight)

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local HasDrawing = (Drawing ~= nil)
local cache = {}
local parentRef = U.uiParent()

local function mkDr()
    if not HasDrawing then return nil end
    local o = {
        box = Drawing.new("Square"),
        fill = Drawing.new("Square"),
        hpback = Drawing.new("Square"),
        hpfill = Drawing.new("Square"),
        name = Drawing.new("Text"),
        dist = Drawing.new("Text"),
        tracer = Drawing.new("Line"),
        hl = nil,
    }
    o.box.Filled = false
    o.box.Thickness = 1
    o.fill.Filled = true
    o.fill.Transparency = 0.35
    o.hpback.Filled = true
    o.hpfill.Filled = true
    o.name.Outline = true
    o.name.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.name.Size = 13
    o.dist.Center = true
    o.dist.Outline = true
    o.dist.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.dist.Size = 12
    o.tracer.Thickness = 1
    return o
end

local function mkHl()
    local h = Instance.new("Highlight")
    h.Name = U.tag("shz")
    h.FillColor = Cfg.accent or Color3.fromRGB(255, 59, 92)
    h.FillTransparency = 0.55
    h.OutlineColor = Color3.fromRGB(255, 255, 255)
    h.OutlineTransparency = 0.35
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Enabled = false
    h.Parent = parentRef
    return h
end

local function visSet(d, v)
    for _, o in pairs(d) do pcall(function() o.Visible = v end) end
end

local function destroyEntry(plr)
    local e = cache[plr]
    if not e then return end
    if e.dr then
        for _, o in pairs(e.dr) do
            if type(o) == "userdata" or type(o) == "table" then
                pcall(function() if o.Remove then o:Remove() end end)
            end
        end
    end
    if e.hl then e.hl:Destroy() end
    cache[plr] = nil
end

local Esp = {}

function Esp.Init(cfg) Cfg = cfg end

function Esp.Update()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local W, H = vp.X, vp.Y
    local lpRoot = U.root(LP)
    local lpPos = lpRoot and lpRoot.Position
    local acc = Cfg.accent or Color3.fromRGB(255, 59, 92)

    for plr in pairs(cache) do
        if not plr.Parent or not plr.Character then destroyEntry(plr) end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local e = cache[plr]
            if not e then
                e = { dr = mkDr(), hl = nil }
                cache[plr] = e
            end
            if not e.hl and (Cfg.esp_chams or not HasDrawing) then
                e.hl = mkHl()
            end

            local ch = plr.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local head = ch and ch:FindFirstChild("Head")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")

            local show = Cfg.esp and hrp ~= nil and head ~= nil and hum ~= nil and hum.Health > 0
            if show and U.sameTeam(plr) and not Cfg.esp_team then show = false end
            if show and lpPos then
                if (hrp.Position - lpPos).Magnitude > Cfg.esp_dist then show = false end
            end

            local rect
            if show then
                local top, onTop = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.55, 0))
                local bot, onBot = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.9, 0))
                if not (onTop and onBot) then
                    show = false
                else
                    local h = math.abs(bot.Y - top.Y)
                    local w = h * 0.48
                    local x = top.X - w / 2
                    local y = top.Y
                    if h < 3 or x > W or y > H or x + w < 0 or y + h < 0 then
                        show = false
                    else
                        rect = { x = x, y = y, w = w, h = h, cx = top.X, cy = top.Y }
                    end
                end
            end

            if e.hl then
                e.hl.Enabled = show and Cfg.esp_chams
                e.hl.Adornee = show and ch or nil
                e.hl.FillTransparency = 0.55
            end

            local dr = e.dr
            if dr then
                if not show then
                    visSet(dr, false)
                else
                    dr.box.Visible = Cfg.esp_box
                    if Cfg.esp_box then
                        dr.box.Position = Vector2.new(rect.x, rect.y)
                        dr.box.Size = Vector2.new(rect.w, rect.h)
                        dr.box.Color = acc
                    end

                    dr.fill.Visible = Cfg.esp_fill
                    if Cfg.esp_fill then
                        dr.fill.Position = Vector2.new(rect.x, rect.y)
                        dr.fill.Size = Vector2.new(rect.w, rect.h)
                        dr.fill.Color = acc
                    end

                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    dr.hpback.Visible = Cfg.esp_health
                    dr.hpfill.Visible = Cfg.esp_health
                    if Cfg.esp_health then
                        local bx = rect.x - 5
                        dr.hpback.Position = Vector2.new(bx, rect.y)
                        dr.hpback.Size = Vector2.new(2, rect.h)
                        dr.hpback.Color = Color3.fromRGB(15, 15, 15)
                        dr.hpback.Transparency = 0.35
                        dr.hpfill.Position = Vector2.new(bx, rect.y + rect.h * (1 - pct))
                        dr.hpfill.Size = Vector2.new(2, rect.h * pct)
                        dr.hpfill.Color = Color3.fromRGB(255 - math.floor(255 * pct), math.floor(220 * pct), 60)
                    end

                    dr.name.Visible = Cfg.esp_name
                    if Cfg.esp_name then
                        dr.name.Text = plr.Name
                        dr.name.Position = Vector2.new(rect.cx - #plr.Name * 3.4, rect.y - 15)
                        dr.name.Color = Color3.fromRGB(255, 255, 255)
                    end

                    dr.dist.Visible = Cfg.esp_distance
                    if Cfg.esp_distance then
                        local dd = lpPos and math.floor((hrp.Position - lpPos).Magnitude) or 0
                        dr.dist.Text = dd .. "m"
                        dr.dist.Position = Vector2.new(rect.cx, rect.y + rect.h + 1)
                        dr.dist.Color = Color3.fromRGB(205, 208, 218)
                    end

                    dr.tracer.Visible = Cfg.esp_tracer
                    if Cfg.esp_tracer then
                        dr.tracer.From = Cfg.esp_tracer_bottom and Vector2.new(W / 2, H) or Vector2.new(W / 2, H / 2)
                        dr.tracer.To = Vector2.new(rect.cx, rect.cy)
                        dr.tracer.Color = acc
                    end
                end
            end
        end
    end
end

function Esp.Cleanup()
    for plr in pairs(cache) do destroyEntry(plr) end
end

return Esp
