# AGENTS.md — Mapa del harness

Harness de ingeniería para proyectos **Salesforce** sobre **Claude Code**.
Varios agentes especializados trabajan de forma autónoma, verificable y sin
perder contexto entre sesiones, comunicándose **solo vía archivos en disco**.

## Principios de oro

1. **El estado vive en disco.** `feature_list.json` + `progress/` son la única
   fuente de verdad. Nada de coordinación "en la cabeza".
2. **Un líder, una voz.** Solo el líder habla con el humano y escribe
   `feature_list.json`. El humano nunca toca el JSON a mano.
3. **Verja de aprobación.** Ninguna feature entra al JSON sin OK humano del borrador.
4. **El líder no escribe código de producto.** Planifica, delega, verifica.
5. **Una feature `in_progress` a la vez** (forzado por hook).
6. **Implementers en serie.** Paralelismo solo para trabajo de solo lectura.
7. **Nunca asumas que algo funciona.** Comandos reales, output completo adjunto.
8. **Los subagentes no lanzan subagentes.** Fan-out solo el líder (~10 máx).
9. **No inventes APIs ni límites.** Si dudas de un comando o un límite, márcalo
   como verificación a ejecutar contra la org, no lo inventes.

## Roles

| Agente | Escribe código | Responsabilidad |
|---|:---:|---|
| `leader` | ❌ | Orquesta, escribe `feature_list.json`, gestiona `progress/`, única voz con el humano. |
| `architect` | ❌ (specs) | Diseña modelo de datos, decide declarativo vs programático, produce la spec y el mapa de archivos. |
| `data-model-agent` | ✅ | Objetos custom, campos, relaciones, validation rules, permisos (metadata). |
| `apex-developer` | ✅ | Clases, triggers (patrón handler), SOQL/SOSL, lógica de servidor. |
| `lwc-developer` | ✅ | Lightning Web Components, Apex wire/imperative, UI. |
| `automation-agent` | ✅ | Flows y automatización declarativa (Flow-only). |
| `test-engineer` | ✅ | Tests Apex (≥85% por clase) y Jest para LWC; `TestDataFactory`, sin `SeeAllData`. |
| `reviewer` | ❌ | Valida contra `CHECKPOINTS.md`: Code Analyzer + tests + `deploy validate`. No edita. |
| `security-reviewer` | ❌ | CRUD/FLS, sharing, inyección SOQL, exposición en LWC, permission sets. No edita. |
| `docs-agent` | ❌ (docs) | Mantiene `progress/`, `docs/architecture.md` y el estado del proyecto. |

## Reglas de paralelismo

- **Solo el líder hace fan-out** (varias delegaciones en un turno, ~10 máx).
- **Subagentes no lanzan subagentes.** Jamás.
- **Implementers SIEMPRE en serie** — uno escribe a la vez. En Salesforce el deploy
  es global a la org, así que aunque los archivos no se solapen dos implementers en
  paralelo pueden colisionar en la org. Por eso: serie, sin excepción.
- **Solo lectura siempre puede ir en paralelo:** `reviewer`, `security-reviewer`,
  análisis. No escriben, no colisionan. Agrúpalos con el mismo `parallel_group`.
- El campo `parallel_group` en `tracks`: mismo grupo + solo lectura ⇒ paralelo;
  cualquier track que escriba ⇒ su propio grupo, secuencial.

## Modelo de org

Configurable en `harness.config.json` → `orgModel`:

- `"scratch"`: org efímera con source tracking. Requiere DevHub autenticado.
  `org-setup.sh` la crea desde cero.
- `"sandbox"`: org persistente ya existente. `org-setup.sh` solo la abre/valida.

Entrega por **source deploy** (`sf project deploy`), no por paquete 2GP
(salvo que se cambie deliberadamente en el futuro).

## Árbol de archivos

```
.
├── CLAUDE.md                  # rol del líder + schema de feature_list.json
├── AGENTS.md                  # este archivo
├── CHECKPOINTS.md             # criterios "done" Salesforce
├── harness.config.json        # orgModel, alias, coverageGate, etc.
├── feature_list.json          # [] — solo lo escribe el líder
├── init.sh                    # verifica entorno + invariantes del harness
├── docs/
│   ├── architecture.md        # org, tipo de proyecto, paquetes
│   ├── conventions.md         # naming, trigger handler, capas, TestDataFactory
│   ├── verification.md        # cómo demostrar que funciona (comandos sf reales)
│   └── specs/                 # specs por feature (las crea architect): <id>.md
├── progress/
│   ├── current.md             # estado de la sesión activa
│   └── history.md             # bitácora append-only
├── scripts/
│   ├── org-setup.sh           # crea scratch / abre sandbox según orgModel
│   ├── test.sh                # sf apex run test --code-coverage + Jest LWC
│   ├── analyze.sh             # Code Analyzer v5 (sf code-analyzer run)
│   ├── validate.sh            # analyze + test + sf project deploy validate
│   ├── deploy.sh              # sf project deploy start
│   └── check-single-feature.py# cuenta in_progress (lo invoca el hook)
└── .claude/
    ├── settings.json          # hook PostToolUse -> check-single-feature.py
    └── agents/
        ├── leader.md
        ├── architect.md
        ├── data-model-agent.md
        ├── apex-developer.md
        ├── lwc-developer.md
        ├── automation-agent.md
        ├── test-engineer.md
        ├── reviewer.md
        ├── security-reviewer.md
        └── docs-agent.md
```

> `sfdx-project.json` y `force-app/` no los crea el harness. Si el proyecto ya los
> tiene, se respetan; si es greenfield, los crea `architect`/`data-model-agent`.
> `init.sh` solo avisa si faltan.

## Inicio de sesión

```bash
./init.sh        # verifica entorno + invariantes; aborta si algo falla
```

Luego el líder lee `progress/current.md` y decide si continúa una feature
`in_progress` o pregunta al humano por la siguiente.
