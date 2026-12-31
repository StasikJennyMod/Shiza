-- Shiza v3 / util

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TP = game:GetService("TeleportService")
local LP = Players.LocalPlayer

local U = {}

U.Players, U.RunService, U.UIS, U.TP, U.LP = Players, RunService, UIS, TP, LP

-- safe container for ScreenGui: gethui -> CoreGui -> PlayerGui
function U.uiParent()
    local p
    pcall(function() if gethui then p = gethui() end end)
    if p then return p end
    pcall(function() p = game:GetService("CoreGui") end)
    if p then return p end
    pcall(function() p = LP:WaitForChild("PlayerGui", 3) end)
    return p or LP:FindFirstChildOfClass("PlayerGui")
end

function U.character(plr)
    return plr and plr.Character
end

function U.root(plr)
    local ch = U.character(plr)
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

function U.humanoid(plr)
    local ch = U.character(plr)
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

function U.head(plr)
    local ch = U.character(plr)
    local h = ch and ch:FindFirstChild("Head")
    return h or (ch and ch:FindFirstChild("HumanoidRootPart"))
end

function U.alive(plr)
    local h = U.humanoid(plr)
    return h ~= nil and h.Health > 0 and U.root(plr) ~= nil
end

function U.sameTeam(plr)
    local a, b = LP.Team, plr.Team
    return a ~= nil and b ~= nil and a == b
end

function U.dist(a, b)
    local ra, rb = U.root(a), U.root(b)
    if ra and rb then return (ra.Position - rb.Position).Magnitude end
    return math.huge
end

function U.mk(class, props, parent)
    local i = Instance.new(class)
    if props then
        for k, v in pairs(props) do i[k] = v end
    end
    if parent then i.Parent = parent end
    return i
end

function U.round(i, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = i
    return c
end

function U.stroke(i, col, trans, th)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.fromRGB(255, 255, 255)
    s.Transparency = trans or 0.85
    s.Thickness = th or 1
    s.Parent = i
    return s
end

function U.tween(inst, dur, props)
    local ts = game:GetService("TweenService")
    local t = ts:Create(inst, TweenInfo.new(dur or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local _rng = Random.new(math.floor(os.clock() * 1000000) % 2147483647)
function U.tag(base)
    local s = ""
    for _ = 1, 6 do
        s = s .. string.char(_rng:NextInteger(97, 122))
    end
    return (base or "x") .. "_" .. s
end

function U.visible(fromPos, toPos)
    local filter = {}
    local ch = LP.Character
    if ch then table.insert(filter, ch) end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = filter
    local ok, res = pcall(function()
        return workspace:Raycast(fromPos, toPos - fromPos, params)
    end)
    if not ok then return true end
    return res == nil
end

function U.keyName(k)
    if not k then return "none" end
    local s = tostring(k)
    return (s:gsub("Enum%.KeyCode%.", "")):lower()
end

function U.copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, val in pairs(v) do t[k] = U.copy(val) end
    return t
end

return U
