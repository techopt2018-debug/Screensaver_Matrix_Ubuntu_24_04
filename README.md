# 🟢 Matrix Screensaver — Ubuntu 24.04 GNOME Wayland

Скринсейвер в стиле фильма «Матрица» с падающими японскими символами катаканы.  
Работает нативно на **GNOME + Wayland** через pygame/SDL2.

---

## 🚀 Установка с GitHub (одна команда)

```bash
git clone https://github.com/techopt2018-debug/Screensaver_Matrix_Ubuntu_24_04.git && cd Screensaver_Matrix_Ubuntu_24_04 && chmod +x ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh && ./ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh
```

Или по шагам:

```bash
# 1. Клонировать репозиторий
git clone https://github.com/techopt2018-debug/Screensaver_Matrix_Ubuntu_24_04.git

# 2. Перейти в папку
cd Screensaver_Matrix_Ubuntu_24_04

# 3. Дать права на выполнение
chmod +x ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh

# 4. Запустить установку
./ScreenSaver_Matrix_Claude_Ai_Ubuntu_24_04.sh
```

В процессе установки скрипт спросит **через сколько минут** бездействия запускать скринсейвер.

---

## ⏱ Изменить таймаут после установки

### Способ 1 — одна команда в терминале

Заменить число минут (здесь 10) на нужное:

```bash
# Изменить на 10 минут
sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=600000/' ~/.local/bin/matrix-idle-watcher.sh && systemctl --user restart matrix-watcher.service

# Изменить на 5 минут
sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=300000/' ~/.local/bin/matrix-idle-watcher.sh && systemctl --user restart matrix-watcher.service

# Изменить на 15 минут
sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=900000/' ~/.local/bin/matrix-idle-watcher.sh && systemctl --user restart matrix-watcher.service
```

### Способ 2 — через редактор

```bash
nano ~/.local/bin/matrix-idle-watcher.sh
```

Найти строку и изменить число:

```bash
TIMEOUT_MS=300000
```

Формула: **минуты × 60 × 1000**

| Минуты | Команда sed | TIMEOUT_MS |
|--------|-------------|-----------|
| 1      | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=60000/' ~/.local/bin/matrix-idle-watcher.sh`   | 60000     |
| 2      | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=120000/' ~/.local/bin/matrix-idle-watcher.sh`  | 120000    |
| 3      | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=180000/' ~/.local/bin/matrix-idle-watcher.sh`  | 180000    |
| 5      | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=300000/' ~/.local/bin/matrix-idle-watcher.sh`  | 300000    |
| 10     | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=600000/' ~/.local/bin/matrix-idle-watcher.sh`  | 600000    |
| 15     | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=900000/' ~/.local/bin/matrix-idle-watcher.sh`  | 900000    |
| 30     | `sed -i 's/^TIMEOUT_MS=.*/TIMEOUT_MS=1800000/' ~/.local/bin/matrix-idle-watcher.sh` | 1800000   |

После `nano` — перезапустить сервис:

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
| Полностью удалить | `systemctl --user disable --now matrix-watcher.service && rm -f ~/.local/bin/matrix-screensaver.py ~/.local/bin/matrix-idle-watcher.sh ~/.config/systemd/user/matrix-watcher.service ~/.config/autostart/matrix-idle-watcher.desktop` |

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
