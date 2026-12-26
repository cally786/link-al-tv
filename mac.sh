#!/bin/bash
# Instala Link al TV en Mac, solo para este usuario (no pide contraseña)
main() {
set -euo pipefail
SITE="${LINKTV_SITIO:-https://cally786.github.io/link-al-tv}"; DIR="$HOME/Library/Application Support/LinkAlTV"; BIN="$DIR/bin"; APP="$HOME/Applications/Link al TV.app"
[ "$(uname)" = Darwin ] || { echo "Este instalador es para Mac."; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT; mkdir -p "$BIN" "$HOME/Applications"
case "$(uname -m)" in arm64) ARCH=arm64;; *) ARCH=x64;; esac
pkill -f "$DIR/server.js" 2>/dev/null || true
echo "1 de 4  Descargando Link al TV..."; curl -fsSL "$SITE/link-al-tv.zip" -o "$TMP/app.zip"; unzip -qo "$TMP/app.zip" -d "$DIR"
if [ ! -x "$BIN/node" ]; then echo "2 de 4  Descargando Node.js..."
  BASE=https://nodejs.org/dist/latest-v24.x; LINE="$(curl -fsSL "$BASE/SHASUMS256.txt" | grep -E "node-v[0-9.]+-darwin-$ARCH\.tar\.gz$" | head -1)"; FILE="${LINE##* }"
  curl -fsSL "$BASE/$FILE" -o "$TMP/$FILE"; (cd "$TMP" && echo "$LINE" | shasum -a 256 -c - >/dev/null) || { echo "La descarga de Node.js llegó dañada. Intenta otra vez."; exit 1; }
  mkdir -p "$DIR/node"; tar xzf "$TMP/$FILE" -C "$DIR/node" --strip-components 1; ln -sf "$DIR/node/bin/node" "$BIN/node"; fi
echo "3 de 4  Descargando las herramientas de video (puede tardar unos minutos)..."
export PATH="$DIR/node/bin:$BIN:$PATH" PUPPETEER_SKIP_DOWNLOAD=1
(cd "$DIR" && npm install --omit=dev --no-audit --no-fund --loglevel=error)
cp "$DIR/node_modules/ffmpeg-static/ffmpeg" "$BIN/ffmpeg"; curl -fsSL https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o "$BIN/yt-dlp"; chmod +x "$BIN/ffmpeg" "$BIN/yt-dlp"
echo "4 de 4  Creando la app..."
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$TMP/i.iconset"
for s in 16 32 128 256 512; do sips -z $s $s "$DIR/icono-512.png" --out "$TMP/i.iconset/icon_${s}x${s}.png" >/dev/null; done; iconutil -c icns "$TMP/i.iconset" -o "$APP/Contents/Resources/icono.icns" || true
cat > "$APP/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>CFBundleName</key><string>Link al TV</string><key>CFBundleIdentifier</key><string>local.linkaltv</string><key>CFBundleExecutable</key><string>prender</string><key>CFBundleIconFile</key><string>icono</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/><key>NSLocalNetworkUsageDescription</key><string>Para encontrar tu televisor y tu celular en el Wi-Fi.</string></dict></plist>
P
cat > "$APP/Contents/MacOS/prender" <<'R'
#!/bin/bash
DIR="$HOME/Library/Application Support/LinkAlTV"; vivo() { curl -fs -m 1 http://127.0.0.1:8099/hola | grep -q link-al-tv; }
if ! vivo; then cd "$DIR"; nohup caffeinate -i "$DIR/bin/node" "$DIR/server.js" > server.log 2>&1 & for i in $(seq 40); do vivo && break; sleep 0.25; done; fi
open http://localhost:8099/
R
chmod +x "$APP/Contents/MacOS/prender"; ln -sfn "$APP" "$HOME/Desktop/Link al TV" 2>/dev/null || true
echo "Listo. Si el Mac pregunta por la red local, toca Permitir."; open "$APP"
}
main "$@"
