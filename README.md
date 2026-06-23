# Harness de ingeniería — Salesforce (Claude Code)

Estructura con estado en disco para que varios agentes de IA trabajen de forma
autónoma, verificable y sin perder contexto entre sesiones.

- **Mapa del harness, roles y reglas:** [`AGENTS.md`](AGENTS.md)
- **Rol del líder + schema de `feature_list.json`:** [`CLAUDE.md`](CLAUDE.md)
- **Criterios de "done":** [`CHECKPOINTS.md`](CHECKPOINTS.md)
- **Cómo verificar (comandos `sf` reales):** [`docs/verification.md`](docs/verification.md)

## Arranque

```bash
# 1. configurar
$EDITOR harness.config.json      # project, devHubAlias, targetOrgAlias, orgModel

# 2. permisos de ejecución (por si acaso)
chmod +x init.sh scripts/*.sh scripts/*.py

# 3. verificar entorno e invariantes
./init.sh

# 4. crear/abrir la org
./scripts/org-setup.sh
```

`orgModel`: `scratch` (DevHub + org efímera) o `sandbox` (org persistente).
Entrega por source deploy. Implementers en serie. Gate de cobertura 85% por clase.
