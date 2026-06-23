#!/usr/bin/env bash
# analyze.sh — Salesforce Code Analyzer v5 (plugin @salesforce/plugin-code-analyzer).
# v4 (sf scanner) está retirado desde 2025. Aquí usamos 'sf code-analyzer run'.
set -euo pipefail
cd "$(dirname "$0")/.."

cfg() { python3 -c "import json;print(json.load(open('harness.config.json')).get('$1',''))"; }
cfg_an() { python3 -c "import json;print(json.load(open('harness.config.json')).get('analyzer',{}).get('$1',''))"; }
SRC="$(cfg sourcePath)"; SRC="${SRC:-force-app}"
RULESEL="$(cfg_an ruleSelector)"; RULESEL="${RULESEL:-Recommended}"
CONFIG="$(cfg_an configFile)"
SEV="$(cfg_an severityThreshold)"; SEV="${SEV:-3}"

# Comprobar plugin v5.
if ! sf plugins 2>/dev/null | grep -q "code-analyzer"; then
  echo "[analyze] Falta el plugin Code Analyzer v5. Instálalo:"
  echo "    sf plugins install code-analyzer"
  exit 1
fi

CFG_FLAG=""
[ -n "$CONFIG" ] && [ -f "$CONFIG" ] && CFG_FLAG="--config-file $CONFIG"

echo "== Code Analyzer v5 (workspace=$SRC, rules=$RULESEL) =="
# NOTA: el flag exacto para fallar por severidad puede variar entre versiones.
# Aquí ejecutamos, escribimos JSON y aplicamos el gate de severidad parseando.
# Verifica con 'sf code-analyzer run --help' si tu versión expone --severity-threshold.
set +e
sf code-analyzer run \
  --workspace "$SRC" \
  --rule-selector "$RULESEL" \
  $CFG_FLAG \
  --view detail \
  --output-file analyzer-results.json
RC=$?
set -e

if [ ! -f analyzer-results.json ]; then
  echo "[analyze] No se generó analyzer-results.json (rc=$RC)."; exit "${RC:-1}"
fi

echo "== Gate de severidad (<= $SEV falla) =="
python3 - analyzer-results.json "$SEV" << 'PY'
import json,sys
path,thr=sys.argv[1],int(sys.argv[2])
data=json.load(open(path))
viols=data.get("violations") or data.get("results") or []
# Cada violación trae una severidad numérica (1=Critical ... 5=Low en v5).
def sev(v):
    s=v.get("severity")
    if isinstance(s,dict): s=s.get("level") or s.get("value")
    try: return int(s)
    except Exception: return 99
bad=[v for v in viols if sev(v) <= thr]
if bad:
    print(f"  ✗ {len(bad)} violación(es) de severidad <= {thr}:")
    for v in bad[:25]:
        rule=v.get("rule") or v.get("ruleName") or "?"
        loc=(v.get("locations") or [{}])[0]
        f=loc.get("file") or v.get("file","?")
        ln=loc.get("startLine") or v.get("line","?")
        print(f"      [sev {sev(v)}] {rule}  {f}:{ln}")
    sys.exit(1)
print(f"  ✓ Sin violaciones de severidad <= {thr} ({len(viols)} totales)")
PY
