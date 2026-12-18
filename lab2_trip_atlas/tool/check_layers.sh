#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
bad=$({ grep -rl 'package:http' lib | grep -vE '/core/api/|_repository\.dart$' || true
        grep -rl 'package:flutter/material' lib | grep -E '/core/api/|_(model|repository)\.dart$' || true; })
if [ -n "$bad" ]; then echo "$bad"; exit 1; fi
