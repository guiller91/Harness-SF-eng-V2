#!/usr/bin/env bash
# test.sh — Apex tests con cobertura + Jest de LWC (si hay).
# Gate de cobertura: >=85% POR CLASE (ver harness.config.json -> coverageGate).
set -euo pipefail
cd "$(dirname "$0")/.."

cfg() { python3 -c "import json;print(json.load(open('harness.config.json')).get('$1',''))"; }
TARGET="$(cfg targetOrgAlias)"
GATE="$(cfg coverageGate)"; GATE="${GATE:-85}"

echo "== Apex tests (org: $TARGET, gate ${GATE}% por clase) =="
sf apex run test \
  --target-org "$TARGET" \
  --code-coverage \
  --result-format human \
  --output-dir test-results \
  --test-level RunLocalTests \
  --wait 30

# Gate por clase a partir del JSON de cobertura.
COV_JSON="$(ls -t test-results/*coverage*.json 2>/dev/null | head -1 || true)"
if [ -n "$COV_JSON" ]; then
  echo "== Gate de cobertura por clase =="
  python3 - "$COV_JSON" "$GATE" << 'PY'
import json,sys
path,gate=sys.argv[1],float(sys.argv[2])
data=json.load(open(path))
rows=data if isinstance(data,list) else data.get("coverage",data)
under=[]
for c in rows:
    name=c.get("name") or c.get("ApexClassOrTrigger",{}).get("Name","?")
    pct=c.get("coveredPercent")
    if pct is None and c.get("totalLines"):
        pct=100.0*c.get("coveredLines",0)/c["totalLines"]
    if pct is not None and pct < gate:
        under.append((name,round(pct,1)))
if under:
    print("  ✗ Clases por debajo del gate:")
    for n,p in under: print(f"      {n}: {p}%")
    sys.exit(1)
print(f"  ✓ Todas las clases >= {gate}%")
PY
else
  echo "  · No se encontró JSON de cobertura para validar el gate. VERIFICAR formato de salida de 'sf apex run test'."
fi

# Jest de LWC (si el proyecto lo tiene configurado).
if [ -f package.json ] && grep -q "test:unit\|@salesforce/sfdx-lwc-jest" package.json 2>/dev/null; then
  echo "== Jest (LWC) =="
  npm run test:unit
else
  echo "· Sin Jest configurado (sin LWC o sin sfdx-lwc-jest). Omitido."
fi
