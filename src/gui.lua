-- Shiza v3 / minimal GUI

local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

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
    s.Color = Color3.fromRGB(255, 255, 255)
    s.Transparency = t or 0.92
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
    self.acc2 = cfg.accent2 or Color3.fromRGB(255, 122, 92)
    self.tabs = {}
    self.curTab = nil
    self.W, self.H = 540, 372

    local bg = Color3.fromRGB(15, 16, 19)
    local panel = Color3.fromRGB(20, 22, 26)
    local textC = Color3.fromRGB(232, 234, 238)
    local muted = Color3.fromRGB(122, 128, 140)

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
        BackgroundColor3 = bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.sg)
    self.main = main
    rnd(main, 10)
    line(main, 0.9)

    -- header
    local top = mk("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
    }, main)

    local mark = mk("Frame", {
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(0, 18, 0, 18),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, top)
    rnd(mark, 4)

    mk("TextLabel", {
        Size = UDim2.new(0, 160, 0, 14),
        Position = UDim2.new(0, 32, 0, 12),
        BackgroundTransparency = 1,
        Text = "shiza",
        TextColor3 = textC,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    mk("TextLabel", {
        Size = UDim2.new(0, 160, 0, 12),
        Position = UDim2.new(0, 32, 0, 26),
        BackgroundTransparency = 1,
        Text = "v3 · degrade",
        TextColor3 = muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, top)

    local function winBtn(txt, x, cb)
        local b = mk("TextButton", {
            Size = UDim2.new(0, 26, 0, 26),
            Position = UDim2.new(1, x, 0, 9),
            BackgroundTransparency = 1,
            Text = txt,
            TextColor3 = muted,
            Font = Enum.Font.GothamMedium,
            TextSize = 14,
            AutoButtonColor = false,
        }, top)
        b.MouseEnter:Connect(function() b.TextColor3 = textC end)
        b.MouseLeave:Connect(function() b.TextColor3 = muted end)
        b.MouseButton1Click:Connect(cb)
        return b
    end
    winBtn("×", -34, function() self:SetVisible(false) end)
    winBtn("–", -60, function() self:SetVisible(false) end)

    -- sidebar
    local side = mk("Frame", {
        Name = "Side",
        Size = UDim2.new(0, 116, 1, -44),
        Position = UDim2.new(0, 0, 0, 44),
        BackgroundTransparency = 1,
    }, main)

    mk("Frame", { -- vertical separator
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
    }, top)

    self.sideList = mk("Frame", {
        Size = UDim2.new(1, -20, 1, -14),
        Position = UDim2.new(0, 10, 0, 8),
        BackgroundTransparency = 1,
    }, side)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, self.sideList)

    -- content
    self.content = mk("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -116, 1, -44),
        Position = UDim2.new(0, 116, 0, 44),
        BackgroundTransparency = 1,
    }, main)

    self.palette = { bg = bg, panel = panel, text = textC, muted = muted }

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

-- tab
function Gui:Tab(name)
    local pal = self.palette
    local idx = #self.tabs + 1
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Text = "  " .. name,
        TextColor3 = pal.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, self.sideList)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 14),
        Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)
    rnd(bar, 1)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, -28, 1, -24),
        Position = UDim2.new(0, 14, 0, 12),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.acc,
        ScrollBarImageTransparency = 0.3,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.content)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, page)

    local tab = { name = name, btn = btn, page = page, bar = bar }

    local function select()
        for _, t in ipairs(self.tabs) do
            t.page.Visible = false
            t.btn.TextColor3 = pal.muted
            t.bar.Visible = false
        end
        page.Visible = true
        btn.TextColor3 = pal.text
        bar.Visible = true
        self.curTab = name
    end

    btn.MouseButton1Click:Connect(select)
    btn.MouseEnter:Connect(function() if self.curTab ~= name then btn.TextColor3 = Color3.fromRGB(180, 184, 195) end end)
    btn.MouseLeave:Connect(function() if self.curTab ~= name then btn.TextColor3 = pal.muted end end)

    table.insert(self.tabs, tab)
    if idx == 1 then task.spawn(select) end
    return tab
end

function Gui:Section(tab, title)
    local f = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        LayoutOrder = #tab.page:GetChildren(),
    }, tab.page)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 14),
        Position = UDim2.new(0, 0, 0, 8),
        BackgroundTransparency = 1,
        Text = title:upper(),
        TextColor3 = self.palette.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, f)
    return f
end

local function row(self, tab, h)
    local r = mk("Frame", {
        Size = UDim2.new(1, 0, 0, h or 34),
        BackgroundTransparency = 1,
        LayoutOrder = #tab.page:GetChildren() + 1,
    }, tab.page)
    local lbl = mk("TextLabel", {
        Size = UDim2.new(0.62, 0, 1, 0),
        Position = UDim2.new(0, 2, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = self.palette.text,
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
    local acc, muted = self.acc, self.palette.muted

    local track = mk("Frame", {
        Size = UDim2.new(0, 32, 0, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = Color3.fromRGB(46, 49, 58),
        BorderSizePixel = 0,
    }, r)
    rnd(track, 9)
    local knob = mk("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = Color3.fromRGB(150, 155, 166),
        BorderSizePixel = 0,
    }, track)
    rnd(knob, 6)

    local function paint(anim)
        if on then
            tw(track, anim, { BackgroundColor3 = acc })
            tw(knob, anim, { Position = UDim2.new(0, 17, 0.5, -6), BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
        else
            tw(track, anim, { BackgroundColor3 = Color3.fromRGB(46, 49, 58) })
            tw(knob, anim, { Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = Color3.fromRGB(150, 155, 166) })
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
        BackgroundColor3 = Color3.fromRGB(40, 43, 52),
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
        Size = UDim2.new(0, 10, 0, 10),
        Position = UDim2.new(0, -5, 0.5, -5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, bar)
    rnd(knob, 5)

    local value = default
    local function paint()
        local a = (min ~= max) and math.clamp((value - min) / (max - min), 0, 1) or 0
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, -5, 0.5, -5)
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
        Size = UDim2.new(0, 128, 0, 26),
        Position = UDim2.new(1, -130, 0.5, -13),
        BackgroundColor3 = Color3.fromRGB(24, 26, 31),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, r)
    rnd(box, 6)
    line(box, 0.9)

    local cur = mk("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = self.palette.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, box)

    mk("TextLabel", {
        Size = UDim2.new(0, 14, 1, 0),
        Position = UDim2.new(1, -18, 0, 0),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = self.palette.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
    }, box)

    local list = mk("Frame", {
        Size = UDim2.new(0, 128, 0, 0),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = Color3.fromRGB(24, 26, 31),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 5,
        Visible = false,
    }, r)
    rnd(list, 6)
    line(list, 0.88)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, list)

    local open = false
    local function close()
        open = false
        tw(list, 0.1, { Size = UDim2.new(0, 128, 0, 0) })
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
                TextColor3 = (opt == value) and self.acc or self.palette.text,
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
        list.Size = UDim2.new(0, 128, 0, 0)
        tw(list, 0.14, { Size = UDim2.new(0, 128, 0, math.min(#options, 7) * 25 + 6) })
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
        Size = UDim2.new(0, 84, 0, 24),
        Position = UDim2.new(1, -86, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(24, 26, 31),
        BorderSizePixel = 0,
        Text = tostring(value):gsub("Enum%.KeyCode%.", ""):lower(),
        TextColor3 = self.palette.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        AutoButtonColor = false,
    }, r)
    rnd(btn, 6)
    line(btn, 0.9)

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
                btn.TextColor3 = self.palette.text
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
    local r, lbl = row(self, tab, 34)
    lbl.Text = label
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Font = Enum.Font.GothamBold
    r.BackgroundTransparency = 0
    r.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
    rnd(r, 6)
    line(r, 0.9)
    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseEnter:Connect(function() tw(r, 0.1, { BackgroundColor3 = self.acc }) end)
    btn.MouseLeave:Connect(function() tw(r, 0.1, { BackgroundColor3 = Color3.fromRGB(24, 26, 31) }) end)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return { button = btn }
end

return Gui
