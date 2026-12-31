-- Shiza v11 / gui — MaterialIcons icons, tween animations, minimal flat theme

local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local C = {
    bg    = Color3.fromRGB(13, 14, 19),
    side  = Color3.fromRGB(10, 11, 15),
    card  = Color3.fromRGB(19, 20, 27),
    ctrl  = Color3.fromRGB(27, 29, 38),
    hover = Color3.fromRGB(35, 38, 50),
    text  = Color3.fromRGB(238, 240, 246),
    muted = Color3.fromRGB(124, 129, 143),
    dim   = Color3.fromRGB(82, 86, 98),
}

-- Roblox-hosted Material Icons (Adonis MatIcons set, white sharp @Expertcoderz)
local IMG = {
    Home     = 7510996733,
    Combat   = 7646573201, -- explore
    Visuals  = 7541894862, -- visibility
    World    = 7514706994, -- language / globe
    Player   = 7549504320,
    Settings = 7541906831,
    Skins    = 7707391830, -- palette
    Farm     = 7510975108, -- flashlight on
    Map      = 7536784790, -- shield
    Search   = 7514716894,
    Close    = 7495463952,
    Chevron  = 7541503474, -- arrow right, rotated 90
    Target   = 7646573201,
    Light    = 7514709535,
    Clock    = 7541919785,
    Code     = 7495464623,
    Key      = 7541891753,
    Info     = 7510999669,
    Done     = 7495462987,
}

local function asset(id)
    return "rbxassetid://" .. tostring(id)
end

local function grad(i, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = i
    return g
end

local function mk(c, p, par)
    local i = Instance.new(c)
    if p then for k, v in pairs(p) do i[k] = v end end
    if par then i.Parent = par end
    return i
end

local function imgLabel(id, size, color, parent)
    return mk("ImageLabel", {
        Size = UDim2.new(0, size, 0, size),
        BackgroundTransparency = 1,
        Image = asset(id),
        ImageColor3 = color or Color3.fromRGB(255, 255, 255),
        ScaleType = Enum.ScaleType.Fit,
    }, parent)
end

local function rnd(i, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = i; return c
end

local function line(i, t)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(255, 255, 255); s.Transparency = t or 0.92; s.Thickness = 1; s.Parent = i
    return s
end

local function tw(i, d, p)
    local t = TS:Create(i, TweenInfo.new(d or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
    t:Play(); return t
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
    self.acc = cfg.accent or Color3.fromRGB(175, 120, 255)
    self.tabs, self.rows, self.cards = {}, {}, {}
    self.curTab = nil
    self.W, self.H = 560, 410
    self.SIDE = 140

    self.sg = mk("ScreenGui", {
        Name = "shz_" .. string.format("%x", math.random(0x100000, 0xFFFFFF)),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, uiParent())

    -- ===== top-left status strip =====
    local strip = mk("Frame", {
        Size = UDim2.new(0, 236, 0, 22),
        Position = UDim2.new(0, 10, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 60,
    }, self.sg)
    rnd(strip, 6)
    self.stripLbl = mk("TextLabel", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        BackgroundTransparency = 1,
        Text = "shiza | beta | 60 fps | 0 ms | 00:00:00",
        TextColor3 = Color3.fromRGB(220, 222, 230),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 61,
    }, strip)

    -- ===== main window =====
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
    line(main, 0.92)
    self.uiScale = mk("UIScale", { Scale = 1 }, main)

    -- sidebar
    local side = mk("Frame", {
        Name = "Side",
        Size = UDim2.new(0, self.SIDE, 1, 0),
        BackgroundColor3 = C.side,
        BorderSizePixel = 0,
    }, main)
    mk("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
    }, side)

    local logo = mk("Frame", {
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(0, 11, 0, 10),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, side)
    rnd(logo, 7)
    grad(logo, self.acc, Color3.fromRGB(255, 122, 92), 45)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "s",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
    }, logo)

    mk("TextLabel", {
        Size = UDim2.new(0, 110, 0, 18),
        Position = UDim2.new(0, 44, 0, 9),
        BackgroundTransparency = 1,
        Text = "ShizaHub",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, side)
    local badge = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 13),
        Position = UDim2.new(0, 44, 0, 27),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, side)
    rnd(badge, 4)
    grad(badge, self.acc, Color3.fromRGB(255, 122, 92), 0)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "FREE",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 7,
    }, badge)
    mk("TextLabel", {
        Size = UDim2.new(0, 80, 0, 12),
        Position = UDim2.new(0, 83, 0, 27),
        BackgroundTransparency = 1,
        Text = "v11",
        TextColor3 = C.dim,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, side)

    -- search
    local searchBox = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 28),
        Position = UDim2.new(0, 10, 0, 54),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
    }, side)
    rnd(searchBox, 7)
    local searchStroke = line(searchBox, 0.94)
    local sIcon = imgLabel(IMG.Search, 14, C.muted, searchBox)
    sIcon.Position = UDim2.new(0, 8, 0.5, -7)
    local searchInput = mk("TextBox", {
        Size = UDim2.new(1, -28, 1, 0),
        Position = UDim2.new(0, 24, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "search options",
        PlaceholderColor3 = C.dim,
        TextColor3 = C.text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, searchBox)
    searchInput.Focused:Connect(function() tw(searchStroke, 0.12, { Transparency = 0.55, Color = self.acc }) end)
    searchInput.FocusLost:Connect(function() tw(searchStroke, 0.12, { Transparency = 0.94, Color = Color3.fromRGB(255, 255, 255) }) end)

    -- tabs list (y 90 .. H-140)
    local tabScroll = mk("ScrollingFrame", {
        Size = UDim2.new(1, -20, 1, -226),
        Position = UDim2.new(0, 10, 0, 86),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
    }, side)
    self.tabList = tabScroll
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, tabScroll)

    -- profile block: y = H-132 .. H-46
    local prof = mk("Frame", {
        Size = UDim2.new(1, -16, 0, 86),
        Position = UDim2.new(0, 8, 1, -132),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
    }, side)
    rnd(prof, 9)
    line(prof, 0.95)

    local av = mk("Frame", {
        Size = UDim2.new(0, 26, 0, 26),
        Position = UDim2.new(0, 9, 0, 9),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, prof)
    rnd(av, 13)
    grad(av, self.acc, Color3.fromRGB(255, 122, 92), 45)
    local avLbl = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "S",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 12,
    }, av)
    mk("TextLabel", {
        Size = UDim2.new(1, -48, 0, 10),
        Position = UDim2.new(0, 42, 0, 8),
        BackgroundTransparency = 1,
        Text = "WELCOME BACK",
        TextColor3 = C.dim,
        Font = Enum.Font.GothamBold,
        TextSize = 7,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.userLbl = mk("TextLabel", {
        Size = UDim2.new(1, -48, 0, 14),
        Position = UDim2.new(0, 42, 0, 18),
        BackgroundTransparency = 1,
        Text = "@user",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, prof)

    mk("Frame", {
        Size = UDim2.new(1, -16, 0, 1),
        Position = UDim2.new(0, 8, 0, 43),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
    }, prof)

    local stFpsLbl = mk("TextLabel", {
        Size = UDim2.new(0.5, 0, 0, 14),
        Position = UDim2.new(0, 10, 0, 51),
        BackgroundTransparency = 1,
        Text = "FPS",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    mk("TextLabel", {
        Size = UDim2.new(0.5, 0, 0, 14),
        Position = UDim2.new(0, 10, 0, 68),
        BackgroundTransparency = 1,
        Text = "PING",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.fpsLbl = mk("TextLabel", {
        Size = UDim2.new(0.5, -10, 0, 14),
        Position = UDim2.new(0.5, 0, 0, 51),
        BackgroundTransparency = 1,
        Text = "60",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, prof)
    self.pingLbl = mk("TextLabel", {
        Size = UDim2.new(0.5, -10, 0, 14),
        Position = UDim2.new(0.5, 0, 0, 68),
        BackgroundTransparency = 1,
        Text = "0 ms",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, prof)

    -- close button: y = H-38 .. H-12
    local closeBtn = mk("TextButton", {
        Size = UDim2.new(1, -16, 0, 26),
        Position = UDim2.new(0, 8, 1, -38),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
        Text = "CLOSE",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
    }, side)
    rnd(closeBtn, 7)
    closeBtn.MouseEnter:Connect(function()
        tw(closeBtn, 0.12, { BackgroundColor3 = self.acc, TextColor3 = Color3.fromRGB(255, 255, 255) })
    end)
    closeBtn.MouseLeave:Connect(function()
        tw(closeBtn, 0.12, { BackgroundColor3 = C.ctrl, TextColor3 = C.muted })
    end)
    closeBtn.MouseButton1Click:Connect(function() self:SetVisible(false) end)

    -- content
    local content = mk("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -self.SIDE, 1, 0),
        Position = UDim2.new(0, self.SIDE, 0, 0),
        BackgroundTransparency = 1,
    }, main)
    self.content = content

    self.titleLbl = mk("TextLabel", {
        Size = UDim2.new(1, -32, 0, 24),
        Position = UDim2.new(0, 16, 0, 12),
        BackgroundTransparency = 1,
        Text = "home",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)
    self.subLbl = mk("TextLabel", {
        Size = UDim2.new(1, -32, 0, 14),
        Position = UDim2.new(0, 16, 0, 35),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C.muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)
    self.body = mk("Frame", {
        Size = UDim2.new(1, 0, 1, -53),
        Position = UDim2.new(0, 0, 0, 53),
        BackgroundTransparency = 1,
    }, content)
    mk("Frame", {
        Size = UDim2.new(1, -32, 0, 1),
        Position = UDim2.new(0, 16, 0, 52),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.95,
        BorderSizePixel = 0,
    }, content)

    -- drag by title area only
    local dragZone = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, content)
    local dragging, dragStart, startPos, dragInput = false, nil, nil, nil
    dragZone.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    dragZone.InputChanged:Connect(function(input)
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

    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        self:Filter(searchInput.Text)
    end)

    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        if lp then
            self.userLbl.Text = "@" .. lp.Name
            avLbl.Text = string.upper(string.sub(lp.Name, 1, 1))
        end
    end)

    self.visible = true
    self.uiScale.Scale = 0.92
    tw(self.uiScale, 0.24, { Scale = 1 })
    return self
end

function Gui:SetVisible(v)
    self.visible = v
    if v then
        self.main.Visible = true
        self.uiScale.Scale = 0.92
        tw(self.uiScale, 0.2, { Scale = 1 })
    else
        tw(self.uiScale, 0.13, { Scale = 0.92 })
        task.delay(0.14, function()
            if not self.visible then self.main.Visible = false end
        end)
    end
end

function Gui:ToggleVisible()
    self:SetVisible(not self.visible)
end

function Gui:SetStats(fps, ping, clock)
    fps = math.floor(fps or 60)
    ping = math.floor(ping or 0)
    self.fpsLbl.Text = tostring(fps)
    self.pingLbl.Text = ping .. " ms"
    self.stripLbl.Text = string.format("shiza | beta | %d fps | %d ms | %s", fps, ping, clock or "00:00:00")
end

function Gui:Filter(query)
    query = (query or ""):lower()
    for _, entry in ipairs(self.rows) do
        local ok = query == "" or entry.text:lower():find(query, 1, true) ~= nil
        entry.frame.Visible = ok
    end
    for _, card in ipairs(self.cards) do
        local show = query == ""
        if not show then
            if card.title:lower():find(query, 1, true) ~= nil then show = true end
            if not show then
                for _, r in ipairs(card.rows) do
                    if r.Visible then show = true break end
                end
            end
        end
        card.frame.Visible = show
    end
end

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
                    if not moved then self:ToggleVisible() end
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

-- ===== target info overlay =====
function Gui:TargetInfo()
    if self.ti then return self.ti end
    local f = mk("Frame", {
        Size = UDim2.new(0, 190, 0, 112),
        Position = UDim2.new(1, -200, 0, 40),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
        ZIndex = 40,
        Visible = false,
    }, self.sg)
    rnd(f, 10)
    line(f, 0.92)
    local tIcon = imgLabel(IMG.Target, 13, self.acc, f)
    tIcon.Position = UDim2.new(0, 10, 0, 8)
    mk("TextLabel", {
        Size = UDim2.new(1, -40, 0, 16),
        Position = UDim2.new(0, 28, 0, 7),
        BackgroundTransparency = 1,
        Text = "Target info",
        TextColor3 = self.acc,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 41,
    }, f)

    local fields = { "Name", "Visible", "Health", "Distance", "Weapon" }
    local vals = {}
    for i, name in ipairs(fields) do
        mk("TextLabel", {
            Size = UDim2.new(0, 70, 0, 14),
            Position = UDim2.new(0, 10, 0, 27 + (i - 1) * 15),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = C.muted,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 41,
        }, f)
        vals[name] = mk("TextLabel", {
            Size = UDim2.new(0, 100, 0, 14),
            Position = UDim2.new(1, -110, 0, 27 + (i - 1) * 15),
            BackgroundTransparency = 1,
            Text = "-",
            TextColor3 = C.text,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 41,
        }, f)
    end

    self.ti = {
        frame = f,
        Set = function(data)
            for name, lbl in pairs(vals) do
                local v = data[name]
                if v ~= nil then lbl.Text = tostring(v) end
            end
        end,
        Show = function(on) f.Visible = on end,
    }
    return self.ti
end

-- ===== tab =====
function Gui:Tab(name, subtitle)
    local idx = #self.tabs + 1
    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 0, 29),
        BackgroundColor3 = C.card,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, self.tabList)
    rnd(btn, 7)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, btn)
    rnd(bar, 1)

    local iconLbl = imgLabel(IMG[name] or IMG.Home, 15, C.muted, btn)
    iconLbl.Position = UDim2.new(0, 11, 0.5, -7.5)

    local nameLbl = mk("TextLabel", {
        Size = UDim2.new(1, -44, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, btn)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, -32, 1, -6),
        Position = UDim2.new(0, 16, 0, 2),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.acc,
        ScrollBarImageTransparency = 0.5,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.body)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, page)
    mk("UIPadding", { PaddingBottom = UDim.new(0, 14) }, page)

    local tab = { name = name, subtitle = subtitle or "", btn = btn, page = page, bar = bar, icon = iconLbl, lbl = nameLbl }
    local selected = false

    local function select()
        for _, t in ipairs(self.tabs) do
            if t ~= tab and t.selected then
                t.selected = false
                t.page.Visible = false
                tw(t.btn, 0.12, { BackgroundTransparency = 1 })
                tw(t.icon, 0.12, { ImageColor3 = C.muted })
                tw(t.lbl, 0.12, { TextColor3 = C.muted })
            end
        end
        tab.selected = true
        page.Visible = true
        page.CanvasPosition = Vector2.new(0, 0)
        page.Position = UDim2.new(0, 16, 0, 12)
        tw(page, 0.2, { Position = UDim2.new(0, 16, 0, 2) })
        tw(btn, 0.14, { BackgroundColor3 = C.card, BackgroundTransparency = 0 })
        tw(bar, 0.18, { Size = UDim2.new(0, 2, 0, 16) })
        tw(iconLbl, 0.14, { ImageColor3 = self.acc })
        tw(nameLbl, 0.14, { TextColor3 = C.text })
        self.curTab = name
        self.titleLbl.Text = name
        self.subLbl.Text = tab.subtitle
    end

    btn.MouseButton1Click:Connect(select)
    btn.MouseEnter:Connect(function()
        if not tab.selected then
            tw(btn, 0.12, { BackgroundColor3 = C.ctrl, BackgroundTransparency = 0.45 })
            tw(nameLbl, 0.12, { TextColor3 = C.text })
            tw(iconLbl, 0.12, { ImageColor3 = C.text })
        end
    end)
    btn.MouseLeave:Connect(function()
        if not tab.selected then
            tw(btn, 0.12, { BackgroundTransparency = 1 })
            tw(nameLbl, 0.12, { TextColor3 = C.muted })
            tw(iconLbl, 0.12, { ImageColor3 = C.muted })
        end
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
    mk("UIPadding", { PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 11), PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13) }, card)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3) }, card)

    local head = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
    }, card)
    local hb = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 10),
        Position = UDim2.new(0, 0, 0.5, -5),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, head)
    rnd(hb, 1)
    mk("TextLabel", {
        Size = UDim2.new(1, -10, 1, 0),
        Position = UDim2.new(0, 9, 0, 0),
        BackgroundTransparency = 1,
        Text = title:upper(),
        TextColor3 = self.acc,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, head)

    local entry = { frame = card, title = title, rows = {} }
    table.insert(self.cards, entry)
    tab.card = card
    tab.cardEntry = entry
    return card
end

local function addRow(self, tab, h)
    local card = tab.card or tab.page
    local entry = tab.cardEntry
    local r = mk("Frame", {
        Size = UDim2.new(1, 0, 0, h or 32),
        BackgroundTransparency = 1,
        LayoutOrder = #card:GetChildren() + 1,
    }, card)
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
    return r, lbl, entry
end

local function reg(self, entry, rowFrame, text)
    if entry then table.insert(entry.rows, rowFrame) end
    table.insert(self.rows, { frame = rowFrame, text = text })
end

function Gui:Toggle(tab, label, default, cb)
    local r, lbl, entry = addRow(self, tab, 32)
    lbl.Text = label
    reg(self, entry, r, label)
    local on = default and true or false
    local acc = self.acc

    local track = mk("Frame", {
        Size = UDim2.new(0, 34, 0, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
    }, r)
    rnd(track, 9)
    local tglGlow = Instance.new("UIStroke")
    tglGlow.Color = acc
    tglGlow.Thickness = 1
    tglGlow.Transparency = 1
    tglGlow.Parent = track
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
            tw(tglGlow, anim, { Transparency = 0.35 })
        else
            tw(track, anim, { BackgroundColor3 = C.ctrl })
            tw(knob, anim, { Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = C.muted })
            tw(tglGlow, anim, { Transparency = 1 })
        end
    end
    paint(0)

    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseButton1Click:Connect(function()
        on = not on
        paint(0.15)
        if cb then pcall(cb, on) end
    end)
    return {
        set = function(v) on = v; paint(0.12) end,
        get = function() return on end,
    }
end

function Gui:Slider(tab, label, default, min, max, cb, asInt)
    local r, lbl, entry = addRow(self, tab, 44)
    lbl.Size = UDim2.new(0.6, 0, 0, 18)
    lbl.Position = UDim2.new(0, 2, 0, 4)
    reg(self, entry, r, label)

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

    local hit = mk("Frame", { Size = UDim2.new(1, -4, 0, 26), Position = UDim2.new(0, 2, 0, 16), BackgroundTransparency = 1 }, r)
    local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 0.5, -1), BackgroundColor3 = C.ctrl, BorderSizePixel = 0 }, hit)
    rnd(bar, 1)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = self.acc, BorderSizePixel = 0 }, bar)
    rnd(fill, 1)
    local knob = mk("Frame", { Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(0, -5.5, 0.5, -5.5), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 2 }, bar)
    rnd(knob, 6)
    local kGlow = Instance.new("UIStroke")
    kGlow.Color = self.acc
    kGlow.Thickness = 2
    kGlow.Transparency = 0.25
    kGlow.Parent = knob

    local value = default
    local function paint()
        local a = (min ~= max) and math.clamp((value - min) / (max - min), 0, 1) or 0
        fill.Size = UDim2.new(a, 0, 1, 0)
        knob.Position = UDim2.new(a, -5.5, 0.5, -5.5)
        if asInt then
            valLbl.Text = tostring(math.floor(value + 0.5))
        else
            valLbl.Text = (math.abs(value) < 10 and string.format("%.2f", value)) or tostring(math.floor(value + 0.5))
        end
    end
    paint()

    local drag = false
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        value = min + (max - min) * rel
        if asInt then value = math.floor(value + 0.5) end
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
    local r, lbl, entry = addRow(self, tab, 34)
    lbl.Text = label
    reg(self, entry, r, label)
    local value = default or options[1]

    local box = mk("Frame", { Size = UDim2.new(0, 132, 0, 26), Position = UDim2.new(1, -134, 0.5, -13), BackgroundColor3 = C.ctrl, BorderSizePixel = 0, ClipsDescendants = true }, r)
    rnd(box, 7)
    line(box, 0.92)

    local cur = mk("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 9, 0, 0),
        BackgroundTransparency = 1, Text = tostring(value), TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    local chev = imgLabel(IMG.Chevron, 12, C.muted, box)
    chev.Position = UDim2.new(1, -21, 0.5, -6)
    chev.Rotation = 90

    local list = mk("Frame", {
        Size = UDim2.new(0, 132, 0, 0), Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = C.card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 5, Visible = false,
    }, r)
    rnd(list, 7)
    line(list, 0.9)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }, list)

    local open = false
    local function close()
        open = false
        tw(list, 0.12, { Size = UDim2.new(0, 132, 0, 0) })
        task.delay(0.13, function() if not open then list.Visible = false end end)
    end

    local function fillList()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for i, opt in ipairs(options) do
            local ob = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = tostring(opt),
                TextColor3 = (opt == value) and self.acc or C.text,
                Font = Enum.Font.GothamMedium, TextSize = 11, LayoutOrder = i, AutoButtonColor = false,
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
        tw(list, 0.16, { Size = UDim2.new(0, 132, 0, math.min(#options, 7) * 25 + 6) })
    end)

    return {
        set = function(v) value = v; cur.Text = tostring(v) end,
        get = function() return value end,
    }
end

function Gui:Keybind(tab, label, default, cb)
    local r, lbl, entry = addRow(self, tab, 34)
    lbl.Text = label
    reg(self, entry, r, label)
    local value = default

    local btn = mk("TextButton", {
        Size = UDim2.new(0, 86, 0, 24), Position = UDim2.new(1, -88, 0.5, -12),
        BackgroundColor3 = C.ctrl, BorderSizePixel = 0,
        Text = tostring(value):gsub("Enum%.KeyCode%.", ""):lower(),
        TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false,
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
    local r, lbl, entry = addRow(self, tab, 28)
    lbl.Text = label
    reg(self, entry, r, label)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.Position = UDim2.new(0, 0, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    r.BackgroundColor3 = C.ctrl
    rnd(r, 7)
    local btn = mk("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" }, r)
    btn.MouseEnter:Connect(function()
        tw(r, 0.12, { BackgroundColor3 = self.acc })
        tw(lbl, 0.12, { TextColor3 = Color3.fromRGB(255, 255, 255) })
    end)
    btn.MouseLeave:Connect(function()
        tw(r, 0.12, { BackgroundColor3 = C.ctrl })
        tw(lbl, 0.12, { TextColor3 = C.text })
    end)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return { button = btn }
end

function Gui:Stat(tab, label, value)
    local r, lbl, entry = addRow(self, tab, 22)
    lbl.Text = label
    lbl.TextColor3 = C.muted
    lbl.TextSize = 11
    reg(self, entry, r, label)
    local v = mk("TextLabel", {
        Size = UDim2.new(0, 180, 1, 0),
        Position = UDim2.new(1, -182, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, r)
    return {
        set = function(t) v.Text = tostring(t) end,
        get = function() return v.Text end,
    }
end

return Gui
