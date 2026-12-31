# ShizaHub v14 — DEGRADE (Roblox / Delta Mobile)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/ShizaClient.lua"))()
```

## Интерфейс (AtlasHub-style)

- Иконки — Roblox-hosted Material Icons (`rbxassetid://` из набора Adonis MatIcons): home, explore/target, visibility, globe, person, settings, search, close, chevron; перекрашиваются `ImageColor3` (muted → accent при выборе/наведении)
- Градиенты (`UIGradient`): логотип-квадрат `s`, бейдж `FREE`, аватар профиля, фон окна и сайдбара
- Анимации: открытие/закрытие окна (UIScale 0.92↔1), слайд страницы таба при переключении, чип-подсветка активного таба, hover-твины кнопок/иконок, тумблеры с accent-обводкой, кастомный слайдер с glow-ручкой, выпадающие списки, фокус поиска
- Статус-строка слева сверху: `shiza | beta | fps | ping | время`
- Окно 580×420: сайдбар `ShizaHub FREE` + поиск + табы + профиль (@ник, FPS, PING) + CLOSE — без наложений
- Оверлей **Target info** справа: Name / Visible / Health / Distance / Weapon
- Поиск фильтрует строки и секции

## Табы

**Home** — FPS/Ping/range, Executor, Build, Game, Place ID, Job ID, Players, Rejoin, Server Hop, Watermark, Target Info.

**Combat** — разделы как в Atlas:
- **SILENT AIM** — тумблер, кнопка, FOV `0–90°`, Show FOV Circle, Snapline, Wallbang
- **TARGETS** — Target Mode (Players / Players+NPCs), Hitbox (Head/HRP/UpperTorso/LowerTorso), Hit Chance
- **FILTERS** — Wall Check, Team Check
- **AIMBOT · CAMERA** — тумблер, Activation (Hold Key / Toggle Key / Always), кнопка, FOV `0–90°`, Smoothness, Aim Style (Ease / Linear / Humanized), Priority (Crosshair / Distance / Health), Sticky Target, Prediction (Lead) + Lead Mult, Jitter `0–5°`, Max Distance `100–1500`, Show Aimbot FOV, Aimbot Snapline

**Visuals** — ESP Master, Boxes, Box Style (Full/Corners), Box Fill, Fill Transparency, Names, Distance, Weapon, Health Bar, Tracers (+from bottom), Chams, Rainbow, Visible Color, Show Team, Max Distance.

**World** — Fullbright, No Fog, FOV Override + слайдер (снимок Lighting при включении, восстановление при выключении, переприменение каждый Heartbeat, сброс Density атмосферы, не трогает FOV когда выключен).

**Player** — Speed (10 уровней 1–10: `20/26/33/41/50/60/72/85/100/120` WalkSpeed, фулл-байпас: `__index`-хук отдаёт игре фейковый WalkSpeed 16, `__newindex` глотает серверные сбросы, свой реальный WriteSpeed идёт через флаг `bypass.writing`, переприменение каждый Heartbeat, при выключении возврат к исходному), Fly (+key,speed), Noclip (+key), Spider Climb (+key, Climb Speed 8–60: цепляется за стену рейкастом в 4 стороны, `PlatformStand=true` + BodyVelocity — W/Space вверх, S/Ctrl вниз, A/D вдоль стены, прижим к стене `-normal*8`; байпас: игра читает `PlatformStand` как `false`, её попытки сбросить `PlatformStand=false` глотаются, `Humanoid:GetState()` во время лазания отдаёт `Freefall`; отцепление когда стены нет, при Fly или выключении), Infinite Jump, Jump Height, Auto Run, Save/Load Position, Teleport To Cursor, Teleport To Nearest Player.

**Settings** — FPS Cap, Hide GUI Button, Target Info, Anti AFK, Rejoin, Server Hop, Destroy UI.

## Файлы

```
ShizaClient.lua   лоадер
src/init.lua      сборка GUI + модулей + HUD-циклы
src/config.lua    Cfg (speed_level 1..10, spider, spider_key G, spider_speed 24)
src/util.lua      хелперы, safe uiParent, raycast, теги
src/gui.lua       UI-либа v14
src/esp.lua       ESP Drawing (full/corners), tracer, weapon, rainbow, chams
src/aimbot.lua    silent aim переписан по паттерну Vape/Aether/UniversalSilentAim: один __namecall-хук с диспетчером методов — Raycast (args[2] = направление на цель, длина сохраняется; запросы с RaycastParams FilterType Include пропускаются; при Wallbang — свежий Include-params на цель), FindPartOnRay/WithIgnoreList/WithWhitelist (args[1] = Ray.new(origin, dir*len); при Wallbang — фейковый хит {part, closest, normal, material}), ScreenPointToRay/ViewportPointToRay (новый Ray из камеры в цель), плюс hookfunction(Ray.new) для игр, создающих луч самими; цель выбирается в момент вызова луча; игнор-лист ControlScript/ControlModule/CameraScript/CameraModule/PlayerScripts и скриптов, пишущих camera.CFrame (ловится в __newindex); plausibleShot — длина ≥ 20, начало у камеры (≤40) или своего персонажа (≤25), направление в конусе FOV+15°; Hit Chance роллится на каждый перехват; camera aimbot (BindToRenderStep RenderPriority.Camera+1): режимы Always/Hold/Toggle (дефолт Always — мобилка), приоритет Crosshair/Distance/Health, sticky, предикция по пингу (дефолт выкл), стили Ease/Linear/Humanized, jitter, FOV 0–90°, счётчики [cast/ray/cam/rayfn] в HUD
src/misc.lua      fly/speed/noclip/infjump/autorun/tp/anti-afk/fps/rejoin/hop
src/world.lua     fullbright, nofog, fov
src/stats.lua     fps/ping метры
```

Тест: mock-стенд Lua 5.4 (Roblox API mock), init 6 табов, 94 клика, 12 слайдеров, хоткеи hide/show, пузырь, табы, фильтр, target info — 0 ошибок.
