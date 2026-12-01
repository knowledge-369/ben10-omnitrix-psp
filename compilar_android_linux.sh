#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v godot >/dev/null 2>&1; then
  echo 'ERRO: Instale o Godot 4.7.2 e configure o comando godot.'
  exit 1
fi

echo 'Importando modelos e animacoes 3D...'
godot --headless --editor --path . --import --quit

echo 'Testando controles, ondas e transformacoes...'
godot --headless --path . --script res://tests/test_game.gd

if [[ -z "${ANDROID_SDK_ROOT:-}${ANDROID_HOME:-}" ]]; then
  echo 'AVISO: Configure Android SDK e OpenJDK 17 no Editor > Configuracoes > Exportar > Android.'
  echo 'Sem o SDK, voce pode executar o projeto no Godot, mas ainda nao exportar o APK.'
  exit 2
fi

mkdir -p build
echo 'Gerando APK Android...'
godot --headless --path . --export-debug Android build/Ben10_Omnitrix_Arena_Android.apk
echo 'APK criado: build/Ben10_Omnitrix_Arena_Android.apk'

