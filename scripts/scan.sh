#!/bin/bash
T=$(realpath "${1:?path}"); N=$(basename "$T"); L=~/hunt/logs
mkdir -p "$L"
echo "[*] slither"; (cd "$T" && slither . --checklist --json "$L/$N-slither.json" > "$L/$N-slither.txt" 2>&1) || true
echo "[*] solhint"; (cd "$T" && solhint 'src/**/*.sol' > "$L/$N-solhint.txt" 2>&1) || true
echo "✓ scan -> $L/$N-*"
