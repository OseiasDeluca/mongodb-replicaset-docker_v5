#!/usr/bin/env bash
set -eu
find "$(cd "$(dirname "$0")/.." && pwd)/scripts" -name '*.sh' -exec sed -i 's/\r$//' {} +
echo "LF OK em scripts/*.sh"
