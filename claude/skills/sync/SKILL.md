---
name: sync
description: Sync del second brain (~/second-brain) — commit local, pull, procesar INBOX, push. Usar para "/sync", "syncea", "trae lo nuevo", "respalda el vault". Funciona desde cualquier carpeta.
---

# sync — pull, procesar INBOX, push

El vault vive en `~/second-brain`, sin importar en qué carpeta esté abierta la
sesión. Todos los comandos de git se corren con `git -C ~/second-brain`.

## When to Use

- Al inicio del día (traer lo de otras máquinas)
- Al final del día o al cerrar una sesión de trabajo (push de lo escrito)
- "syncea" / "trae lo nuevo" / "respalda el vault"

## Procedure

### Step 1 — Commit-first, luego pull

NUNCA `--autostash` (ver Pitfalls). Commitea local ANTES de pull:

    V=~/second-brain
    if [ -n "$(git -C "$V" status --porcelain)" ]; then
      git -C "$V" add -A
      git -C "$V" commit -m "sync: local edits pre-pull $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    fi
    git -C "$V" pull --rebase origin main

Si el pull truena con conflicto: PARA AQUÍ, reporta los archivos con conflict
markers. El usuario resuelve a mano, luego `git -C ~/second-brain rebase --continue`.

### Step 2 — Procesar INBOX/

Por cada archivo .md en `~/second-brain/INBOX/` (ignorando `INBOX/processed/`):

1. Léelo completo.
2. Decide su carpeta destino según la tabla de routing de `~/second-brain/CLAUDE.md`.
3. Escribe la nota destino con frontmatter completo (`type`, `status`,
   `last-updated`, `tags`) y al menos un `[[wikilink]]`. Si la nota destino ya
   existe (p.ej. el proyecto ya está en 02-PROJECTS/), APPEND en la sección
   adecuada, no sobrescribas.
4. Mueve el original: `mv INBOX/<file> INBOX/processed/<file>` (audit trail — nunca borrar).
5. Si es ambiguo y no sabes dónde va: déjalo en INBOX/ y repórtalo.

### Step 3 — Daily log check

Si no existe `~/second-brain/06-LOG/Daily/$(date +%Y-%m-%d).md`, créalo con stub
mínimo (frontmatter + secciones "Plan del día" / "Sucesos" / "Notas").
Si ya existe: NO lo toques.

### Step 4 — Commit + push

    V=~/second-brain
    git -C "$V" add -A
    git -C "$V" commit -m "sync: ingest $(date '+%Y-%m-%d %H:%M')" || true
    git -C "$V" push

## Pitfalls

- **NUNCA `git pull --rebase --autostash`** en este sync interactivo. Si el
  unstash genera conflicto deja markers silenciosos y el vault se congela.
  Commit-first: los conflictos fallan RUIDOSAMENTE y se resuelven a mano.
- Si el daily log ya existe, no sobrescribir.
- Archivos en `INBOX/processed/` jamás se re-procesan.
- No toques el repo del proyecto en el que esté abierta la sesión; solo el vault.

## Verification

1. ¿Pull exitoso (o conflicto reportado claramente)?
2. ¿INBOX/ quedó vacío (o solo con los ambiguos reportados)?
3. ¿Daily log de hoy existe?
4. ¿Push sin error?

## Report

Formato compacto:

    SYNC 2026-12-01 09:12
    ✓ Pull — 3 commits nuevos
    ✓ INBOX — 2 procesados (1 → 02-PROJECTS/mi-app, 1 → 08-KNOWLEDGE)
    ✓ Daily log — creado
    ✓ Push
    Pendiente triage: INBOX/2026-12-01-idea-rara.md (no supe rutearlo)
