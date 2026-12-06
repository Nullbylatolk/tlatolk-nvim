# Mi Second Brain

Vault de markdown. Se carga en cada sesión de Claude Code abierta en este vault.

## Quién soy

{{NOMBRE}}. Zona horaria: {{ZONA}}. Proyectos activos en `02-PROJECTS/`.
<!-- EDITA: agrega 1-2 líneas sobre ti y en qué andas (ver `01-YOU/identity.md`). -->
Prefiero respuestas tersas en español, sin preámbulo ni resúmenes al final.

## Reglas de operación

- Markdown only. Toda nota lleva frontmatter YAML con `type`, `status`,
  `last-updated`, `tags`, y al menos un `[[wikilink]]` a una nota relacionada.
- Para buscar en el vault: grep/rg primero (o `mcp__obsidian__search_text` si
  está instalado). Nunca contestes "no encontré" sin haber buscado con
  variaciones del término.
- Si no sabes en qué carpeta va algo: pregunta, no adivines.
- Nunca borres notas. Para descartar algo, muévelo a `INBOX/processed/`.
- Este archivo se queda delgado. La profundidad va en las notas de cada carpeta.

## Routing

| Tipo de contenido                 | Dónde va                                |
|-----------------------------------|-----------------------------------------|
| Daily log / plan del día          | `06-LOG/Daily/YYYY-MM-DD.md`            |
| Contexto, decisiones de proyecto  | `02-PROJECTS/<slug>.md`                 |
| Personas / contactos              | `07-PEOPLE/<slug>.md` (crear si no hay) |
| Libros, cursos, research          | `08-KNOWLEDGE/YYYY-<fuente>-<tema>.md`  |
| Identidad / preferencias          | `01-YOU/`                               |
| Captura random sin home claro     | append al daily log de hoy              |
| Capturas crudas por procesar      | `INBOX/`                                |

Las carpetas `07-PEOPLE/` y `08-KNOWLEDGE/` se crean cuando haga falta la primera
nota. No inventes carpetas nuevas sin preguntar.

## Al inicio de cada sesión

1. Lee `01-YOU/identity.md`.
2. Lee el daily log de hoy si existe.
3. Revisa si hay archivos pendientes en `INBOX/` (fuera de `processed/`) y avísame.
