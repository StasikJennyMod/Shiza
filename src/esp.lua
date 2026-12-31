-- ShizaClient / esp (Drawing API based, with Highlight fallback)

local Util = ...
local U = Util
local Cfg = ...

local Players, RunService = U.Players, U.RunService
local LP = U.LP
local Camera = workspace.CurrentCamera

local HasDrawing = (Drawing ~= nil)
local D = {}

local function make()
    if not HasDrawing then return nil end
    local o = {
        box      = Drawing.new("Square"),
        fill     = Drawing.new("Square"),
        hpback   = Drawing.new("Square"),
        hpfill   = Drawing.new("Square"),
        name     = Drawing.new("Text"),
        dist     = Drawing.new("Text"),
        tracer   = Drawing.new("Line"),
        healthTx = Drawing.new("Text"),
    }
    o.box.Filled = false
    o.box.Thickness = 1
    o.fill.Filled = true
    o.fill.Transparency = 0.5
    o.hpback.Filled = true
    o.hpfill.Filled = true
    o.name.Center = false
    o.name.Outline = true
    o.name.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.name.Size = 13
    o.name.Font = 2
    o.dist.Center = true
    o.dist.Outline = true
    o.dist.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.dist.Size = 12
    o.dist.Font = 2
    o.tracer.Thickness = 1
    o.healthTx.Center = true
    o.healthTx.Outline = true
    o.healthTx.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.healthTx.Size = 10
    o.healthTx.Font = 2
    return o
end

local cache = {}   -- plr -> { dr = drawing set, hl = Highlight }

local function setVisible(d, v)
    for _, v2 in pairs(d) do v2.Visible = v end
end

local function destroyEntry(plr)
    local e = cache[plr]
    if not e then return end
    if e.hl then e.hl:Destroy() end
    if e.dr then
        for _, v in pairs(e.dr) do
            if v.Remove then v:Remove() end
        end
    end
    cache[plr] = nil
end

local Esp = {}

function Esp.Init(cfg)
    Cfg = cfg
    Esp.cfg = cfg
end

function Esp.Update()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local W, H = vp.X, vp.Y
    local center = Vector2.new(W / 2, H / 2)

    local lpRoot = U.root(LP)
    local lpPos = lpRoot and lpRoot.Position

    for plr, e in pairs(cache) do
        if not plr.Parent or not plr.Character then destroyEntry(plr) end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local e = cache[plr]
            if not e then
                e = { dr = make(), hl = nil }
                if not HasDrawing then
                    e.hl = Instance.new("Highlight")
                    e.hl.Name = U.tag("shz")
                    e.hl.Parent = (gethui and gethui()) or game:GetService("CoreGui")
                end
                cache[plr] = e
            end

            local ch = plr.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local head = ch and ch:FindFirstChild("Head")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")

            local show = Cfg.esp and hrp ~= nil and head ~= nil and hum ~= nil and hum.Health > 0
            if show and U.sameTeam(plr) and not Cfg.esp_team then show = false end
            if show and lpPos then
                local d = (hrp.Position - lpPos).Magnitude
                if d > Cfg.esp_dist then show = false end
            end

            local boxRect
            if show then
                local headPos = head.Position + Vector3.new(0, 0.6, 0)
                local footPos = hrp.Position - Vector3.new(0, 2.9, 0)
                local top, onTop = cam:WorldToViewportPoint(headPos)
                local bot, onBot = cam:WorldToViewportPoint(footPos)
                if not (onTop and onBot) then show = false end
                if show then
                    local h = math.abs(bot.Y - top.Y)
                    local w = h * 0.48
                    local x = top.X - w / 2
                    local y = top.Y
                    boxRect = { x = x, y = y, w = w, h = h, cx = top.X, cy = top.Y }
                    if h < 3 or x > W or y > H or x + w < 0 or y + h < 0 then show = false end
                end
            end

            if e.hl then
                e.hl.Enabled = show and Cfg.esp_fill
                e.hl.Adornee = ch
                e.hl.FillColor = Color3.fromRGB(255, 72, 92)
                e.hl.FillTransparency = 0.6
                e.hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                e.hl.OutlineTransparency = 0.4
            end

            local dr = e.dr
            if dr then
                if not show then
                    setVisible(dr, false)
                else
                    local r = boxRect
                    local col = Cfg.accent or Color3.fromRGB(255, 72, 92)
                    -- box
                    dr.box.Visible = Cfg.esp_box
                    if Cfg.esp_box then
                        dr.box.Position = Vector2.new(r.x, r.y)
                        dr.box.Size = Vector2.new(r.w, r.h)
                        dr.box.Color = col
                        dr.box.Transparency = 0.95
                    end
                    -- fill
                    dr.fill.Visible = Cfg.esp_fill
                    if Cfg.esp_fill then
                        dr.fill.Position = Vector2.new(r.x, r.y)
                        dr.fill.Size = Vector2.new(r.w, r.h)
                        dr.fill.Color = col
                    end
                    -- health
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    dr.hpback.Visible = Cfg.esp_health
                    dr.hpfill.Visible = Cfg.esp_health
                    if Cfg.esp_health then
                        local bx = r.x - 5
                        dr.hpback.Position = Vector2.new(bx, r.y)
                        dr.hpback.Size = Vector2.new(2, r.h)
                        dr.hpback.Color = Color3.fromRGB(15, 15, 15)
                        dr.hpback.Transparency = 0.4
                        dr.hpfill.Position = Vector2.new(bx, r.y + r.h * (1 - pct))
                        dr.hpfill.Size = Vector2.new(2, r.h * pct)
                        dr.hpfill.Color = Color3.fromRGB(255 - math.floor(255 * pct), 220 * pct, 60)
                    end
                    -- name
                    dr.name.Visible = Cfg.esp_name
                    if Cfg.esp_name then
                        dr.name.Text = plr.Name
                        dr.name.Position = Vector2.new(r.x + r.w / 2 - #plr.Name * 3.4, r.y - 16)
                        dr.name.Color = Color3.fromRGB(255, 255, 255)
                    end
                    -- distance
                    dr.dist.Visible = Cfg.esp_distance
                    if Cfg.esp_distance then
                        local dd = lpPos and math.floor((hrp.Position - lpPos).Magnitude) or 0
                        dr.dist.Text = dd .. "m"
                        dr.dist.Position = Vector2.new(r.x + r.w / 2, r.y + r.h + 2)
                        dr.dist.Color = Color3.fromRGB(210, 210, 220)
                    end
                    -- tracer
                    dr.tracer.Visible = Cfg.esp_tracer
                    if Cfg.esp_tracer then
                        local from = Cfg.esp_tracer_bottom
                            and Vector2.new(W / 2, H)
                            or center
                        dr.tracer.From = from
                        dr.tracer.To = Vector2.new(r.cx, r.cy)
                        dr.tracer.Color = col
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
