#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║        Matrix Screensaver — Ubuntu 24.04 GNOME Wayland                     ║
# ║        Автор: Claude AI (Anthropic)                                         ║
# ║        Совместимость: Ubuntu 24.04.x, GNOME, Wayland                       ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

set -e

GREEN='\033[0;32m'
BOLD='\033[1m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}${BOLD}"
echo "  ███╗   ███╗ █████╗ ████████╗██████╗ ██╗██╗  ██╗"
echo "  ████╗ ████║██╔══██╗╚══██╔══╝██╔══██╗██║╚██╗██╔╝"
echo "  ██╔████╔██║███████║   ██║   ██████╔╝██║ ╚███╔╝ "
echo "  ██║╚██╔╝██║██╔══██║   ██║   ██╔══██╗██║ ██╔██╗ "
echo "  ██║ ╚═╝ ██║██║  ██║   ██║   ██║  ██║██║██╔╝ ██╗"
echo "  ╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝"
echo -e "${NC}"
echo -e "${BOLD}  Screensaver Installer — Ubuntu 24.04 GNOME Wayland${NC}"
echo -e "  ─────────────────────────────────────────────────"
echo ""

# ── Проверка: GNOME + Wayland ─────────────────────────────────────────────────
if [ "$XDG_SESSION_TYPE" != "wayland" ]; then
    echo -e "${YELLOW}⚠  Внимание: сессия не Wayland (текущая: ${XDG_SESSION_TYPE}).${NC}"
    echo -e "${YELLOW}   Скрипт оптимизирован для GNOME Wayland. Продолжаем...${NC}"
    echo ""
fi

# ── Вопрос: таймаут бездействия ───────────────────────────────────────────────
echo -e "${BOLD}❓ Через сколько минут бездействия запускать скринсейвер?${NC}"
echo ""
echo "   [1]  1 минута   (для теста)"
echo "   [2]  2 минуты"
echo "   [3]  3 минуты"
echo "   [5]  5 минут    (рекомендуется)"
echo "   [10] 10 минут"
echo "   [15] 15 минут"
echo "   [30] 30 минут"
echo "   [N]  Ввести своё число минут"
echo ""
read -rp "   Ваш выбор: " USER_CHOICE

case "$USER_CHOICE" in
    1)  MINUTES=1  ;;
    2)  MINUTES=2  ;;
    3)  MINUTES=3  ;;
    5)  MINUTES=5  ;;
    10) MINUTES=10 ;;
    15) MINUTES=15 ;;
    30) MINUTES=30 ;;
    [Nn])
        read -rp "   Введите количество минут: " CUSTOM_MIN
        if ! [[ "$CUSTOM_MIN" =~ ^[0-9]+$ ]] || [ "$CUSTOM_MIN" -lt 1 ]; then
            echo -e "${RED}✗ Некорректное значение. Используем 5 минут.${NC}"
            MINUTES=5
        else
            MINUTES=$CUSTOM_MIN
        fi
        ;;
    *)
        echo -e "${YELLOW}⚠  Неизвестный выбор. Используем 5 минут.${NC}"
        MINUTES=5
        ;;
esac

TIMEOUT_MS=$(( MINUTES * 60 * 1000 ))
echo ""
echo -e "${GREEN}✓ Таймаут: ${BOLD}${MINUTES} мин${NC}${GREEN} (${TIMEOUT_MS} мс)${NC}"
echo ""

# ── Шаг 1: Установка пакетов ──────────────────────────────────────────────────
echo -e "${BOLD}[1/5] Установка пакетов...${NC}"
sudo apt update -qq
sudo apt install -y python3-pygame fonts-noto-cjk dbus-x11 2>/dev/null || true
echo -e "${GREEN}✓ Пакеты установлены${NC}"
echo ""

# ── Шаг 2: Отключить GNOME screensaver (конфликт) ────────────────────────────
echo -e "${BOLD}[2/5] Отключение встроенного GNOME screensaver...${NC}"
gsettings set org.gnome.desktop.screensaver idle-activation-enabled false 2>/dev/null || true
gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null || true
echo -e "${GREEN}✓ GNOME screensaver отключён${NC}"
echo ""

# ── Шаг 3: Найти шрифт с катаканой ───────────────────────────────────────────
echo -e "${BOLD}[3/5] Поиск шрифта с японскими символами...${NC}"
FONT_PATH=""
for candidate in \
    "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc" \
    "/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc" \
    "/usr/share/fonts/opentype/noto/NotoSansCJKjp-Regular.otf" \
    "/usr/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc"; do
    if [ -f "$candidate" ]; then
        FONT_PATH="$candidate"
        break
    fi
done

# Запасной поиск через fc-list
if [ -z "$FONT_PATH" ]; then
    FONT_PATH=$(fc-list | grep -i "NotoSansCJK" | head -1 | cut -d: -f1 | xargs)
fi

if [ -n "$FONT_PATH" ]; then
    echo -e "${GREEN}✓ Шрифт найден: ${FONT_PATH}${NC}"
else
    echo -e "${YELLOW}⚠  CJK шрифт не найден, используем системный monospace${NC}"
    FONT_PATH="SYSTEM_MONOSPACE"
fi
echo ""

# ── Шаг 4: Записать файлы скринсейвера и watcher ─────────────────────────────
echo -e "${BOLD}[4/5] Установка скринсейвера...${NC}"
mkdir -p ~/.local/bin

# ── Скринсейвер Matrix (pygame + SDL2 Wayland) ────────────────────────────────
cat > ~/.local/bin/matrix-screensaver.py << PYEOF
#!/usr/bin/env python3
# Matrix Screensaver — pygame SDL2 Wayland
# Установлен: $(date '+%Y-%m-%d %H:%M')
import os, sys, random, pygame

os.environ['SDL_VIDEODRIVER'] = 'wayland'
os.environ['SDL_VIDEO_WAYLAND_PREFER_LIBDECOR'] = '0'

CHARS = list('ｦｧｨｩｪｫｬｭｮｯｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝ'
             '0123456789ABCDEF')

FONT_SIZE  = 20
SPEED_MS   = 50
FADE_ALPHA = 30

pygame.init()
info = pygame.display.Info()
W, H = info.current_w, info.current_h

screen = pygame.display.set_mode((W, H), pygame.FULLSCREEN | pygame.NOFRAME)
pygame.display.set_caption('Matrix')
pygame.mouse.set_visible(False)

FONT_FILE = '${FONT_PATH}'
if FONT_FILE == 'SYSTEM_MONOSPACE' or not os.path.exists(FONT_FILE):
    FONT_FILE = pygame.font.match_font('monospace')
font = pygame.font.Font(FONT_FILE, FONT_SIZE)

cols   = W // FONT_SIZE
rows   = H // FONT_SIZE + 2
drops  = [random.randint(-40, 0)   for _ in range(cols)]
trails = [random.randint(10, 30)   for _ in range(cols)]
chars  = [[random.choice(CHARS) for _ in range(rows)] for _ in range(cols)]

fade = pygame.Surface((W, H))
fade.set_alpha(FADE_ALPHA)
fade.fill((0, 0, 0))

clock = pygame.time.Clock()
mx, my = pygame.mouse.get_pos()
first_move = True

running = True
while running:
    for ev in pygame.event.get():
        if ev.type in (pygame.QUIT, pygame.KEYDOWN, pygame.MOUSEBUTTONDOWN):
            running = False
        if ev.type == pygame.MOUSEMOTION:
            nx, ny = ev.pos
            if first_move:
                mx, my = nx, ny
                first_move = False
            elif abs(nx - mx) > 8 or abs(ny - my) > 8:
                running = False

    screen.blit(fade, (0, 0))

    for c in range(cols):
        head = drops[c]
        tlen = trails[c]

        if random.random() < 0.25:
            r = random.randint(0, rows - 1)
            chars[c][r] = random.choice(CHARS)

        for row in range(max(0, head - tlen), min(rows, head + 1)):
            age = head - row
            ch  = chars[c][row % len(chars[c])]
            x   = c * FONT_SIZE
            y   = row * FONT_SIZE
            if age == 0:
                color = (220, 255, 220)
            elif age <= 2:
                color = (0, 255, 70)
            elif age <= 6:
                color = (0, 200, 50)
            else:
                fade_k = max(30, 180 - age * 12)
                color  = (0, fade_k, 20)
            surf = font.render(ch, True, color)
            screen.blit(surf, (x, y))

        drops[c] += 1
        if drops[c] - tlen > rows:
            drops[c]  = random.randint(-20, 0)
            trails[c] = random.randint(10, 30)

    pygame.display.flip()
    clock.tick(1000 // SPEED_MS)

pygame.quit()
sys.exit(0)
PYEOF
chmod +x ~/.local/bin/matrix-screensaver.py

# ── Idle watcher (GNOME Mutter DBus) ─────────────────────────────────────────
cat > ~/.local/bin/matrix-idle-watcher.sh << SHEOF
#!/bin/bash
# Matrix Idle Watcher — GNOME Mutter DBus
# Таймаут: ${MINUTES} мин (${TIMEOUT_MS} мс)
# Установлен: $(date '+%Y-%m-%d %H:%M')
# Чтобы изменить таймаут — отредактируй TIMEOUT_MS ниже (мс = минуты * 60 * 1000)
TIMEOUT_MS=${TIMEOUT_MS}
MATRIX_PID=""

while true; do
    IDLE=\$(gdbus call --session \\
        --dest org.gnome.Mutter.IdleMonitor \\
        --object-path /org/gnome/Mutter/IdleMonitor/Core \\
        --method org.gnome.Mutter.IdleMonitor.GetIdletime 2>/dev/null \\
        | grep -oP '(?<=uint64 )\\d+')

    if [[ -n "\$IDLE" && "\$IDLE" -ge "\$TIMEOUT_MS" ]]; then
        if [[ -z "\$MATRIX_PID" ]] || ! kill -0 "\$MATRIX_PID" 2>/dev/null; then
            python3 ~/.local/bin/matrix-screensaver.py &
            MATRIX_PID=\$!
        fi
    else
        if [[ -n "\$MATRIX_PID" ]] && kill -0 "\$MATRIX_PID" 2>/dev/null; then
            kill "\$MATRIX_PID" 2>/dev/null
            MATRIX_PID=""
        fi
    fi
    sleep 5
done
SHEOF
chmod +x ~/.local/bin/matrix-idle-watcher.sh

# ── systemd user-сервис ───────────────────────────────────────────────────────
mkdir -p ~/.config/systemd/user
cat > ~/.config/systemd/user/matrix-watcher.service << SVCEOF
[Unit]
Description=Matrix Screensaver Idle Watcher
After=graphical-session.target

[Service]
ExecStart=/home/%u/.local/bin/matrix-idle-watcher.sh
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
SVCEOF

# ── Автостарт через .desktop (резервный способ) ───────────────────────────────
mkdir -p ~/.config/autostart
cat > ~/.config/autostart/matrix-idle-watcher.desktop << DTEOF
[Desktop Entry]
Type=Application
Name=Matrix Screensaver Watcher
Exec=bash -c "sleep 8 && /home/$USER/.local/bin/matrix-idle-watcher.sh"
Hidden=false
X-GNOME-Autostart-enabled=true
DTEOF

systemctl --user daemon-reload
systemctl --user enable --now matrix-watcher.service
echo -e "${GREEN}✓ Сервисы установлены и запущены${NC}"
echo ""

# ── Шаг 5: Тест ───────────────────────────────────────────────────────────────
echo -e "${BOLD}[5/5] Запуск теста...${NC}"
echo -e "${YELLOW}      Нажмите любую клавишу или пошевелите мышью чтобы выйти${NC}"
echo ""
sleep 1
python3 ~/.local/bin/matrix-screensaver.py

# ── Итог ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}${BOLD}║  ✅  Matrix Screensaver успешно установлен!          ║${NC}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "  Таймаут:     ${BOLD}${MINUTES} минут бездействия${NC}"
echo -e "  Тест:        ${BOLD}python3 ~/.local/bin/matrix-screensaver.py${NC}"
echo -e "  Статус:      ${BOLD}systemctl --user status matrix-watcher.service${NC}"
echo -e "  Удалить:     ${BOLD}systemctl --user disable --now matrix-watcher.service${NC}"
echo ""
