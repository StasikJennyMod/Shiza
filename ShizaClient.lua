--[[
    ShizaClient — DEGRADE (place 129437813830973)
    Executor: Delta (Android) / syn-compatible APIs
    Entry point: loadstring(game:HttpGet("<raw url>/ShizaClient.lua"))()
    Local:       dofile("ShizaClient.lua")
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local LP = Players.LocalPlayer
local HOST = (gethui and gethui()) or CoreGui

-- =====================  CONFIG  =====================
local Cfg = {
    esp          = true,
    esp_team     = false,
    esp_maxdist  = 600,
    aimbot       = false,
    aimbot_key   = Enum.KeyCode.F,
    aimbot_fov   = 120,
    aimbot_smooth = 0.25,
    aimbot_part  = "Head",
    aimbot_team  = false,
    fly          = false,
    fly_key      = Enum.KeyCode.X,
    fly_speed    = 70,
    speed        = false,
    speed_value  = 32,
}

-- =====================  UTILS  =====================
local function getRoot(plr)
    local ch = plr and plr.Character
    return ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
end

local function alive(plr)
    local hrp, hum = getRoot(plr)
    return hrp ~= nil and hum ~= nil and hum.Health > 0
end

local function isSameTeam(plr)
    local a, b = LP.Team, plr.Team
    return a ~= nil and b ~= nil and a == b
end

local function shouldSkip(plr)
    if plr == LP then return true end
    if not alive(plr) then return true end
    if Cfg.aimbot_team and isSameTeam(plr) then return true end
    return false
end

-- =====================  ESP  =====================
local espCache = {}

local function destroyEsp(plr)
    local e = espCache[plr]
    if not e then return end
    if e.hl then e.hl:Destroy() end
    if e.bg then e.bg:Destroy() end
    espCache[plr] = nil
end

local function makeEsp(plr)
    local ch = plr.Character
    if not ch then return end

    local hl = Instance.new("Highlight")
    hl.Name = "ShizaESP"
    hl.Adornee = ch
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = HOST

    local bg = Instance.new("BillboardGui")
    bg.Name = "ShizaESP_Label"
    bg.Adornee = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
    bg.Size = UDim2.new(0, 140, 0, 34)
    bg.StudsOffset = Vector3.new(0, 2.2, 0)
    bg.AlwaysOnTop = true
    bg.Enabled = Cfg.esp
    bg.Parent = HOST

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(1, 0, 0.55, 0)
    name.BackgroundTransparency = 1
    name.Font = Enum.Font.GothamBold
    name.TextSize = 13
    name.TextColor3 = Color3.fromRGB(255, 255, 255)
    name.TextStrokeTransparency = 0.3
    name.Text = plr.Name
    name.Parent = bg

    local hpBar = Instance.new("Frame")
    hpBar.Size = UDim2.new(1, 0, 0.28, 0)
    hpBar.Position = UDim2.new(0, 0, 0.62, 0)
    hpBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    hpBar.BorderSizePixel = 0
    hpBar.Parent = bg

    local hpFill = Instance.new("Frame")
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.BackgroundColor3 = Color3.fromRGB(70, 220, 90)
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpBar

    espCache[plr] = { hl = hl, bg = bg, hp = hpFill, hpbar = hpBar }
end

local function refreshEsp()
    local myRoot = select(1, getRoot(LP))

    for plr, e in pairs(espCache) do
        if not plr.Parent or not plr.Character then
            destroyEsp(plr)
        end
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            if not espCache[plr] and plr.Character then
                makeEsp(plr)
            end
            local e = espCache[plr]
            if e then
                local root, hum = getRoot(plr)
                local ok = Cfg.esp and root ~= nil and hum ~= nil and hum.Health > 0
                if ok and isSameTeam(plr) and not Cfg.esp_team then ok = false end
                if ok and myRoot then
                    ok = (root.Position - myRoot.Position).Magnitude <= Cfg.esp_maxdist
                end
                e.hl.Enabled = ok
                e.bg.Enabled = ok
                if root and hum then
                    e.hl.Adornee = plr.Character
                    e.bg.Adornee = plr.Character:FindFirstChild("Head") or root
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    e.hp.Size = UDim2.new(pct, 0, 1, 0)
                    e.hp.BackgroundColor3 = Color3.fromRGB(
                        math.floor(255 * (1 - pct)),
                        math.floor(220 * pct),
                        50
                    )
                    local dist = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or 0
                    e.name = e.name or e.bg:FindFirstChildWhichIsA("TextLabel")
                    if e.name then e.name.Text = string.format("%s [%d]", plr.Name, dist) end
                end
            end
        end
    end
end

Players.PlayerRemoving:Connect(function(plr)
    destroyEsp(plr)
end)

-- =====================  AIMBOT  =====================
local function getTarget()
    local cam = Workspace.CurrentCamera
    local vp = cam.ViewportSize
    local mid = Vector2.new(vp.X / 2, vp.Y / 2)
    local best, bestDist = nil, Cfg.aimbot_fov

    for _, plr in ipairs(Players:GetPlayers()) do
        if not shouldSkip(plr) then
            if not (Cfg.aimbot_team and isSameTeam(plr)) then
                local ch = plr.Character
                local part = ch and (ch:FindFirstChild(Cfg.aimbot_part) or ch:FindFirstChild("HumanoidRootPart"))
                if part then
                    local screen, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local d = (Vector2.new(screen.X, screen.Y) - mid).Magnitude
                        if d < bestDist then
                            best, bestDist = plr, d
                        end
                    end
                end
            end
        end
    end
    return best
end

local function aimStep()
    if not Cfg.aimbot then return end
    local target = getTarget()
    if not target then return end
    local ch = target.Character
    local part = ch and (ch:FindFirstChild(Cfg.aimbot_part) or ch:FindFirstChild("HumanoidRootPart"))
    local cam = Workspace.CurrentCamera
    if not part then return end

    local camPos = cam.CFrame.Position
    local want = CFrame.lookAt(camPos, part.Position)
    cam.CFrame = Cfg.aimbot_smooth > 0
        and cam.CFrame:Lerp(want, Cfg.aimbot_smooth)
        or want
end

-- =====================  FLY  =====================
local flyVel
local function flyStep(dt)
    local hrp, hum = getRoot(LP)
    if not hrp or not hum then return end

    if not Cfg.fly then
        if flyVel then
            flyVel:Destroy()
            flyVel = nil
        end
        return
    end

    if not flyVel or flyVel.Parent ~= hrp then
        flyVel = Instance.new("BodyVelocity")
        flyVel.Name = "ShizaFly"
        flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyVel.Velocity = Vector3.zero
        flyVel.Parent = hrp
    end

    local dir = Vector3.zero
    local cam = Workspace.CurrentCamera
    local cf = cam.CFrame

    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

    flyVel.Velocity = dir.Magnitude > 0 and dir.Unit * Cfg.fly_speed or Vector3.zero
    hum.PlatformStand = true
end

-- =====================  SPEED  =====================
local function applySpeed()
    local _, hum = getRoot(LP)
    if hum then
        hum.WalkSpeed = Cfg.speed and Cfg.speed_value or 16
    end
end

-- =====================  UI  =====================
local function buildGui()
    local sg = Instance.new("ScreenGui")
    sg.Name = "ShizaClient"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = HOST

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 330)
    frame.Position = UDim2.new(0.5, -130, 0.5, -165)
    frame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    frame.BorderSizePixel = 0
    frame.Visible = true
    frame.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 0
    title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    title.Text = "  SHIZA CLIENT  |  DEGRADE"
    title.TextColor3 = Color3.fromRGB(255, 80, 80)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 60, 0, 20)
    toggleBtn.Position = UDim2.new(1, -64, 0, 5)
    toggleBtn.Text = "HIDE"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 10
    toggleBtn.Parent = frame

    local list = Instance.new("Frame")
    list.Size = UDim2.new(1, -16, 1, -42)
    list.Position = UDim2.new(0, 8, 0, 36)
    list.BackgroundTransparency = 1
    list.Parent = frame

    local ui = Instance.new("UIListLayout")
    ui.SortOrder = Enum.SortOrder.LayoutOrder
    ui.Padding = UDim.new(0, 6)
    ui.Parent = list

    local function row(label, key, isBool, minv, maxv)
        local rowf = Instance.new("Frame")
        rowf.Size = UDim2.new(1, 0, 0, 30)
        rowf.BackgroundColor3 = Color3.fromRGB(26, 26, 32)
        rowf.BorderSizePixel = 0
        rowf.Parent = list

        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 5)
        rc.Parent = rowf

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(0.6, 0, 1, 0)
        l.Position = UDim2.new(0, 8, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = label
        l.TextColor3 = Color3.fromRGB(230, 230, 230)
        l.Font = Enum.Font.GothamSemibold
        l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = rowf

        if isBool then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(0, 70, 0, 22)
            btn.Position = UDim2.new(1, -80, 0, 4)
            btn.BackgroundColor3 = Cfg[key] and Color3.fromRGB(70, 200, 90) or Color3.fromRGB(70, 70, 80)
            btn.Text = Cfg[key] and "ON" or "OFF"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 11
            btn.Parent = rowf
            btn.MouseButton1Click:Connect(function()
                Cfg[key] = not Cfg[key]
                btn.Text = Cfg[key] and "ON" or "OFF"
                btn.BackgroundColor3 = Cfg[key] and Color3.fromRGB(70, 200, 90) or Color3.fromRGB(70, 70, 80)
                if key == "speed" then applySpeed() end
            end)
        else
            local sv = Instance.new("TextBox")
            sv.Size = UDim2.new(0, 70, 0, 22)
            sv.Position = UDim2.new(1, -80, 0, 4)
            sv.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
            sv.Text = tostring(Cfg[key])
            sv.TextColor3 = Color3.fromRGB(255, 255, 255)
            sv.Font = Enum.Font.GothamBold
            sv.TextSize = 11
            sv.Parent = rowf
            sv.FocusLost:Connect(function()
                local n = tonumber(sv.Text)
                if n then
                    if minv then n = math.clamp(n, minv, maxv or n) end
                    Cfg[key] = n
                    if key == "speed_value" then applySpeed() end
                end
                sv.Text = tostring(Cfg[key])
            end)
        end
    end

    row("ESP", "esp", true)
    row("ESP Max Distance", "esp_maxdist", false, 50, 2000)
    row("Aimbot (F)", "aimbot", true)
    row("Aimbot FOV", "aimbot_fov", false, 10, 500)
    row("Aimbot Smooth", "aimbot_smooth", false, 0.01, 1)
    row("Fly (X)", "fly", true)
    row("Speed", "speed", true)
    row("Speed Value", "speed_value", false, 16, 200)

    -- drag
    local dragging, dragInput, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local visible = true
    toggleBtn.MouseButton1Click:Connect(function()
        visible = not visible
        list.Visible = visible
        toggleBtn.Text = visible and "HIDE" or "SHOW"
    end)

    return sg, frame
end

-- =====================  INPUT  =====================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Cfg.aimbot_key then
        Cfg.aimbot = not Cfg.aimbot
    elseif input.KeyCode == Cfg.fly_key then
        Cfg.fly = not Cfg.fly
        if not Cfg.fly then
            local _, hum = getRoot(LP)
            if hum then hum.PlatformStand = false end
        end
    end
end)

LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    applySpeed()
end)

-- =====================  LOOP  =====================
local ui, frame = buildGui()

RunService.RenderStepped:Connect(function(dt)
    if not Workspace.CurrentCamera then return end
    refreshEsp()
    aimStep()
    flyStep(dt)
end)

applySpeed()
print("[ShizaClient] loaded — DEGRADE")
