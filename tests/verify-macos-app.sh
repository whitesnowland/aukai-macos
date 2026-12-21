#!/usr/bin/env sh
set -eu

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH='' cd -- "$SCRIPT_DIR/.." && pwd)
PACKAGE_DIR="$REPO_ROOT/clients/macos/AukaiApp"
BUILD_SCRIPT="$REPO_ROOT/clients/macos/build-macos-app.sh"
APP_BUNDLE="$REPO_ROOT/dist/Aukai.app"
RUNTIME_DIR="$APP_BUNDLE/Contents/Resources/runtime"

PASS_COUNT=0
FAIL_COUNT=0

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf 'PASS: %s\n' "$1"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf 'FAIL: %s\n' "$1" >&2
}

assert_file() {
  if [ -f "$1" ]; then
    pass "$2"
  else
    fail "$2 (ausente: $1)"
  fi
}

assert_exec() {
  if [ -x "$1" ]; then
    pass "$2"
  else
    fail "$2 (nao executavel: $1)"
  fi
}

test_build_script_and_unit_tests() {
  assert_exec "$BUILD_SCRIPT" "clients/macos/build-macos-app.sh possui permissao de execucao"

  if sh -n "$BUILD_SCRIPT"; then
    pass "clients/macos/build-macos-app.sh valido sintaticamente (sh -n)"
  else
    fail "clients/macos/build-macos-app.sh contem erro de sintaxe"
  fi

  dev_dir=$(xcode-select -p 2>/dev/null || true)
  testing_plugins="$dev_dir/usr/lib/swift/host/plugins/testing"
  if [ -d "$testing_plugins" ]; then
    test_ok=0
    swift test --package-path "$PACKAGE_DIR" -Xswiftc -plugin-path -Xswiftc "$testing_plugins" && test_ok=1
  else
    test_ok=0
    swift test --package-path "$PACKAGE_DIR" && test_ok=1
  fi

  if [ "$test_ok" -eq 1 ]; then
    pass "swift test (AukaiCoreTests) passou integralmente"
  else
    fail "swift test (AukaiCoreTests) falhou"
  fi
}

test_standalone_bundle() {
  if "$BUILD_SCRIPT"; then
    pass "build standalone dist/Aukai.app concluido com sucesso"
  else
    fail "build standalone dist/Aukai.app falhou"
    return 0
  fi

  assert_exec "$APP_BUNDLE/Contents/MacOS/Aukai" "binario nativo Contents/MacOS/Aukai executavel"
  assert_file "$APP_BUNDLE/Contents/Info.plist" "Contents/Info.plist presente"

  if plutil -lint "$APP_BUNDLE/Contents/Info.plist" >/dev/null 2>&1; then
    pass "Contents/Info.plist valido (plutil -lint)"
  else
    fail "Contents/Info.plist invalido"
  fi

  # Valida todos os artefatos de runtime standalone (BR-05)
  assert_file "$RUNTIME_DIR/.dockerignore" "contexto .dockerignore embutido no bundle"
  assert_file "$RUNTIME_DIR/runtime/Dockerfile" "runtime/Dockerfile embutido no bundle"
  assert_file "$RUNTIME_DIR/runtime/.dockerignore" "runtime/.dockerignore embutido no bundle"
  assert_file "$RUNTIME_DIR/runtime/docker-compose.yml" "runtime/docker-compose.yml embutido no bundle"
  assert_file "$RUNTIME_DIR/runtime/docker-compose.tailscale.yml" "runtime/docker-compose.tailscale.yml embutido no bundle"
  assert_file "$RUNTIME_DIR/runtime/skills/tailscale-setup/SKILL.md" "runtime/skills/tailscale-setup/SKILL.md embutido no bundle"
  assert_file "$RUNTIME_DIR/core/assistant/AGENTS.md" "core/assistant/AGENTS.md embutido no bundle"
  assert_file "$RUNTIME_DIR/core/assistant/soul.md" "core/assistant/soul.md embutido no bundle"
  assert_file "$RUNTIME_DIR/core/assistant/memory.md" "core/assistant/memory.md embutido no bundle"
  assert_exec "$RUNTIME_DIR/core/scripts/init-assistant.sh" "core/scripts/init-assistant.sh executavel no bundle"
  assert_exec "$RUNTIME_DIR/runtime/entrypoint.sh" "runtime/entrypoint.sh executavel no bundle"
}

main() {
  test_build_script_and_unit_tests
  test_standalone_bundle

  printf '\nResultado: %d passou, %d falhou.\n' "$PASS_COUNT" "$FAIL_COUNT"
  if [ "$FAIL_COUNT" -ne 0 ]; then
    exit 1
  fi
}

main "$@"
