#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
find lib/core lib/features -name '*.dart' -exec awk '
  /^(import|export) / {
    line=$0
    if (FILENAME ~ /^lib\/core\// && line ~ /features\//) bad=1
    if (FILENAME ~ /\/screens\.dart$/ && line ~ /(repository|api_client|store)\.dart|package:(http|shared_preferences|flutter_secure_storage|image_picker|path_provider)\//) bad=1
    if (FILENAME ~ /\/notifier\.dart$/ && line ~ /api_client\.dart|store\.dart|screens\.dart|package:http\//) bad=1
    if (FILENAME ~ /\/repository\.dart$/ && line ~ /(notifier|screens)\.dart|package:flutter\/material/) bad=1
    if (FILENAME ~ /\/model\.dart$/ && line ~ /(screens|notifier|repository|api_client|store)\.dart|package:flutter\//) bad=1
    if (bad) { print FILENAME ":" FNR ": " line; exit 1 }
  }
' {} +
