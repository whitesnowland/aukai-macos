#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/../.." && pwd)
PACKAGE_DIR="$SCRIPT_DIR/AukaiApp"
DIST_DIR="$REPO_ROOT/dist"
APP_BUNDLE="$DIST_DIR/Aukai.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RUNTIME_DIR="$CONTENTS_DIR/Resources/runtime"

printf 'Compilando AukaiApp (release)...\n'
swift build --package-path "$PACKAGE_DIR" -c release

BIN_DIR=$(swift build --package-path "$PACKAGE_DIR" -c release --show-bin-path)
EXECUTABLE_SRC="$BIN_DIR/AukaiApp"

if [ ! -x "$EXECUTABLE_SRC" ]; then
  printf 'Erro: binario compilado nao encontrado em %s\n' "$EXECUTABLE_SRC" >&2
  exit 1
fi

printf 'Empacotando bundle standalone em %s...\n' "$APP_BUNDLE"
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RUNTIME_DIR/core/scripts" "$RUNTIME_DIR/runtime"

cp "$EXECUTABLE_SRC" "$MACOS_DIR/Aukai"
chmod 755 "$MACOS_DIR/Aukai"

cat > "$CONTENTS_DIR/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>pt_BR</string>
  <key>CFBundleExecutable</key>
  <string>Aukai</string>
  <key>CFBundleIdentifier</key>
  <string>com.aukai.app</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>Aukai</string>
  <key>CFBundleDisplayName</key>
  <string>Aukai</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
EOF

# Embute todos os artefatos de container para funcionamento standalone (BR-05)
cp "$REPO_ROOT/runtime/.dockerignore" "$RUNTIME_DIR/.dockerignore"
cp "$REPO_ROOT/runtime/Dockerfile" "$RUNTIME_DIR/runtime/Dockerfile"
cp "$REPO_ROOT/runtime/.dockerignore" "$RUNTIME_DIR/runtime/.dockerignore"
cp "$REPO_ROOT/runtime/docker-compose.yml" "$RUNTIME_DIR/runtime/docker-compose.yml"
cp "$REPO_ROOT/runtime/docker-compose.tailscale.yml" "$RUNTIME_DIR/runtime/docker-compose.tailscale.yml"
cp -R "$REPO_ROOT/runtime/skills" "$RUNTIME_DIR/runtime/skills"
cp "$REPO_ROOT/runtime/entrypoint.sh" "$RUNTIME_DIR/runtime/entrypoint.sh"
cp -R "$REPO_ROOT/core/assistant" "$RUNTIME_DIR/core/assistant"
cp "$REPO_ROOT/core/scripts/init-assistant.sh" "$RUNTIME_DIR/core/scripts/init-assistant.sh"
chmod 755 "$RUNTIME_DIR/core/scripts/init-assistant.sh" "$RUNTIME_DIR/runtime/entrypoint.sh"

printf 'Bundle standalone criado com sucesso: %s\n' "$APP_BUNDLE"
printf 'Para abrir: open "%s"\n' "$APP_BUNDLE"
