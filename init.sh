#!/usr/bin/env bash
# init.sh — verifica entorno e invariantes del harness. Aborta si algo falla.
set -euo pipefail
cd "$(dirname "$0")"

fail() { echo "  ✗ $1"; FAILED=1; }
ok()   { echo "  ✓ $1"; }
FAILED=0

cfg() { # cfg <jq-path-sin-punto-inicial>
  python3 -c "import json,sys; print(json.load(open('harness.config.json')).get('$1',''))" 2>/dev/null
}

echo "== Harness init =="

echo "[1] Salesforce CLI"
if command -v sf >/dev/null 2>&1; then ok "sf encontrado ($(sf --version 2>/dev/null | head -1))"
else fail "sf (Salesforce CLI v2) no está en el PATH"; fi

echo "[2] Config del harness"
[ -f harness.config.json ] && ok "harness.config.json" || fail "falta harness.config.json"
ORG_MODEL="$(cfg orgModel)"; TARGET="$(cfg targetOrgAlias)"; DEVHUB="$(cfg devHubAlias)"
echo "    orgModel=$ORG_MODEL  target=$TARGET  devHub=$DEVHUB"

echo "[3] Autenticación a la org"
if [ "$ORG_MODEL" = "scratch" ]; then
  if sf org display --target-org "$DEVHUB" >/dev/null 2>&1; then ok "DevHub '$DEVHUB' autenticado"
  else fail "DevHub '$DEVHUB' no autenticado (sf org login web --set-default-dev-hub -a $DEVHUB)"; fi
fi
if sf org display --target-org "$TARGET" >/dev/null 2>&1; then ok "org objetivo '$TARGET' accesible"
else echo "  · org objetivo '$TARGET' no existe aún (créala con ./scripts/org-setup.sh)"; fi

echo "[4] Archivos del harness"
for f in CLAUDE.md AGENTS.md CHECKPOINTS.md feature_list.json \
         progress/current.md progress/history.md .claude/settings.json \
         scripts/check-single-feature.py; do
  [ -f "$f" ] && ok "$f" || fail "falta $f"
done
[ -d .claude/agents ] && ok ".claude/agents/" || fail "falta .claude/agents/"

echo "[5] feature_list.json válido y ≤1 in_progress"
if python3 - << 'PY'
import json,sys
try: data=json.load(open("feature_list.json"))
except Exception as e: print("   JSON inválido:",e); sys.exit(1)
if not isinstance(data,list): print("   no es un array"); sys.exit(1)
n=sum(1 for f in data if isinstance(f,dict) and f.get("status")=="in_progress")
if n>1: print(f"   {n} features in_progress (máx 1)"); sys.exit(1)
print(f"   OK: {len(data)} features, {n} in_progress")
PY
then ok "feature_list.json"; else fail "feature_list.json"; fi

echo "[6] Proyecto SFDX (informativo)"
[ -f sfdx-project.json ] && ok "sfdx-project.json" || echo "  · sin sfdx-project.json (greenfield; lo creará architect)"
[ -d force-app ] && ok "force-app/" || echo "  · sin force-app/ todavía"

echo "================"
if [ "$FAILED" = "1" ]; then echo "init: FALLOS detectados. Corrige antes de operar."; exit 1
else echo "init: OK."; fi
