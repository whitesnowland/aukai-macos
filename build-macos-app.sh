#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT="$SCRIPT_DIR"
WORKSPACE_ROOT=$(CDPATH='' cd -- "$REPO_ROOT/.." && pwd)
RUNTIME_SRC="${AUKAI_RUNTIME_DIR:-$WORKSPACE_ROOT/aukai-runtime}"
CORE_SRC="${AUKAI_CORE_DIR:-$WORKSPACE_ROOT/aukai-core}"
PACKAGE_DIR="$REPO_ROOT/AukaiApp"
DIST_DIR="$REPO_ROOT/dist"
APP_BUNDLE="$DIST_DIR/Aukai.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RUNTIME_DIR="$CONTENTS_DIR/Resources/runtime"

if [ ! -d "$RUNTIME_SRC" ]; then
  printf 'Erro: repositorio aukai-runtime nao encontrado em %s (defina AUKAI_RUNTIME_DIR)\n' "$RUNTIME_SRC" >&2
  exit 1
fi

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
cp "$RUNTIME_SRC/.dockerignore" "$RUNTIME_DIR/.dockerignore"
cp "$RUNTIME_SRC/Dockerfile" "$RUNTIME_DIR/runtime/Dockerfile"
cp "$RUNTIME_SRC/.dockerignore" "$RUNTIME_DIR/runtime/.dockerignore"
cp "$RUNTIME_SRC/docker-compose.yml" "$RUNTIME_DIR/runtime/docker-compose.yml"
cp "$RUNTIME_SRC/docker-compose.tailscale.yml" "$RUNTIME_DIR/runtime/docker-compose.tailscale.yml"
cp -R "$RUNTIME_SRC/skills" "$RUNTIME_DIR/runtime/skills"
cp "$RUNTIME_SRC/entrypoint.sh" "$RUNTIME_DIR/runtime/entrypoint.sh"
if [ -d "$CORE_SRC/assistant" ]; then
  cp -R "$CORE_SRC/assistant" "$RUNTIME_DIR/core/assistant"
fi
if [ -f "$CORE_SRC/scripts/init-assistant.sh" ]; then
  cp "$CORE_SRC/scripts/init-assistant.sh" "$RUNTIME_DIR/core/scripts/init-assistant.sh"
  chmod 755 "$RUNTIME_DIR/core/scripts/init-assistant.sh"
fi
chmod 755 "$RUNTIME_DIR/runtime/entrypoint.sh"

printf 'Bundle standalone criado com sucesso: %s\n' "$APP_BUNDLE"
printf 'Para abrir: open "%s"\n' "$APP_BUNDLE"
