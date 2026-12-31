# ShizaClient — DEGRADE (Roblox)

Скрипт-хаб под **Delta** для **DEGRADE** (`129437813830973`, Knights Interactive).

## Запуск

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/ShizaClient.lua"))()
```

Локально: `dofile("ShizaClient.lua")` рядом с папкой `src/`.

## Что внутри

**ESP** — боксы (Drawing), заливка, HP-бар, имя, дистанция, трейсеры (от низа экрана или от центра), фильтр по команде, макс. дистанция.

**Aimbot** — камера (smooth) **и silent aim**: хук `__index` на `Mouse.Hit / HitPosition / Target`, выбор части тела, FOV-круг, файрвол видимости (raycast), игнор команды, тоггл по клавише.

**Misc** — Fly (`BodyVelocity`), Speed hack, Noclip, Anti-AFK, FPS cap.

**GUI** — тёмное окно 520×380: сайдбар-табы, анимированные тумблеры, слайдеры, дропдауны, кейбинд-пикеры, кнопки. Перетаскивается за шапку, сворачивается по `RightShift`.

## Структура

```
ShizaClient.lua      # лоадер (тянет src/init.lua)
src/init.lua         # сборка GUI + модулей, хоткеи
src/config.lua       # дефолты
src/util.lua         # хелперы (персонаж, команда, raycast, твины, рандом-теги)
src/gui.lua          # UI-библиотека (Tab, Toggle, Slider, Dropdown, Keybind, Button)
src/esp.lua          # ESP на Drawing + фолбэк на Highlight
src/aimbot.lua       # camera aim + silent aim + FOV circle
src/misc.lua         # fly, speed, noclip, anti-afk, fps cap
```

## Клавиши

`F` — aimbot · `X` — fly · `N` — noclip · `RightShift` — скрыть/показать GUI (всё переназначается в Config).

## Заметки

- Silent aim работает только если игра читает `Mouse.Hit` (лук/оружие DEGRADE через курсор). Если оружие raycast'ит от камеры напрямую — silent не зацепит, работает обычный camera aim.
- `Drawing` требуется для ESP/трейсеров/FOV; без него ESP падает в Highlight-режим (без трейсеров).
- Теги инстансов рандомизируются (`U.tag`), имён сервисов и `print` в коде нет — минимум сигнатур.
