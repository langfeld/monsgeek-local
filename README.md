# MonsGeek Keyboard Driver — Offline

Lokale Offline-Kopie der [MonsGeek Web-App](https://app.monsgeek.com/) zur Konfiguration von MonsGeek-Tastaturen unter Linux (und anderen Betriebssystemen) — ohne die offizielle Electron-App installieren zu müssen.

Die Original-App prüft den User-Agent und blendet unter Linux einige Features aus (z.B. Light Music, LED Screen Color). Das JS-Bundle wurde gepatcht, sodass die OS-Erkennung (`getPlatform`, `isBelowWin10`) immer „Windows 10+ 64-bit" zurückgibt — somit sind alle Features freigeschaltet, ohne dass ein spezieller User-Agent oder Browser-Flags nötig sind.

## Voraussetzungen

- **Google Chrome** oder **Chromium** (für [WebHID](https://developer.chrome.com/docs/capabilities/hid)-Support — Firefox/Safari unterstützen WebHID nicht)
- **Node.js** (für den lokalen HTTP-Server via `npx`)

## Starten

```bash
./start.sh
```

Dann http://localhost:8847 in Chrome/Chromium öffnen.

### Manuell starten

```bash
npx http-server . -p 8847 -c-1 --cors
```

Dann http://localhost:8847 in Chrome/Chromium öffnen.

## Linux: udev-Regel für HID-Zugriff

Unter Linux braucht Chrome Leserechte auf die HID-Geräte (`/dev/hidraw*`). Ohne passende udev-Regel schlägt `device.open()` mit `NotAllowedError` fehl.

### Einrichten

Erstelle die Datei `/etc/udev/rules.d/99-monsgeek.rules`:

```bash
sudo tee /etc/udev/rules.d/99-monsgeek.rules << 'EOF'
# MonsGeek Keyboard — WebHID Zugriff
# VID 0x3151 / PID 0x5030 = MonsGeek Keyboard (z.B. M1, M5 etc.)
KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="5030", TAG+="uaccess"
SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="5030", TAG+="uaccess"
EOF
```

Dann Regeln neu laden:

```bash
sudo udevadm control --reload-rules && sudo udevadm trigger
```

> **Wichtig:** Nach dem Anlegen der Regel muss die Tastatur **einmal ab- und wieder eingesteckt** werden (oder der Rechner neu gestartet), damit die neuen Berechtigungen greifen.

### Falls `TAG+="uaccess"` nicht reicht

Auf manchen Systemen (z.B. ohne `systemd-logind` oder bei bestimmten Display-Managern) funktioniert `uaccess` nicht zuverlässig. In dem Fall `MODE="0666"` verwenden:

```bash
sudo tee /etc/udev/rules.d/99-monsgeek.rules << 'EOF'
KERNEL=="hidraw*", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="5030", MODE="0666"
SUBSYSTEM=="usb", ATTRS{idVendor}=="3151", ATTRS{idProduct}=="5030", MODE="0666"
EOF
sudo udevadm control --reload-rules && sudo udevadm trigger
```

### Eigene VID/PID herausfinden

Falls du ein anderes MonsGeek-Modell hast, findest du die VID/PID so:

```bash
lsusb | grep -i monsgeek
# Beispiel-Ausgabe: Bus 003 Device 012: ID 3151:5030 MonsGeek Keyboard
```

Ersetze `3151` und `5030` in der udev-Regel durch deine Werte.

## Was wurde gepatcht?

Im JS-Bundle (`index.41c0e9f5.js`) wurden zwei Funktionen geändert:

| Funktion | Original | Gepatcht |
|---|---|---|
| `SystemUtils.getPlatform()` | Parst `navigator.userAgent` → gibt OS zurück | Gibt immer `"win64"` zurück |
| `SystemUtils.isBelowWin10()` | Prüft Windows-Version im UA | Gibt immer `false` zurück |

## Hinweise

- Die App kommuniziert über **WebHID** direkt mit der Tastatur — das geht nur über Chrome/Chromium
- Einige Features (Firmware-Updates, Cloud-Configs) benötigen weiterhin Internet
- Die Quelle ist die öffentlich zugängliche Web-App unter https://app.monsgeek.com/
- Dieses Repo dient dem persönlichen Offline-Gebrauch — alle Rechte an der App liegen bei MonsGeek/Rongyuan
