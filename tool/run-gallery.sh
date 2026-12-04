#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f ../flutter_diagram_editor/pubspec.yaml ]]; then
  echo 'Clone flutter_diagram_editor beside fdl_demo_app first (see README).' >&2
  exit 1
fi
flutter pub get
exec flutter run "$@"
