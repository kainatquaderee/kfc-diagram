#!/usr/bin/env bash
#
# Install the KFC Diagram (.kfc) MIME type and desktop association.
#
# Usage:
#   ./install-kfc-mime.sh                      # per-user install (NO root needed)
#   ./install-kfc-mime.sh --system             # system-wide install (needs root)
#   ./install-kfc-mime.sh --exec "/path/to/kfc-diagram %U"
#
# The --exec value is the command the file manager runs to open a .kfc file.
# If omitted, an existing kfc-diagram/drawio launcher is reused, else a sensible
# default is used. Safe to run repeatedly (idempotent).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MIME_ID="application/x-kfc"
DESKTOP_ID="kfc-diagram.desktop"

SYSTEM=0
EXEC=""
ICON="kfc-diagram"
while [ $# -gt 0 ]; do
  case "$1" in
    --system) SYSTEM=1 ;;
    --exec)   shift; EXEC="${1:-}" ;;
    --icon)   shift; ICON="${1:-kfc-diagram}" ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

if [ "$SYSTEM" -eq 1 ]; then
  [ "$(id -u)" -eq 0 ] || { echo "error: --system requires root" >&2; exit 1; }
  DATA_DIR="/usr/share"
else
  DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
fi
MIME_DIR="$DATA_DIR/mime"
APP_DIR="$DATA_DIR/applications"

# Resolve the launcher command if not supplied.
if [ -z "$EXEC" ]; then
  if [ -f "$APP_DIR/$DESKTOP_ID" ]; then
    EXEC="$(grep -m1 '^Exec=' "$APP_DIR/$DESKTOP_ID" | cut -d= -f2-)"
  elif [ -f "$DATA_DIR/applications/drawio.desktop" ]; then
    EXEC="$(grep -m1 '^Exec=' "$DATA_DIR/applications/drawio.desktop" | cut -d= -f2-)"
  else
    EXEC="kfcdiagram %U"
  fi
fi

echo "==> Installing MIME type '$MIME_ID' into $MIME_DIR"
mkdir -p "$MIME_DIR/packages"
install -m 0644 "$SCRIPT_DIR/kfc-mime.xml" "$MIME_DIR/packages/application-x-kfc.xml"
if command -v update-mime-database >/dev/null 2>&1; then
  update-mime-database "$MIME_DIR"
fi

echo "==> Installing desktop entry '$DESKTOP_ID' into $APP_DIR (Exec=$EXEC)"
mkdir -p "$APP_DIR"
sed -e "s|@EXEC@|$EXEC|g" -e "s|@ICON@|$ICON|g" \
    "$SCRIPT_DIR/kfc-diagram.desktop.in" > "$APP_DIR/$DESKTOP_ID"
chmod 0644 "$APP_DIR/$DESKTOP_ID"

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APP_DIR" || true
fi

echo "==> Setting default app for $MIME_ID -> $DESKTOP_ID"
if command -v xdg-mime >/dev/null 2>&1; then
  xdg-mime default "$DESKTOP_ID" "$MIME_ID"
fi

echo "==> Refreshing KDE service cache"
if command -v kbuildsycoca6 >/dev/null 2>&1; then
  kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
elif command -v kbuildsycoca5 >/dev/null 2>&1; then
  kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
fi

echo "==> Done. Verify with:"
echo "    xdg-mime query default $MIME_ID"
echo "    xdg-mime query filetype sample.kfc"
