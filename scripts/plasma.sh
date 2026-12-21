#!/usr/bin/env bash
# Pinky rice — то, что применяется только внутри сеанса KDE Plasma:
# тема Oxygen, рамки Se7enAero, звуки Windows 7, иконки, курсор, обои, панели, виджеты, сочетания клавиш.
# Можно запускать повторно — это же «вернуть оформление, если слетело».
set -euo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"
[ "${XDG_CURRENT_DESKTOP:-}" = "KDE" ] || { echo "Эту часть нужно запускать внутри сеанса KDE Plasma."; exit 1; }

echo "==> Тема Oxygen, иконки, курсор, звуки, обои"
# сбрасываем ключ ColorScheme, чтобы plasma-apply-colorscheme всегда пересобрал палитру и акцентный цвет
kwriteconfig6 --file kdeglobals --group General --key ColorScheme --delete
plasma-apply-colorscheme --accent-color '#86437d' OxygenDark || true
kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper true
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Oxygen
kwriteconfig6 --file kdeglobals --group Sounds --key Theme "Windows 7"
kwriteconfig6 --file plasmarc --group OSD --key kbdLayoutChangedEnabled false
/usr/lib/plasma-changeicons oxygen || true
plasma-apply-cursortheme --size 33 mizuki-psekai-cursor || true
plasma-apply-desktoptheme oxygen || true
plasma-apply-wallpaperimage ~/.local/share/wallpapers/kanonbg-night.png || true

echo "==> 4 рабочих стола"
VDM=(org.kde.KWin /VirtualDesktopManager)
n=$(qdbus6 "${VDM[@]}" org.freedesktop.DBus.Properties.Get org.kde.KWin.VirtualDesktopManager count)
while [ "$n" -lt 4 ]; do
  qdbus6 "${VDM[@]}" org.kde.KWin.VirtualDesktopManager.createDesktop "$n" "Рабочий стол $((n+1))"
  n=$((n+1))
done

echo "==> Раскладка клавиатуры us,ru (Super+Space, без OSD-уведомления)"
dbus-send --session --type=signal /Layouts org.kde.keyboard.reloadConfig

echo "==> Панели внизу на всех мониторах и виджеты"
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
  --method org.kde.PlasmaShell.evaluateScript "$(cat "$R/kde/layout-classic.js")" >/dev/null
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
  --method org.kde.PlasmaShell.evaluateScript "$(cat "$R/kde/desktop-widgets.js")" >/dev/null

echo "==> Сочетания клавиш"
python3 "$R/kde/shortcuts.py" >/dev/null

qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
echo "Оформление KDE применено ♡"
