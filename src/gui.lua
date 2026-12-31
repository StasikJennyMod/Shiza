-- Shiza v5 / gui — AtlasHub-style: sidebar, search, stats, overlays

local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local C = {
    bg    = Color3.fromRGB(15, 16, 21),
    side  = Color3.fromRGB(11, 12, 16),
    card  = Color3.fromRGB(21, 22, 29),
    ctrl  = Color3.fromRGB(29, 31, 40),
    text  = Color3.fromRGB(235, 237, 242),
    muted = Color3.fromRGB(128, 132, 145),
    dim   = Color3.fromRGB(88, 92, 104),
}

local ICONS = {
    Home = "⌂", Combat = "✦", Skins = "◈", Player = "☺", Farm = "❖",
    Visuals = "◉", World = "◍", Map = "▦", Settings = "⚙",
}

local function mk(c, p, par)
    local i = Instance.new(c)
    if p then for k, v in pairs(p) do i[k] = v end end
    if par then i.Parent = par end
    return i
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
    self.W, self.H = 600, 430
    self.SIDE = 156

    self.sg = mk("ScreenGui", {
        Name = "shz_" .. string.format("%x", math.random(0x100000, 0xFFFFFF)),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    }, uiParent())

    -- ===== status strip (top-left) =====
    local strip = mk("Frame", {
        Size = UDim2.new(0, 250, 0, 24),
        Position = UDim2.new(0, 10, 0, 8),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.45,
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
    line(main, 0.9)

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

    mk("TextLabel", {
        Size = UDim2.new(0, 120, 0, 20),
        Position = UDim2.new(0, 12, 0, 12),
        BackgroundTransparency = 1,
        Text = "ShizaHub",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, side)
    local badge = mk("Frame", {
        Size = UDim2.new(0, 36, 0, 14),
        Position = UDim2.new(0, 12, 0, 33),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, side)
    rnd(badge, 4)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "FREE",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 8,
    }, badge)
    mk("TextLabel", {
        Size = UDim2.new(0, 100, 0, 14),
        Position = UDim2.new(0, 54, 0, 33),
        BackgroundTransparency = 1,
        Text = "v5 · degrade",
        TextColor3 = C.dim,
        Font = Enum.Font.Gotham,
        TextSize = 9,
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
    line(searchBox, 0.94)
    mk("TextLabel", {
        Size = UDim2.new(0, 14, 1, 0),
        Position = UDim2.new(0, 7, 0, 0),
        BackgroundTransparency = 1,
        Text = "⌕",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
    }, searchBox)
    local searchInput = mk("TextBox", {
        Size = UDim2.new(1, -26, 1, 0),
        Position = UDim2.new(0, 22, 0, 0),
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

    -- tabs
    self.tabList = mk("Frame", {
        Size = UDim2.new(1, -20, 1, -220),
        Position = UDim2.new(0, 10, 0, 90),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, side)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, self.tabList)
    local tabScroll = mk("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, self.tabList)
    local tabLay = mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, tabScroll)
    self.tabList = tabScroll

    -- profile block
    local prof = mk("Frame", {
        Size = UDim2.new(1, -16, 0, 92),
        Position = UDim2.new(0, 8, 1, -184),
        BackgroundColor3 = C.card,
        BorderSizePixel = 0,
    }, side)
    rnd(prof, 9)
    line(prof, 0.95)
    local av = mk("Frame", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
    }, prof)
    rnd(av, 14)
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "S",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 13,
    }, av)
    mk("TextLabel", {
        Size = UDim2.new(1, -46, 0, 10),
        Position = UDim2.new(0, 42, 0, 6),
        BackgroundTransparency = 1,
        Text = "WELCOME BACK",
        TextColor3 = C.dim,
        Font = Enum.Font.GothamBold,
        TextSize = 7,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.userLbl = mk("TextLabel", {
        Size = UDim2.new(1, -46, 0, 14),
        Position = UDim2.new(0, 42, 0, 15),
        BackgroundTransparency = 1,
        Text = "@user",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.fpsLbl = mk("TextLabel", {
        Size = UDim2.new(1, -16, 0, 12),
        Position = UDim2.new(0, 8, 0, 44),
        BackgroundTransparency = 1,
        Text = "FPS: 60",
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.pingLbl = mk("TextLabel", {
        Size = UDim2.new(1, -16, 0, 12),
        Position = UDim2.new(0, 8, 0, 58),
        BackgroundTransparency = 1,
        Text = "Ping: 0 ms",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, prof)
    self.pingLbl.Position = UDim2.new(0, 8, 0, 58)

    local closeBtn = mk("TextButton", {
        Size = UDim2.new(1, -16, 0, 26),
        Position = UDim2.new(0, 8, 1, -84),
        BackgroundColor3 = C.ctrl,
        BorderSizePixel = 0,
        Text = "CLOSE",
        TextColor3 = C.muted,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
    }, side)
    rnd(closeBtn, 7)
    closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = self.acc end)
    closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = C.muted end)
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
        Size = UDim2.new(1, -28, 0, 24),
        Position = UDim2.new(0, 16, 0, 12),
        BackgroundTransparency = 1,
        Text = "home",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)
    self.subLbl = mk("TextLabel", {
        Size = UDim2.new(1, -28, 0, 14),
        Position = UDim2.new(0, 16, 0, 35),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C.muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, content)
    self.body = mk("Frame", {
        Size = UDim2.new(1, 0, 1, -52),
        Position = UDim2.new(0, 0, 0, 52),
        BackgroundTransparency = 1,
    }, content)

    -- drag window by content header area
    local dragging, dragStart, startPos, dragInput
    content.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    content.InputChanged:Connect(function(input)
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

    -- search filter
    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        self:Filter(searchInput.Text)
    end)

    -- user name
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        if lp then self.userLbl.Text = "@" .. lp.Name end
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

function Gui:SetStats(fps, ping, clock)
    fps = math.floor(fps or 60)
    ping = math.floor(ping or 0)
    self.fpsLbl.Text = "FPS: " .. fps
    self.pingLbl.Text = "Ping: " .. ping .. " ms"
    self.stripLbl.Text = string.format("shiza | beta | %d fps | %d ms | %s", fps, ping, clock or "00:00:00")
end

-- search across all rows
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
            for _, r in ipairs(card.rows) do
                if r.Visible then show = true break end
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
    mk("TextLabel", {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.new(0, 10, 0, 7),
        BackgroundTransparency = 1,
        Text = "◎ Target info",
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
            Position = UDim2.new(0, 10, 0, 26 + (i - 1) * 15),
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
            Position = UDim2.new(1, -110, 0, 26 + (i - 1) * 15),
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
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Text = "  " .. (ICONS[name] or "•") .. "   " .. name,
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = idx,
    }, self.tabList)
    rnd(btn, 7)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 2, 0, 14),
        Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = self.acc,
        BorderSizePixel = 0,
        Visible = false,
    }, btn)
    rnd(bar, 1)

    local page = mk("ScrollingFrame", {
        Size = UDim2.new(1, -26, 1, -10),
        Position = UDim2.new(0, 14, 0, 4),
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

    local tab = { name = name, subtitle = subtitle or "", btn = btn, page = page, bar = bar }

    local function select()
        for _, t in ipairs(self.tabs) do
            t.page.Visible = false
            t.btn.TextColor3 = C.muted
            t.bar.Visible = false
            t.btn.BackgroundTransparency = 1
        end
        page.Visible = true
        btn.TextColor3 = C.acc
        btn.BackgroundTransparency = 0.9
        btn.BackgroundColor3 = C.card
        bar.Visible = true
        self.curTab = name
        self.titleLbl.Text = name
        self.subLbl.Text = subtitle
    end

    btn.MouseButton1Click:Connect(select)
    btn.MouseEnter:Connect(function() if self.curTab ~= name then btn.TextColor3 = C.text end end)
    btn.MouseLeave:Connect(function() if self.curTab ~= name then btn.TextColor3 = C.muted end end)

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
    mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, card)
    mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, card)

    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = "  " .. title:upper(),
        TextColor3 = self.acc,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
    }, card)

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

    local hit = mk("Frame", { Size = UDim2.new(1, -4, 0, 26), Position = UDim2.new(0, 2, 0, 18), BackgroundTransparency = 1 }, r)
    local bar = mk("Frame", { Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 0.5, -1), BackgroundColor3 = C.ctrl, BorderSizePixel = 0 }, hit)
    rnd(bar, 1)
    local fill = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = self.acc, BorderSizePixel = 0 }, bar)
    rnd(fill, 1)
    local knob = mk("Frame", { Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(0, -5.5, 0.5, -5.5), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 2 }, bar)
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
    local r, lbl, entry = addRow(self, tab, 34)
    lbl.Text = label
    reg(self, entry, r, label)
    local value = default or options[1]

    local box = mk("Frame", { Size = UDim2.new(0, 132, 0, 26), Position = UDim2.new(1, -134, 0.5, -13), BackgroundColor3 = C.ctrl, BorderSizePixel = 0, ClipsDescendants = true }, r)
    rnd(box, 7)
    line(box, 0.92)

    local cur = mk("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0), Position = UDim2.new(0, 9, 0, 0),
        BackgroundTransparency = 1, Text = tostring(value), TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    }, box)
    mk("TextLabel", {
        Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -18, 0, 0),
        BackgroundTransparency = 1, Text = "⌄", TextColor3 = C.muted,
        Font = Enum.Font.GothamBold, TextSize = 12,
    }, box)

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
        tw(list, 0.1, { Size = UDim2.new(0, 132, 0, 0) })
        task.delay(0.11, function() if not open then list.Visible = false end end)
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
        tw(list, 0.14, { Size = UDim2.new(0, 132, 0, math.min(#options, 7) * 25 + 6) })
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

-- small key-value stat row (home page)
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
    }, r)
    return {
        set = function(t) v.Text = tostring(t) end,
        get = function() return v.Text end,
    }
end

return Gui
