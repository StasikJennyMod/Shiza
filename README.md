# ShizaClient — DEGRADE (Roblox)

Скрипт-хаб под экзекутор **Delta** для игры **DEGRADE** (`129437813830973`, Knights Interactive).

## Возможности

| Функция | Описание |
|---|---|
| ESP | Highlight + имя + HP-бар + дистанция, фильтр по команде, макс. дистанция |
| Aimbot | Наведение камеры на ближайшую цель в FOV, плавность, выбор части тела, toggle по клавише |
| Fly | Полёт по камере + WASD / Space / LeftCtrl, `BodyVelocity` |
| Speed | Изменение `WalkSpeed`, применяется после респавна |
| GUI | Перетаскиваемое окно, кнопки ON/OFF, числовые поля |

## Установка

1. Скопируй `ShizaClient.lua` в Delta (вкладка Scripts → New).
2. Запусти игру DEGRADE, нажми **Execute**.
3. Клавиши: `F` — aimbot, `X` — fly, кнопка `HIDE` — скрыть/показать окно.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/StasikJennyMod/Shiza/refs/heads/main/ShizaClient.lua"))()
```

> Репозиторий приватный — для `raw`-ссылки нужен публичный доступ или локальная вставка кода.

## Структура

```
ShizaClient.lua   # весь клиент: конфиг, ESP, aimbot, fly, speed, GUI
README.md
```

## API

- `gethui()` / `CoreGui` — родитель GUI и ESP-элементов
- `Drawing`-библиотека не требуется — используются `Highlight` + `BillboardGui`
- `BodyVelocity` для полёта, авто-сброс при выключении
- Смена персонажа (`CharacterAdded`) — переприменение скорости

## Тюнинг

Все параметры в таблице `Cfg` в начале файла: `aimbot_fov`, `aimbot_smooth`, `aimbot_part`, `esp_maxdist`, `fly_speed`, `speed_value`.
