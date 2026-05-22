# 🟢 Matrix Screensaver — Ubuntu 24.04 GNOME Wayland

Скринсейвер в стиле фильма «Матрица» с падающими японскими символами катаканы.  
Работает нативно на **GNOME + Wayland** через pygame/SDL2.

---

## 🚀 Установка

```bash
chmod +x ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh
./ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh
```

В процессе установки скрипт спросит **через сколько минут** бездействия запускать скринсейвер.

---

## ⏱ Изменить таймаут после установки

Открыть файл watcher:

```bash
nano ~/.local/bin/matrix-idle-watcher.sh
```

Найти строку:

```bash
TIMEOUT_MS=300000
```

Изменить значение по формуле: **минуты × 60 × 1000**

| Минуты | TIMEOUT_MS |
|--------|-----------|
| 1      | 60000     |
| 2      | 120000    |
| 3      | 180000    |
| 5      | 300000    |
| 10     | 600000    |
| 15     | 900000    |
| 30     | 1800000   |

После сохранения перезапустить сервис:

```bash
systemctl --user restart matrix-watcher.service
```

---

## 🎮 Управление

| Действие | Команда |
|----------|---------|
| Запустить тест сразу | `python3 ~/.local/bin/matrix-screensaver.py` |
| Выйти из скринсейвера | Любая клавиша или движение мышью |
| Статус сервиса | `systemctl --user status matrix-watcher.service` |
| Остановить | `systemctl --user stop matrix-watcher.service` |
| Запустить снова | `systemctl --user start matrix-watcher.service` |
| Полностью удалить | `systemctl --user disable --now matrix-watcher.service` |

---

## 🗂 Файлы установки

| Файл | Назначение |
|------|-----------|
| `~/.local/bin/matrix-screensaver.py` | Сам скринсейвер (pygame) |
| `~/.local/bin/matrix-idle-watcher.sh` | Следит за бездействием через GNOME DBus |
| `~/.config/systemd/user/matrix-watcher.service` | Автозапуск через systemd |
| `~/.config/autostart/matrix-idle-watcher.desktop` | Резервный автозапуск через GNOME |

---

## 🛠 Как работает (технически)

```
GNOME Wayland
    └─ org.gnome.Mutter.IdleMonitor (DBus)
           └─ GetIdletime() → мс бездействия
                  └─ если ≥ TIMEOUT_MS
                         └─ python3 matrix-screensaver.py
                                └─ pygame + SDL2 (Wayland нативно)
                                       └─ Японская катакана ﾆｿｺ падает сверху вниз 🟢
```

Idle detection идёт через **GNOME Mutter DBus** — единственный надёжный способ  
отслеживать бездействие на GNOME Wayland без сторонних зависимостей.

---

## ⚠️ Требования

- Ubuntu 24.04.x
- GNOME Shell (Wayland-сессия)
- `python3-pygame` — устанавливается автоматически
- `fonts-noto-cjk` — устанавливается автоматически

---

*Создан Claude AI (Anthropic) · 2026*
