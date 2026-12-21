#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
printf '\nAPK: %s\n' "$PWD/build/app/outputs/flutter-apk/app-release.apk"
