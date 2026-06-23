#!/usr/bin/env bash
# validate.sh — gate completo: analyze + test + deploy validate (NO despliega).
set -euo pipefail
cd "$(dirname "$0")/.."

cfg() { python3 -c "import json;print(json.load(open('harness.config.json')).get('$1',''))"; }
TARGET="$(cfg targetOrgAlias)"
SRC="$(cfg sourcePath)"; SRC="${SRC:-force-app}"

echo "######## 1/3 ANALYZE ########"
./scripts/analyze.sh

echo "######## 2/3 TEST ########"
./scripts/test.sh

echo "######## 3/3 DEPLOY VALIDATE (dry-run) ########"
# 'validate' valida contra la org sin desplegar de verdad.
sf project deploy validate \
  --source-dir "$SRC" \
  --target-org "$TARGET" \
  --test-level RunLocalTests \
  --wait 60

echo "✓ validate completo: analyze + test + deploy validate en verde."
