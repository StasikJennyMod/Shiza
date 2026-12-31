-- Shiza v4 / gui — dark icon-rail layout, card sections

local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local C = {
    bg      = Color3.fromRGB(16, 17, 22),
    rail    = Color3.fromRGB(11, 12, 16),
    card    = Color3.fromRGB(22, 23, 30),
    ctrl    = Color3.fromRGB(30, 32, 41),
    line    = Color3.fromRGB(255, 255, 255),
    text    = Color3.fromRGB(236, 238, 242),
    muted   = Color3.fromRGB(128, 132, 145),
    dim     = Color3.fromRGB(90, 94, 106),
}

local ICONS = {
    Visuals = "◉",
    Aimbot = "◎",
    Move = "➤",
    Misc = "⚙",
    Config = "≡",
}

local function mk(c, p, par)
    local i = Instance.new(c)
    if p then for k, v in pairs(p) do i[k] = v end end
    if par then i.Parent = par end
    return i
end

local function rnd(i, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = i
    return c
end

local function line(i, t)
    local s = Instance.new("UIStroke")
    s.Color = C.line
    s.Transparency = t or 0.93
    s.Thickness = 1
    s.Parent = i
    return s
end

local function tw(i, d, p)
    local t = TS:Create(i, TweenInfo.new(d or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
    t:Play()
    return t
end

local function uiParent()
    local p
    pcall(function() if gethui then p = gethui() end end)
    if p then return p end
    pcall(function() p = game:GetService("CoreGui") end)
    return p or game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local Gui = {}
Gui.__index = Gui

function Gui.new(cfg)
    local self = setmetatable({}, Gui)
    self.acc = cfg.accent or Color3.fromRGB(255, 59, 92)
    self.tabs = {}
    self.curTab = nil
    self.W, self.H = 560, 408
    self.RAIL = 58
    self.HEAD = 50

    self.sg = mk("ScreenGui", {
        Name = "shz_" .. string.format("%x", math.random(0x100000, 0xFFFFFF)),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, uiParent())

    local main = mk("Frame", {
        Name = "Main",
        Size = UDim2.new(0, self.W, 0, self.H),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.sg)
    self.main = main
    rnd(main, 12)
    line(main, 0.9)

    -- rail
    local rail = mk("Frame", {
        Name = "Rail",
        Size = UDim2.new(0, self.RAIL, 1, 0),
        BackgroundColor3 = C.rail,
        BorderSizePixel = 0,
    }, main)

    mk("Frame", { -- rail separator
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = C.line,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
    }, rail)

    local logo = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 34),
        Position = UDim2.new(0.5, -17, 0, 12),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, rail)
    rnd(logo, 9)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "s",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 17,
    }, logo)

    self.railList = mk("Frame", {
        Size = UDim2.new(1, -14, 1, -80),
        Position = UDim2.new(0, 7, 0, 62),
        BackgroundTransparency = 1,
    }, rail)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Center }, self.railList)

    -- header
    local head = mk("Frame", {
        Name = "Head",
        Size = UDim2.new(1, -self.RAIL, 0, self.HEAD),
        Position = UDim2.new(0, self.RAIL, 0, 0),
        BackgroundTransparency = 1,
    }, main)
    self.headTitle = mk("TextLabel", {
        Size = UDim2.new(0, 260, 0, 22),
        Position = UDim2.new(0, 16, 0, 14),
        BackgroundTransparency = 1,
        Text = "shiza",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, head)
    self.headSub = mk("TextLabel", {
        Size = UDim2.new(0, 260, 0, 14),
        Position = UDim2.new(0, 16, 0, 32),
        BackgroundTransparency = 1,
        Text = "degrade · v4",
        TextColor3 = C.dim,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, head)

    local function winBtn(txt, x, cb)
        local b = mk("TextButton", {
            Size = UDim2.new(0, 28, 0, 28),
            Position = UDim2.new(1, x, 0, 11),
            BackgroundTransparency = 1,
            Text = txt,
            TextColor3 = C.dim,
            Font = Enum.Font.GothamMedium,
            TextSize = 15,
            AutoButtonColor = false,
        }, head)
        rnd(b, 7)
        b.MouseEnter:Connect(function() b.TextColor3 = C.text; b.BackgroundTransparency = 0.9 end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.dim; b.BackgroundTransparency = 1 end)
        b.MouseButton1Click:Connect(cb)
        return b
    end
    winBtn("×", -38, function() self:SetVisible(false) end)
    winBtn("–", -68, function() self:SetVisible(false) end)

    -- content area
    self.content = mk("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -self.RAIL, 1, -self.HEAD),
        Position = UDim2.new(0, self.RAIL, 0, self.HEAD),
        BackgroundTransparency = 1,
    }, main)

    -- drag header
    local dragging, dragStart, startPos, dragInput
    head.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    head.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    main.Size = UDim2.new(0, self.W, 0, 0)
    tw(main, 0.2, { Size = UDim2.new(0, self.W, 0, self.H) })

    self.visible = true
    return self
end

function Gui:SetVisible(v)
    self.visible = v
    if v then
        self.main.Visible = true
        self.main.Size = UDim2.new(0, self.W, 0, 0)
        tw(self.main, 0.16, { Size = UDim2.new(0, self.W, 0, self.H) })
    else
        self.main.Visible = false
    end
end

function Gui:Toggle()
    self:SetVisible(not self.visible)
end

-- floating bubble: drag = move, tap = toggle
function Gui:FloatButton()
    if self.float then return self.float end
    local b = mk("Frame", {
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(1, -66, 1, -100),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, self.sg)
    rnd(b, 23)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "s",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        ZIndex = 51,
    }, b)

    local dragging, moved, startPos, startOffset = false, false, nil, nil
    b.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            startPos = inp.Position
            startOffset = b.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved then self:Toggle() end
                end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - startPos
            if d.Magnitude > 8 then moved = true end
            if moved then
                b.Position = UDim2.new(startOffset.X.Scale, startOffset.X.Offset + d.X, startOffset.Y.Scale, startOffset.Y.Offset + d.Y)
            end
        end
    end)
    self.float = b
    return b
end

-- ===== tab (rail icon) =====
function Gui:Tab(name)
    local idx = #self.tabs + 1
    local btn = mk("TextButton", {
        Size = UDim2.new(0, 40, 0, 40),
        BackgroundTransparency = 1,
        Text = ICONS[name] or "•",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, self.railList)
    rnd(btn, 10)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 18),
        Position = UDim2.new(0, -7, 0.5, -9),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)
    rnd(bar, 1)

    local tip = mk("TextLabel", {
        Size = UDim2.new(0, 80, 0, 22),
        Position = UDim2.new(1, 6, 0.5, -11),
        BackgroundColor3 = C.ctrl,
        BackgroundTransparency = 0,
        Text = name,
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        Visible = false,
        ZIndex = 20,
    }, btn)
    rnd(tip, 5)
    line(tip, 0.9)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, -26, 1, -18),
        Position = UDim2.new(0, 13, 0, 8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.acc,
        ScrollBarImageTransparency = 0.4,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ClipsDescendants = false,
    }, self.content)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, page)
    mk("UIPadding", { PaddingBottom = UDim.new(0, 14) }, page)

    local tab = { name = name, btn = btn, page = page, bar = bar, card = nil }

    local function select()
        for _, t in ipairs(self.tabs) do
            t.page.Visible = false
            t.btn.TextColor3 = C.muted
            t.btn.BackgroundTransparency = 1
            t.bar.Visible = false
        end
        page.Visible = true
        btn.TextColor3 = self.acc
        btn.BackgroundTransparency = 0.9
        btn.BackgroundColor3 = C.card
        bar.Visible = true
        self.curTab = name
        self.headTitle.Text = name
    end

    btn.MouseButton1Click:Connect(select)
    btn.MouseEnter:Connect(function()
        if self.curTab ~= name then btn.TextColor3 = C.text end
        tip.Visible = true
    end)
    btn.MouseLeave:Connect(function()
        if self.curTab ~= name then btn.TextColor3 = C.muted end
        tip.Visible = false
    end)

    table.insert(self.tabs, tab)
    if idx == 1 then task.spawn(select) end
    return tab
end

-- ===== section card =====
function Gui:Section(tab, title)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
        LayoutOrder = #tab.page:GetChildren() + 1,
    }, tab.page)
    rnd(card, 10)
    line(card, 0.94)

    local pad = mk("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, card)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, card)

    local dot = mk("Frame", {
        Size = UDim2.new(0, 5, 0, 5),
        Position = UDim2.new(0, 0, 0, 7),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, card)
    rnd(dot, 2)

    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 11, 0, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
    }, card)

    tab.card = card
    return card
end

local function row(self, tab, h)
    local parent = tab.card or tab.page
    local r = mk("Frame", {
        Size = UDim2.new(1, 0, 0, h or 34),
        BackgroundTransparency = 1,
        LayoutOrder = #parent:GetChildren() + 1,
    }, parent)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(0.62, 0, 1, 0),
        Position = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    return r, lbl
end

function Gui:Toggle(tab, label, default, cb)
    local r, lbl = row(self, tab, 34)
    lbl.Text = label
    local on = default and true or false
    local acc = self.acc

    local track = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
    }, r)
    rnd(track, 9)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = C.muted,
        BorderSizePixel = 0,
    }, track)
    rnd(knob, 6)

    local function paint(anim)
        if on then
            tw(track, anim, { BackgroundColor3 = acc })
            tw(knob, anim, { Position = UDim2.new(0, 19, 0.5, -6), BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
        else
            tw(track, anim, { BackgroundColor3 = C.ctrl })
            tw(knob, anim, { Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = C.muted })
        end
    end
    paint(0)

    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseButton1Click:Connect(function()
        on = not on
        paint(0.14)
        if cb then pcall(cb, on) end
    end)
    return {
        set = function(v) on = v; paint(0) end,
        get = function() return on end,
    }
end

function Gui:Slider(tab, label, default, min, max, cb)
    local r, lbl = row(self, tab, 46)
    lbl.Size = UDim2.new(0.6, 0, 0, 18)
    lbl.Position = UDim2.new(0, 2, 0, 4)

    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 70, 0, 18),
        Position = UDim2.new(1, -72, 0, 4),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = self.acc,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, r)

    local hit = mk("Frame", {
        Size = UDim2.new(1, -4, 0, 26),
        Position = UDim2.new(0, 2, 0, 20),
        BackgroundTransparency = 1,
    }, r)

    local bar = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 3),
        Position = UDim2.new(0, 0, 0.5, -1),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
    }, hit)
    rnd(bar, 1)
    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, bar)
    rnd(fill, 1)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 11, 0, 11),
        Position = UDim2.new(0, -5.5, 0.5, -5.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, bar)
    rnd(knob, 6)

    local value = default
    local function paint()
        local a = (min ~= max) and math.clamp((value - min) / (max - min), 0, 1) or 0
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, -5.5, 0.5, -5.5)
        valLbl.Text = (math.abs(value) < 10 and string.format("%.2f", value)) or tostring(math.floor(value + 0.5))
    end
    paint()

    local drag = false
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        value = min + (max - min) * rel
        paint()
        if cb then pcall(cb, value) end
    end
    hit.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = true
            setX(inp.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            setX(inp.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)

    return {
        set = function(v) value = math.clamp(v, min, max); paint() end,
        get = function() return value end,
    }
end

function Gui:Dropdown(tab, label, options, default, cb)
    local r, lbl = row(self, tab, 36)
    lbl.Text = label
    local value = default or options[1]

    local box = mk("Frame", {
        Size = UDim2.new(0, 132, 0, 26),
        Position = UDim2.new(1, -134, 0.5, -13),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, r)
    rnd(box, 7)
    line(box, 0.92)

    local cur = mk("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0),
        Position = UDim2.new(0, 9, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)

    mk("TextLabel", {
        Size = UDim2.new(0, 14, 1, 0),
        Position = UDim2.new(1, -18, 0, 0),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    }, box)

    local list = mk("Frame", {
        Size = UDim2.new(0, 132, 0, 0),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 5,
        Visible = false,
    }, r)
    rnd(list, 7)
    line(list, 0.9)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, list)

    local open = false
    local function close()
        open = false
        tw(list, 0.1, { Size = UDim2.new(0, 132, 0, 0) })
        task.delay(0.11, function() if not open then list.Visible = false end end)
    end

    local function fillList()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, opt in ipairs(options) do
            local ob = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
                Text = tostring(opt),
                TextColor3 = (opt == value) and self.acc or C.text,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                LayoutOrder = i,
                AutoButtonColor = false,
            }, list)
            ob.MouseButton1Click:Connect(function()
                value = opt
                cur.Text = tostring(opt)
                close()
                if cb then pcall(cb, opt) end
            end)
        end
    end

    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, box)
    btn.MouseButton1Click:Connect(function()
        if open then close() return end
        open = true
        fillList()
        list.Visible = true
        list.Size = UDim2.new(0, 132, 0, 0)
        tw(list, 0.14, { Size = UDim2.new(0, 132, 0, math.min(#options, 7) * 25 + 6) })
    end)

    return {
        set = function(v) value = v; cur.Text = tostring(v) end,
        get = function() return value end,
    }
end

function Gui:Keybind(tab, label, default, cb)
    local r, lbl = row(self, tab, 36)
    lbl.Text = label
    local value = default

    local btn = mk("TextButton", {
        Size = UDim2.new(0, 86, 0, 24),
        Position = UDim2.new(1, -88, 0.5, -12),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
        Text = tostring(value):gsub("Enum%.KeyCode%.", ""):lower(),
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        AutoButtonColor = false,
    }, r)
    rnd(btn, 7)
    line(btn, 0.92)

    local listening = false
    local conn
    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        btn.Text = "..."
        btn.TextColor3 = self.acc
        conn = UIS.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                value = inp.KeyCode
                btn.Text = tostring(value):gsub("Enum%.KeyCode%.", ""):lower()
                btn.TextColor3 = C.text
                listening = false
                conn:Disconnect()
                if cb then pcall(cb, value) end
            end
        end)
    end)

    return {
        set = function(v) value = v; btn.Text = tostring(v):gsub("Enum%.KeyCode%.", ""):lower() end,
        get = function() return value end,
    }
end

function Gui:Button(tab, label, cb)
    local r, lbl = row(self, tab, 30)
    lbl.Text = label
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    r.BackgroundColor3 = C.ctrl
    rnd(r, 7)
    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseEnter:Connect(function() tw(r, 0.1, { BackgroundColor3 = self.acc }) end)
    btn.MouseLeave:Connect(function() tw(r, 0.1, { BackgroundColor3 = C.ctrl }) end)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return { button = btn }
end

return Gui
