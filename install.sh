#!/usr/bin/env bash
# Pinky rice (KDE Plasma + niri) — установка одной командой.
#   ./install.sh            — всё: пакеты (sudo), настройки KDE и niri, и если ты уже в KDE — сразу оформление
#   ./install.sh --kde      — только KDE Plasma (пакеты, настройки, и если уже в KDE — сразу оформление)
#   ./install.sh --niri     — только niri (пакеты и настройки)
#   ./install.sh --user     — только файлы и настройки, без пакетов и sudo (можно с --kde или --niri)
#   ./install.sh --plasma   — только применить оформление KDE (запускать внутри сеанса Plasma)
#   ./install.sh --xbox-dns — только Xbox DNS (выключить: ./install.sh --xbox-dns --off)
set -euo pipefail
cd "$(dirname "$0")"
chmod +x scripts/*.sh niri/bin/*

case "${1:-}" in
--plasma) exec bash scripts/plasma.sh ;;
--xbox-dns) shift; exec bash scripts/xbox-dns.sh "$@" ;;
esac

WANT_KDE=0
WANT_NIRI=0
USER_ONLY=0
for arg in "$@"; do
  case "$arg" in
  --kde)  WANT_KDE=1 ;;
  --niri) WANT_NIRI=1 ;;
  --user) USER_ONLY=1 ;;
  -h|--help)
    sed -n '2,8p' "$0" | sed 's/^# \?//'
    exit 0
    ;;
  *)
    echo "Неизвестный флаг: $arg" >&2
    echo "Справка: ./install.sh --help" >&2
    exit 1
    ;;
  esac
done

if [ "$WANT_KDE" -eq 1 ] && [ "$WANT_NIRI" -eq 0 ]; then
  TARGET="kde"
elif [ "$WANT_NIRI" -eq 1 ] && [ "$WANT_KDE" -eq 0 ]; then
  TARGET="niri"
else
  TARGET="all"
fi

if [ "$USER_ONLY" -eq 0 ]; then
  bash scripts/system.sh "$TARGET"
fi
bash scripts/user.sh "$TARGET"

if [ "$TARGET" = "niri" ]; then
  echo
  echo "Готово ♡ Оформление niri установлено — можно выбирать «Niri» на экране входа."
elif [ "${XDG_CURRENT_DESKTOP:-}" = "KDE" ]; then
  bash scripts/plasma.sh
  echo
  if [ "$TARGET" = "kde" ]; then
    echo "Готово ♡ Оформление KDE применено."
  else
    echo "Готово ♡ Перезагрузись: на экране входа можно выбрать «Plasma (Wayland)» или «Niri»."
  fi
else
  echo
  echo "Готово ♡ Перезагрузись, войди в «Plasma (Wayland)» и запусти:  ./install.sh --plasma"
  if [ "$TARGET" = "all" ]; then
    echo "(в niri всё уже настроено — можно сразу выбирать его на экране входа)"
  fi
fi
