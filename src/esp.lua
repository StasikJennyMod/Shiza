-- Shiza v5 / esp — Drawing boxes (full/corners), tracer, weapon, rainbow, chams

local Util, Cfg = ...
local U = Util
local Players, LP = U.Players, U.LP

local HasDrawing = (Drawing ~= nil)
local cache = {}
local parentRef = U.uiParent()

local function newDr()
    if not HasDrawing then return nil end
    local o = {
        box = Drawing.new("Square"),
        c1 = Drawing.new("Line"), c2 = Drawing.new("Line"),
        c3 = Drawing.new("Line"), c4 = Drawing.new("Line"),
        c5 = Drawing.new("Line"), c6 = Drawing.new("Line"),
        c7 = Drawing.new("Line"), c8 = Drawing.new("Line"),
        fill = Drawing.new("Square"),
        hpback = Drawing.new("Square"),
        hpfill = Drawing.new("Square"),
        name = Drawing.new("Text"),
        dist = Drawing.new("Text"),
        weapon = Drawing.new("Text"),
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
    o.weapon.Center = true
    o.weapon.Outline = true
    o.weapon.OutlineColor = Color3.fromRGB(0, 0, 0)
    o.weapon.Size = 12
    o.tracer.Thickness = 1
    for i = 1, 8 do
        local ln = o["c" .. i]
        ln.Thickness = 1
    end
    return o
end

local function mkHl()
    local h = Instance.new("Highlight")
    h.Name = U.tag("shz")
    h.FillTransparency = 0.55
    h.OutlineColor = Color3.fromRGB(255, 255, 255)
    h.OutlineTransparency = 0.35
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Enabled = false
    h.Parent = parentRef
    return h
end

local function allOff(d, hideHl)
    for k, o in pairs(d) do
        if k ~= "hl" then pcall(function() o.Visible = false end) end
    end
end

local function destroyEntry(plr)
    local e = cache[plr]
    if not e then return end
    if e.dr then
        for _, o in pairs(e.dr) do
            pcall(function() if o.Remove then o:Remove() end end)
        end
    end
    if e.hl then e.hl:Destroy() end
    cache[plr] = nil
end

local Esp = {}

function Esp.Init(cfg) Cfg = cfg end

local function weaponOf(ch)
    if not ch then return "" end
    local t = ch:FindFirstChildOfClass("Tool")
    return t and t.Name or ""
end

function Esp.Update()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local W, H = vp.X, vp.Y
    local lpRoot = U.root(LP)
    local lpPos = lpRoot and lpRoot.Position
    local baseAcc = Cfg.accent or Color3.fromRGB(175, 120, 255)
    local rainbow = Cfg.esp_rainbow and Color3.fromHSV((tick() % 5) / 5, 0.65, 1) or nil
    local acc = rainbow or baseAcc
    local corners = Cfg.esp_box_style == "Corners"

    for plr in pairs(cache) do
        if not plr.Parent or not plr.Character then destroyEntry(plr) end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local e = cache[plr]
            if not e then
                e = { dr = newDr(), hl = nil }
                cache[plr] = e
            end
            if not e.hl and (Cfg.esp_chams or not HasDrawing) then e.hl = mkHl() end

            local ch = plr.Character
            local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
            local head = ch and ch:FindFirstChild("Head")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")

            local show = Cfg.esp and hrp ~= nil and head ~= nil and hum ~= nil and hum.Health > 0
            if show and U.sameTeam(plr) and not Cfg.esp_team then show = false end
            if show and lpPos and (hrp.Position - lpPos).Magnitude > Cfg.esp_dist then show = false end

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

            local color = acc
            local vis = false
            if show and Cfg.esp_visible_color then
                vis = U.visible(cam.CFrame.Position, head.Position)
                if not vis then color = Color3.fromRGB(130, 134, 148) end
            end

            if e.hl then
                e.hl.Enabled = show and Cfg.esp_chams
                e.hl.Adornee = show and ch or nil
                e.hl.FillColor = color
            end

            local dr = e.dr
            if dr then
                if not show then
                    allOff(dr)
                else
                    -- box / corners
                    dr.box.Visible = Cfg.esp_box and not corners
                    if dr.box.Visible then
                        dr.box.Position = Vector2.new(rect.x, rect.y)
                        dr.box.Size = Vector2.new(rect.w, rect.h)
                        dr.box.Color = color
                    end
                    local cl = math.min(rect.w, rect.h) * 0.28
                    for i = 1, 8 do
                        dr["c" .. i].Visible = Cfg.esp_box and corners
                    end
                    if Cfg.esp_box and corners then
                        local x, y, w, h = rect.x, rect.y, rect.w, rect.h
                        local segs = {
                            { x, y, x + cl, y }, { x, y, x, y + cl },             -- tl
                            { x + w, y, x + w - cl, y }, { x + w, y, x + w, y + cl }, -- tr
                            { x, y + h, x + cl, y + h }, { x, y + h, x, y + h - cl }, -- bl
                            { x + w, y + h, x + w - cl, y + h }, { x + w, y + h, x + w, y + h - cl }, -- br
                        }
                        for i, s in ipairs(segs) do
                            local ln = dr["c" .. i]
                            ln.From = Vector2.new(s[1], s[2])
                            ln.To = Vector2.new(s[3], s[4])
                            ln.Color = color
                        end
                    end

                    dr.fill.Visible = Cfg.esp_fill
                    if Cfg.esp_fill then
                        dr.fill.Position = Vector2.new(rect.x, rect.y)
                        dr.fill.Size = Vector2.new(rect.w, rect.h)
                        dr.fill.Color = color
                        dr.fill.Transparency = 1 - (Cfg.esp_fill_trans / 100)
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
                        dr.name.Color = color
                    end

                    dr.dist.Visible = Cfg.esp_distance
                    if Cfg.esp_distance then
                        local dd = lpPos and math.floor((hrp.Position - lpPos).Magnitude) or 0
                        dr.dist.Text = dd .. "m"
                        dr.dist.Position = Vector2.new(rect.cx, rect.y + rect.h + 1)
                        dr.dist.Color = Color3.fromRGB(205, 208, 218)
                    end

                    local wp = weaponOf(ch)
                    dr.weapon.Visible = Cfg.esp_weapon and wp ~= ""
                    if dr.weapon.Visible then
                        dr.weapon.Text = wp
                        dr.weapon.Position = Vector2.new(rect.cx, rect.y + rect.h + 15)
                        dr.weapon.Color = Color3.fromRGB(205, 208, 218)
                    end

                    dr.tracer.Visible = Cfg.esp_tracer
                    if Cfg.esp_tracer then
                        dr.tracer.From = Cfg.esp_tracer_bottom and Vector2.new(W / 2, H) or Vector2.new(W / 2, H / 2)
                        dr.tracer.To = Vector2.new(rect.cx, rect.cy)
                        dr.tracer.Color = color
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
