# ShizaClient v3 — DEGRADE (Roblox)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/ShizaClient.lua"))()
```

Delta Mobile friendly. Плавающий пузырь «s» (драг = переместить, тап = открыть/закрыть).

## Табы

**Visuals** — ESP master, Box, Fill, Health Bar, Name, Distance, Tracer (+from bottom), Chams (Highlight), Show Team, Max Distance; Fullbright, No Fog, FOV Override + значение.

**Aimbot** — master, Silent Aim (хук `Mouse.Hit/HitPosition/Target`), toggle key, FOV Radius, Smooth, Part (Head/HRP/UpperTorso/LowerTorso), Ignore Team, Visible Only, FOV Circle.

**Move** — Fly + key + speed, Speed + WalkSpeed, Noclip + key, Infinite Jump, Jump Power, Save/Load Point, Teleport To Cursor, Teleport To Nearest Player.

**Misc** — Anti AFK, FPS Cap, Watermark, Rejoin, Server Hop.

**Config** — Hide GUI key, Destroy UI.

## Файлы

```
ShizaClient.lua   лоадер (тянет src/init.lua)
src/init.lua      сборка GUI + модулей + хоткеи
src/config.lua    дефолты (Cfg)
src/util.lua      хелперы, safe uiParent (gethui → CoreGui → PlayerGui), raycast, теги
src/gui.lua       минималистичная UI-либа
src/esp.lua       Drawing ESP + Highlight chams
src/aimbot.lua    camera aim + silent aim + FOV circle
src/misc.lua      fly/speed/noclip/infjump/tp/anti-afk/fps/rejoin/hop
src/world.lua     fullbright, nofog, FOV
```

## Тест

Прогнано на mock-стенке (Lua 5.4, эмуляция Roblox API): init, 5 табов, 75 кликов по компонентам, 10 слайдер-драгов, RenderStepped/Heartbeat/Stepped, хоткеи — 0 ошибок.
