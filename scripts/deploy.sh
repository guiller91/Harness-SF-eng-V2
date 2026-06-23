#!/usr/bin/env bash
# deploy.sh — deploy REAL. Solo paso final, tras validate en verde y OK humano.
set -euo pipefail
cd "$(dirname "$0")/.."

cfg() { python3 -c "import json;print(json.load(open('harness.config.json')).get('$1',''))"; }
TARGET="$(cfg targetOrgAlias)"
SRC="$(cfg sourcePath)"; SRC="${SRC:-force-app}"

echo "[deploy] Desplegando $SRC -> '$TARGET'"
read -r -p "Esto MODIFICA la org '$TARGET'. ¿Continuar? (yes/no) " ans
[ "$ans" = "yes" ] || { echo "Cancelado."; exit 1; }

sf project deploy start \
  --source-dir "$SRC" \
  --target-org "$TARGET" \
  --test-level RunLocalTests \
  --wait 60
