#!/usr/bin/env bash
# org-setup.sh — crea/abre la org según orgModel.
set -euo pipefail
cd "$(dirname "$0")/.."

cfg() { python3 -c "import json;print(json.load(open('harness.config.json')).get('$1',''))"; }
ORG_MODEL="$(cfg orgModel)"
TARGET="$(cfg targetOrgAlias)"
DEVHUB="$(cfg devHubAlias)"
DEFFILE="$(cfg scratchDefFile)"
DAYS="$(cfg scratchDurationDays)"; DAYS="${DAYS:-7}"

case "$ORG_MODEL" in
  scratch)
    echo "[org-setup] scratch org '$TARGET' desde DevHub '$DEVHUB'"
    if sf org display --target-org "$TARGET" >/dev/null 2>&1; then
      echo "  ya existe; la abro."
    else
      sf org create scratch --definition-file "$DEFFILE" \
        --alias "$TARGET" --target-dev-hub "$DEVHUB" \
        --duration-days "$DAYS" --set-default
    fi
    sf org open --target-org "$TARGET"
    ;;
  sandbox)
    echo "[org-setup] sandbox/org persistente '$TARGET'"
    if sf org display --target-org "$TARGET" >/dev/null 2>&1; then
      sf org open --target-org "$TARGET"
    else
      echo "  '$TARGET' no autenticada. Inicia sesión:"
      echo "    sf org login web --alias $TARGET"
      exit 1
    fi
    ;;
  *)
    echo "[org-setup] orgModel desconocido: '$ORG_MODEL' (usa scratch | sandbox)"; exit 1;;
esac
