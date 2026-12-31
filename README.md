# ShizaHub v5 — DEGRADE (Roblox / Delta Mobile)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/ShizaClient.lua"))()
```

## Интерфейс (AtlasHub-style)

- Статус-строка слева сверху: `shiza | beta | fps | ping | время`
- Окно 600×430: сайдбар `ShizaHub FREE` + поиск опций + табы `⌂ Home / ✦ Combat / ◉ Visuals / ◍ World / ☺ Player / ⚙ Settings` + профиль (@ник, FPS, Ping) + CLOSE
- Контент: заголовок таба + подзаголовок, карточные секции (карточка = фон `#15161D`, скругление 10)
- Плавающий пузырь `s` (тап — открыть/закрыть)
- Оверлей **◎ Target info**: Name / Visible / Health / Distance / Weapon
- Поиск по опциям фильтрует строки и секции

## Табы

**Home** — FPS/Ping/range, Executor, Build, Game, Place ID, Job ID, Players, Rejoin, Server Hop, Watermark, Target Info.

**Combat** — Silent Aim, Silent Aim Mode (silent/camera), кнопка-бинд, Smooth, Targets (Players / Players+NPCs), Hitbox (Head/HRP/UpperTorso/LowerTorso), Hit Chance, Wall Check, Team Check, FOV, Show FOV, Snapline.

**Visuals** — ESP Master, Boxes, Box Style (Full/Corners), Box Fill, Fill Transparency, Names, Distance, Weapon, Health Bar, Tracers (+from bottom), Chams, Rainbow, Visible Color, Show Team, Max Distance.

**World** — Fullbright, No Fog, FOV Override + слайдер.

**Player** — Speedhack, Extra Speed, Fly (+key,speed), Noclip (+key), Infinite Jump, Jump Height, Auto Run, Save/Load Position, Teleport To Cursor, Teleport To Nearest Player.

**Settings** — FPS Cap, Hide GUI Button, Target Info, Anti AFK, Rejoin, Server Hop, Destroy UI.

## Файлы

```
ShizaClient.lua   лоадер
src/init.lua      сборка GUI + модулей + HUD-циклы
src/config.lua    Cfg
src/util.lua      хелперы, safe uiParent, raycast, теги
src/gui.lua       UI-либа v5
src/esp.lua       ESP Drawing (full/corners), tracer, weapon, rainbow, chams
src/aimbot.lua    silent/camera aim, FOV circle, snapline, NPC targets, hit chance
src/misc.lua      fly/speed/noclip/infjump/autorun/tp/anti-afk/fps/rejoin/hop
src/world.lua     fullbright, nofog, fov
src/stats.lua     fps/ping метры
```

Тест: mock-стенд Lua 5.4 (Roblox API mock), init 6 табов, 94 клика, 12 слайдеров, корутины HUD, хоткеи — 0 ошибок.
