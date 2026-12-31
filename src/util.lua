-- ShizaClient / util

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local U = {}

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
    return ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
end

function U.alive(plr)
    local h = U.humanoid(plr)
    return h ~= nil and h.Health > 0 and U.root(plr) ~= nil
end

function U.sameTeam(plr)
    local a, b = LP.Team, plr.Team
    return a ~= nil and b ~= nil and a == b
end

function U.distTo(plr)
    local a, b = U.root(LP), U.root(plr)
    if a and b then return (a.Position - b.Position).Magnitude end
    return math.huge
end

function U.mk(class, props, parent)
    local inst = Instance.new(class)
    if props then
        for k, v in pairs(props) do inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

function U.round(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = inst
    return c
end

function U.stroke(inst, color, trans, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Transparency = trans or 0.85
    s.Thickness = thick or 1
    s.Parent = inst
    return s
end

function U.gradient(inst, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Parent = inst
    return g
end

function U.tween(inst, dur, props, style)
    local TweenService = game:GetService("TweenService")
    local t = TweenService:Create(inst, TweenInfo.new(dur or 0.18,
        style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- randomize generated instance suffixes (anti static scan)
local _rng = Random.new(math.floor(os.clock() * 1000000) % 2147483647)
function U.tag(base)
    local s = ""
    for _ = 1, 6 do
        s = s .. string.char(_rng:NextInteger(97, 122))
    end
    return (base or "x") .. "_" .. s
end

-- visibility raycast (client-side only, no instance creation churn)
function U.visible(fromPos, toPos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LP.Character or Instance.new("Folder") }
    local res = workspace:Raycast(fromPos, toPos - fromPos, params)
    return res == nil
end

function U.lerp(a, b, t)
    return a + (b - a) * t
end

function U.lerpVec2(a, b, t)
    return Vector2.new(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t)
end

-- safe tostring for keys
function U.keyName(k)
    if not k then return "None" end
    return tostring(k):gsub("Enum.KeyCode.", "")
end

-- pick humanoid root for movement helpers
function U.myRoot()
    return U.root(LP)
end

function U.myHumanoid()
    return U.humanoid(LP)
end

U.Players = Players
U.RunService = RunService
U.UIS = UIS
U.LP = LP

return U
