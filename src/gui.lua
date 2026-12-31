-- ShizaClient / gui library (modern dark, sleek)

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local function mk(class, props, parent)
    local i = Instance.new(class)
    if props then for k, v in pairs(props) do i[k] = v end end
    if parent then i.Parent = parent end
    return i
end

local function round(i, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = i
    return c
end

local function stroke(i, col, trans, th)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.fromRGB(255, 255, 255)
    s.Transparency = trans or 0.85
    s.Thickness = th or 1
    s.Parent = i
    return s
end

local function grad(i, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = i
    return g
end

local function tw(i, dur, props)
    local t = TweenService:Create(i, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local Gui = {}
Gui.__index = Gui

function Gui.new(cfg)
    local self = setmetatable({}, Gui)
    self.cfg = cfg
    self.acc = cfg.accent or Color3.fromRGB(255, 72, 92)
    self.acc2 = cfg.accent2 or Color3.fromRGB(255, 140, 70)
    self.tabs = {}
    self.tabButtons = {}
    self.curTab = nil

    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    self.sg = mk("ScreenGui", {
        Name = "Shz_" .. string.format("%x", math.random(0x100000, 0xFFFFFF)),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, parent)

    local W, H = 560, 400
    self.W, self.H = W, H
    local main = mk("Frame", {
        Name = "Main",
        Size = UDim2.new(0, W, 0, H),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(15, 15, 19),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.sg)
    self.main = main
    round(main, 12)
    stroke(main, Color3.fromRGB(255, 255, 255), 0.9, 1)

    -- soft shadow
    local sh = mk("ImageLabel", {
        Size = UDim2.new(1, 40, 1, 40),
        Position = UDim2.new(0, -20, 0, -20),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5554236805", -- rbx soft shadow
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(23, 23, 277, 277),
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.55,
        ZIndex = -1,
    }, main)

    -- title bar
    local top = mk("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = Color3.fromRGB(20, 20, 26),
        BorderSizePixel = 0,
    }, main)
    grad(top, Color3.fromRGB(22, 22, 30), Color3.fromRGB(15, 15, 19), 90)

    local dot = mk("Frame", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(0, 14, 0, 10),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, top)
    round(dot, 7)
    grad(dot, self.acc, self.acc2, 45)
    local dotTxt = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "S",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 13,
    }, dot)

    mk("TextLabel", {
        Size = UDim2.new(0, 200, 0, 18),
        Position = UDim2.new(0, 44, 0, 6),
        BackgroundTransparency = 1,
        Text = "SHIZA",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    mk("TextLabel", {
        Size = UDim2.new(0, 220, 0, 14),
        Position = UDim2.new(0, 44, 0, 22),
        BackgroundTransparency = 1,
        Text = "DEGRADE  ·  v2",
        TextColor3 = Color3.fromRGB(140, 140, 155),
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    -- window buttons
    local btnClose = mk("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -36, 0, 7),
        BackgroundColor3 = Color3.fromRGB(255, 72, 92),
        BackgroundTransparency = 1,
        Text = "×",
        TextColor3 = Color3.fromRGB(160, 160, 175),
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        AutoButtonColor = false,
    }, top)
    round(btnClose, 6)
    btnClose.MouseEnter:Connect(function() btnClose.TextColor3 = Color3.fromRGB(255, 255, 255) end)
    btnClose.MouseLeave:Connect(function() btnClose.TextColor3 = Color3.fromRGB(160, 160, 175) end)
    btnClose.MouseButton1Click:Connect(function()
        self:SetVisible(false)
    end)
    self.btnClose = btnClose

    local btnHide = mk("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -68, 0, 7),
        BackgroundTransparency = 1,
        Text = "–",
        TextColor3 = Color3.fromRGB(160, 160, 175),
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        AutoButtonColor = false,
    }, top)
    round(btnHide, 6)
    btnHide.MouseButton1Click:Connect(function()
        self:SetVisible(false)
    end)

    -- sidebar
    local side = mk("Frame", {
        Name = "Side",
        Size = UDim2.new(0, 132, 1, -42),
        Position = UDim2.new(0, 0, 0, 42),
        BackgroundColor3 = Color3.fromRGB(13, 13, 17),
        BorderSizePixel = 0,
    }, main)
    mk("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
    }, side)

    self.sideList = mk("Frame", {
        Size = UDim2.new(1, -16, 1, -20),
        Position = UDim2.new(0, 8, 0, 10),
        BackgroundTransparency = 1,
    }, side)
    local sideLayout = mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, self.sideList)

    -- content
    self.content = mk("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -132, 1, -42),
        Position = UDim2.new(0, 132, 0, 42),
        BackgroundTransparency = 1,
    }, main)

    -- footer
    local foot = mk("Frame", {
        Size = UDim2.new(0, 150, 0, 24),
        Position = UDim2.new(1, -164, 0, 6),
        BackgroundTransparency = 1,
    }, top)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "RightShift — hide",
        TextColor3 = Color3.fromRGB(120, 120, 135),
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, foot)

    -- drag
    local dragging, dragStart, startPos, dragInput
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    top.InputChanged:Connect(function(input)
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

    -- fade-in
    main.Size = UDim2.new(0, W, 0, 0)
    tw(main, 0.22, { Size = UDim2.new(0, W, 0, H) })

    self.visible = true
    return self
end

function Gui:SetVisible(v)
    self.visible = v
    if v then
        self.main.Visible = true
        self.main.Size = UDim2.new(0, self.W, 0, 20)
        tw(self.main, 0.18, { Size = UDim2.new(0, self.W, 0, self.H) })
    else
        self.main.Visible = false
    end
end

-- draggable floating bubble (mobile), tap = toggle window
function Gui:FloatButton()
    if self.float then return self.float end
    local b = mk("Frame", {
        Name = "Float",
        Size = UDim2.new(0, 54, 0, 54),
        Position = UDim2.new(1, -72, 1, -110),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, self.sg)
    round(b, 27)
    grad(b, self.acc, self.acc2, 45)
    stroke(b, Color3.fromRGB(255, 255, 255), 0.6, 2)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "S",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 22,
        ZIndex = 51,
    }, b)

    local dragging = false
    local moved = false
    local startPos, startOffset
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

function Gui:Toggle()
    self:SetVisible(not self.visible)
end

-- ===== tab =====
function Gui:Tab(name)
    local idx = #self.tabs + 1
    local btn = mk("TextButton", {
        Name = "Tab_" .. name,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Color3.fromRGB(20, 20, 26),
        BackgroundTransparency = 1,
        Text = "   " .. name,
        TextColor3 = Color3.fromRGB(150, 150, 165),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, self.sideList)
    round(btn, 7)

    local indicator = mk("Frame", {
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 0, 0.5, -8),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)
    round(indicator, 2)
    grad(indicator, self.acc, self.acc2, 90)

    local page = mk("ScrollingFrame", {
        Name = "Page_" .. name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.acc,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.content)

    local layout = mk("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = page,
    })
    local pad = mk("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = page,
    })

    local tab = { name = name, btn = btn, page = page, indicator = indicator, layout = layout }

    local function select()
        for _, t in ipairs(self.tabs) do
            t.page.Visible = false
            t.btn.TextColor3 = Color3.fromRGB(150, 150, 165)
            t.btn.BackgroundTransparency = 1
            if t.indicator then t.indicator.Visible = false end
        end
        page.Visible = true
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0.85
        indicator.Visible = true
        self.curTab = tab.name
    end

    btn.MouseButton1Click:Connect(select)
    btn.MouseEnter:Connect(function()
        if self.curTab ~= tab.name then btn.TextColor3 = Color3.fromRGB(210, 210, 220) end
    end)
    btn.MouseLeave:Connect(function()
        if self.curTab ~= tab.name then btn.TextColor3 = Color3.fromRGB(150, 150, 165) end
    end)

    table.insert(self.tabs, tab)
    self.tabButtons[name] = tab

    if idx == 1 then task.spawn(select) end
    return tab
end

-- ===== section header =====
function Gui:Section(tab, title)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        LayoutOrder = #tab.page:GetChildren(),
    }, tab.page)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    local line = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0,
    }, f)
    return f
end

local function baseRow(tab, h)
    local r = mk("Frame", {
        Size = UDim2.new(1, 0, 0, h or 34),
        BackgroundColor3 = Color3.fromRGB(22, 22, 28),
        BorderSizePixel = 0,
        LayoutOrder = #tab.page:GetChildren() + 1,
    }, tab.page)
    round(r, 8)
    stroke(r, Color3.fromRGB(255, 255, 255), 0.93, 1)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(0.62, 0, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Color3.fromRGB(228, 228, 235),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, r)
    return r, lbl
end

-- ===== toggle =====
function Gui:Toggle(tab, label, default, cb)
    local r, lbl = baseRow(tab, 40)
    lbl.Text = label

    local on = default and true or false
    local track = mk("Frame", {
        Size = UDim2.new(0, 36, 0, 18),
        Position = UDim2.new(1, -46, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(45, 45, 56),
        BorderSizePixel = 0,
    }, r)
    round(track, 9)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = Color3.fromRGB(235, 235, 240),
        BorderSizePixel = 0,
    }, track)
    round(knob, 7)

    local function apply(anim)
        if on then
            tw(track, anim, { BackgroundColor3 = self.acc })
            tw(knob, anim, { Position = UDim2.new(0, 20, 0.5, -7) })
        else
            tw(track, anim, { BackgroundColor3 = Color3.fromRGB(45, 45, 56) })
            tw(knob, anim, { Position = UDim2.new(0, 2, 0.5, -7) })
        end
    end
    apply(0)

    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseButton1Click:Connect(function()
        on = not on
        apply(0.16)
        if cb then pcall(cb, on) end
    end)

    return {
        set = function(v) on = v; apply(0.16) end,
        get = function() return on end,
    }
end

-- ===== slider =====
function Gui:Slider(tab, label, default, min, max, cb)
    local r, lbl = baseRow(tab, 50)
    lbl.Size = UDim2.new(0.6, 0, 0, 20)
    lbl.Position = UDim2.new(0, 10, 0, 5)

    local valLbl = mk("TextLabel", {
        Size = UDim2.new(0, 60, 0, 20),
        Position = UDim2.new(1, -70, 0, 5),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = self.acc,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, r)

    local bar = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 4),
        Position = UDim2.new(0, 10, 0, 32),
        BackgroundColor3 = Color3.fromRGB(40, 40, 50),
        BorderSizePixel = 0,
    }, r)
    round(bar, 2)

    local fill = mk("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, bar)
    round(fill, 2)
    grad(fill, self.acc, self.acc2, 0)

    local knob = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 10),
        Position = UDim2.new(0, 0, 0.5, -5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, bar)
    round(knob, 5)

    local value = default
    local function paint()
        local alpha = (value - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, -5, 0.5, -5)
        valLbl.Text = (math.abs(value) < 10 and string.format("%.2f", value)) or tostring(math.floor(value + 0.5))
    end
    paint()

    local draggingB = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        value = min + (max - min) * rel
        paint()
        if cb then pcall(cb, value) end
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingB = true
            setFromX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if draggingB and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingB = false
        end
    end)

    return {
        set = function(v) value = math.clamp(v, min, max); paint() end,
        get = function() return value end,
    }
end

-- ===== dropdown =====
function Gui:Dropdown(tab, label, options, default, cb)
    local r, lbl = baseRow(tab, 40)
    lbl.Text = label

    local value = default or options[1]
    local box = mk("Frame", {
        Size = UDim2.new(0, 130, 0, 24),
        Position = UDim2.new(1, -140, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, r)
    round(box, 6)

    local cur = mk("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Color3.fromRGB(225, 225, 235),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)

    local arrow = mk("TextLabel", {
        Size = UDim2.new(0, 16, 1, 0),
        Position = UDim2.new(1, -18, 0, 0),
        BackgroundTransparency = 1,
        Text = "▾",
        TextColor3 = Color3.fromRGB(160, 160, 175),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    }, box)

    local click = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, box)
    local open = false
    local listFrame = mk("Frame", {
        Size = UDim2.new(0, 130, 0, 0),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = Color3.fromRGB(26, 26, 34),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 10,
        Visible = false,
    }, r)
    round(listFrame, 6)
    stroke(listFrame, Color3.fromRGB(255, 255, 255), 0.85, 1)
    local listLayout = mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = listFrame })
    local listPad = mk("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), Parent = listFrame,
    })

    local function close()
        open = false
        tw(listFrame, 0.12, { Size = UDim2.new(0, 130, 0, 0) })
        task.delay(0.13, function()
            if not open then listFrame.Visible = false end
        end)
    end

    local function rebuild()
        for _, c in ipairs(listFrame:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, opt in ipairs(options) do
            local ob = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = (opt == value) and self.acc or Color3.fromRGB(34, 34, 44),
                BackgroundTransparency = (opt == value) and 0.6 or 0.4,
                Text = tostring(opt),
                TextColor3 = Color3.fromRGB(230, 230, 240),
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                LayoutOrder = i,
                AutoButtonColor = false,
            }, listFrame)
            round(ob, 4)
            ob.MouseButton1Click:Connect(function()
                value = opt
                cur.Text = tostring(opt)
                close()
                if cb then pcall(cb, opt) end
            end)
        end
    end
    local listHeight = math.min(#options, 8) * 26 + 8

    click.MouseButton1Click:Connect(function()
        if open then close() return end
        open = true
        rebuild()
        listFrame.Visible = true
        listFrame.Size = UDim2.new(0, 130, 0, 0)
        tw(listFrame, 0.16, { Size = UDim2.new(0, 130, 0, listHeight) })
    end)

    return {
        set = function(v) value = v; cur.Text = tostring(v) end,
        get = function() return value end,
    }
end

-- ===== keybind =====
function Gui:Keybind(tab, label, default, cb)
    local r, lbl = baseRow(tab, 40)
    lbl.Text = label

    local value = default
    local btn = mk("TextButton", {
        Size = UDim2.new(0, 88, 0, 24),
        Position = UDim2.new(1, -98, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(35, 35, 45),
        BorderSizePixel = 0,
        Text = tostring(value):gsub("Enum.KeyCode.", ""),
        TextColor3 = Color3.fromRGB(220, 220, 230),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
    }, r)
    round(btn, 6)

    local listening = false
    local conn
    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true
        btn.Text = "..."
        btn.TextColor3 = self.acc
        conn = UIS.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard then
                value = input.KeyCode
                btn.Text = tostring(value):gsub("Enum.KeyCode.", "")
                btn.TextColor3 = Color3.fromRGB(220, 220, 230)
                listening = false
                conn:Disconnect()
                if cb then pcall(cb, value) end
            end
        end)
    end)

    return {
        set = function(v) value = v; btn.Text = tostring(v):gsub("Enum.KeyCode.", "") end,
        get = function() return value end,
    }
end

-- ===== button =====
function Gui:Button(tab, label, cb)
    local r = baseRow(tab, 36)
    r.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = Color3.fromRGB(235, 235, 240),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    }, r)
    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseEnter:Connect(function() tw(r, 0.12, { BackgroundColor3 = self.acc }); lbl.TextColor3 = Color3.fromRGB(255,255,255) end)
    btn.MouseLeave:Connect(function() tw(r, 0.12, { BackgroundColor3 = Color3.fromRGB(28, 28, 36) }); lbl.TextColor3 = Color3.fromRGB(235,235,240) end)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return { button = btn }
end

return Gui
