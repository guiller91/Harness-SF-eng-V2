# Arquitectura del proyecto

> Lo mantiene `docs-agent` / `architect`. Refleja el estado real, no el deseado.

## Org

- **Tipo de org:** `<scratch | sandbox>` (ver `harness.config.json` -> `orgModel`).
- **DevHub:** `<alias>` (solo si scratch).
- **Org objetivo:** `<alias>`.
- **API version:** `<NN.0>`  <!-- VERIFICAR: no inventar. Tomar de sfdx-project.json
     o del maxApiVersion de la org: `sf org list metadata-types --json | jq ...` -->

## Tipo de proyecto

- **Entrega:** source deploy (org-dependent). Sin paquete 2GP.
- **Metadata existente:** `<sí / no>`. Si hay que bajarla:
  `sf project retrieve start -m <metadata>` o vía manifest.
- **Estructura de fuente:** `force-app/main/default/`.

## Modelo de datos

> Diagrama / tabla de objetos custom, campos clave y relaciones.
> Se rellena por feature a medida que se construye.

| Objeto | API Name | Tipo | Relaciones | Notas |
|---|---|---|---|---|
| | | | | |

## Decisiones de arquitectura (ADR ligero)

| Fecha | Decisión | Motivo | Alternativa descartada |
|---|---|---|---|
| | | | |

## Mapa declarativo vs programático

Criterio por defecto: **clicks antes que código.** Flow para automatización
declarativa; Apex solo cuando Flow no llega (lógica compleja, bulk pesado,
callouts, transacciones complejas, recursión controlada).
