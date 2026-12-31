-- Shiza v5 / stats: fps + ping meters

local Util, Cfg = ...
local U = Util

local Stats = { fps = 60, ping = 0, minFps = 999, maxFps = 0, sumFps = 0, nFps = 0 }
local last = tick()
local acc = 0
local frames = 0

function Stats.Step(dt)
    frames = frames + 1
    acc = acc + dt
    if acc >= 1 then
        Stats.fps = math.floor(frames / acc)
        if Stats.fps < Stats.minFps then Stats.minFps = Stats.fps end
        if Stats.fps > Stats.maxFps then Stats.maxFps = Stats.fps end
        Stats.sumFps = Stats.sumFps + Stats.fps
        Stats.nFps = Stats.nFps + 1
        acc = 0
        frames = 0
    end
    -- ping via Stats service (safe)
    local now = tick()
    if now - last >= 1 then
        last = now
        pcall(function()
            local svc = game:GetService("Stats")
            local item = svc.Network.ServerStatsItem["Data Ping"]
            Stats.ping = math.floor(item:GetValue())
        end)
    end
end

function Stats.AvgFps()
    if Stats.nFps == 0 then return 60 end
    return math.floor(Stats.sumFps / Stats.nFps)
end

function Stats.Init()
    U.RunService.RenderStepped:Connect(function(dt) Stats.Step(dt) end)
end

return Stats
