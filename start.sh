#!/usr/bin/env bash
# =============================================================================
# MonsGeek Keyboard Driver — Offline Launcher
# =============================================================================
# Startet einen lokalen HTTP-Server. Öffne dann einfach Chrome/Chromium und
# navigiere zu http://localhost:8847
#
# Die OS-Erkennung im JS-Bundle ist gepatcht (getPlatform → "win64"),
# sodass kein spezieller User-Agent nötig ist.
# =============================================================================

set -euo pipefail

PORT=8847
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$SCRIPT_DIR"

echo "📁 Verzeichnis: $SCRIPT_DIR"
echo "🌐 URL: http://localhost:${PORT}"
echo ""

# Prüfe ob Port frei ist
if lsof -i :"$PORT" &>/dev/null 2>&1 || ss -tlnp 2>/dev/null | grep -q ":${PORT} "; then
  echo "⚠️  Port $PORT ist bereits belegt — Server läuft vermutlich schon."
  echo "   Öffne http://localhost:${PORT} in Chrome/Chromium."
  exit 0
fi

echo "🚀 Starte HTTP-Server auf Port $PORT ..."
echo "   Öffne http://localhost:${PORT} in Chrome/Chromium."
echo "   Beenden mit Ctrl+C"
echo ""

npx --yes http-server . -p "$PORT" -c-1 --cors
