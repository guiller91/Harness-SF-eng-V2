#!/usr/bin/env python3
"""
PostToolUse hook: invariante "una sola feature in_progress".

Lo invoca Claude Code tras un Write/Edit/MultiEdit. Lee el JSON del evento por
stdin; si el archivo editado es feature_list.json, cuenta cuántas entradas tienen
status == "in_progress".

  - 0 o 1 in_progress  -> exit 0 (todo bien, el flujo normal continúa).
  - >1 in_progress     -> exit 2 con mensaje en stderr. Claude Code muestra ese
                          stderr al modelo como feedback bloqueante para que lo
                          corrija (PostToolUse no puede deshacer el write, pero sí
                          fuerza a Claude a revertir la entrada de más).

El hook NO actúa sobre escrituras de otros archivos (exit 0 silencioso).

Ref: docs de Claude Code hooks (PostToolUse, exit 2 = stderr -> feedback a Claude).
Si la escala/semántica del hook cambia en tu versión, verifícala con `/hooks` y
`claude` docs antes de confiar a ciegas en este script.
"""
import json
import os
import sys


def main() -> int:
    raw = sys.stdin.read()
    try:
        event = json.loads(raw) if raw.strip() else {}
    except json.JSONDecodeError:
        # No podemos parsear el evento: no bloqueamos por algo ajeno al harness.
        return 0

    tool_input = event.get("tool_input", {}) or {}
    file_path = (
        tool_input.get("file_path")
        or tool_input.get("path")
        or ""
    )

    # Solo nos importa feature_list.json (en cualquier ubicación del proyecto).
    if os.path.basename(file_path) != "feature_list.json":
        return 0

    project_dir = os.environ.get("CLAUDE_PROJECT_DIR", os.getcwd())
    target = file_path if os.path.isabs(file_path) else os.path.join(project_dir, file_path)
    if not os.path.exists(target):
        target = os.path.join(project_dir, "feature_list.json")

    try:
        with open(target, "r", encoding="utf-8") as fh:
            features = json.load(fh)
    except (OSError, json.JSONDecodeError) as exc:
        print(f"[harness] feature_list.json no es JSON valido: {exc}", file=sys.stderr)
        return 2

    if not isinstance(features, list):
        print("[harness] feature_list.json debe ser un array.", file=sys.stderr)
        return 2

    in_progress = [
        f for f in features
        if isinstance(f, dict) and f.get("status") == "in_progress"
    ]

    if len(in_progress) > 1:
        ids = ", ".join(str(f.get("id", "?")) for f in in_progress)
        print(
            "[harness] INVARIANTE VIOLADO: hay "
            f"{len(in_progress)} features in_progress ({ids}). "
            "Solo se permite UNA a la vez. Revierte las sobrantes a 'pending' "
            "antes de continuar.",
            file=sys.stderr,
        )
        return 2

    return 0


if __name__ == "__main__":
    sys.exit(main())
