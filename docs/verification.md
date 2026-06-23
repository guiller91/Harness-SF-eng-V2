# Verificación — cómo demostrar que algo funciona

> Regla madre: **nunca asumas que funciona.** Ejecuta el comando real, adjunta el
> output completo (sin truncar) en `progress/history.md`. Si no lo ejecutaste, no
> está verificado.

## Comandos reales

### Crear / abrir la org
```bash
./scripts/org-setup.sh            # ramifica segun orgModel (scratch | sandbox)
```

### Tests + cobertura
```bash
./scripts/test.sh
# por dentro:
#   sf apex run test --code-coverage --result-format human --wait 30 --target-org <alias>
#   (+ npm run test:unit  para Jest de LWC, si hay LWC)
```

### Análisis estático (Code Analyzer v5)
```bash
./scripts/analyze.sh
# por dentro:
#   sf code-analyzer run --workspace force-app --rule-selector Recommended \
#       --view detail --output-file analyzer-results.json
```

### Validación de deploy (no despliega de verdad)
```bash
./scripts/validate.sh             # analyze + test + deploy validate
# deploy validate por dentro:
#   sf project deploy validate --source-dir force-app --test-level RunLocalTests \
#       --target-org <alias>
```

### Deploy real (solo paso final, con OK)
```bash
./scripts/deploy.sh
```

## Qué adjuntar como evidencia de una feature

1. Output completo de `analyze.sh` (o el resumen de violaciones = 0 sobre umbral).
2. Output de `test.sh` con la **tabla de cobertura por clase** (debe verse el ≥85%).
3. Output de `validate.sh` con el `deploy validate` en **Succeeded**.
4. Para LWC: salida de Jest.

## Cosas a VERIFICAR contra la org/CLI (no inventar)

- API version a fijar (de la org o `sfdx-project.json`).
- Escala/flag exacta de severidad de `sf code-analyzer run` (`--help`).
- Patrón CRUD/FLS vigente (`WITH USER_MODE` vs `stripInaccessible`).
- Límites de scratch orgs activas del DevHub si se abusara del fan-out.
