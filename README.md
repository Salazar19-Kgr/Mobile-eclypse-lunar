# MOBILE ECLYPSE LUNAR

RPG de accion 3D en tercera persona, mundo abierto, fantasia anime. Android primero; PC e iOS despues.
Producto del ecosistema **Krypton Ecosystem**. Todo el contenido (personajes, mapas, musica, historia, arte) es original.

## Estado (Etapa 2 de 12)

| Parte | Estado |
|---|---|
| Base de datos del jugador, economia y gacha (Supabase, con RLS) | IMPLEMENTADO y PROBADO |
| Worker de Cloudflare (`/health`) | IMPLEMENTADO y PROBADO en local |
| Validacion automatica (estructura, RLS, secretos, pruebas) | IMPLEMENTADO |
| Proyecto del motor (Godot 4.7) | IMPLEMENTADO (esqueleto); PRUEBAS sin verificar hasta la primera ejecucion de CI |
| Compilacion de APK | PENDIENTE (Etapa 12) |

Detalle completo en `Documentation/DIAGNOSTICO.md`.

## Estructura

- `Game/` - proyecto Godot (`project.godot`, `scenes/`, `scripts/`, `tests/`)
- `Backend/` - logica de servidor (Etapa 10)
- `Cloudflare/worker/` - Worker de Cloudflare (`wrangler.jsonc` en la raiz)
- `Database/migrations/` - migraciones SQL numeradas, con RLS
- `Documentation/` - diagnostico, arquitectura y diseno del juego
- `Scripts/` - automatizacion y validacion
- `Tests/` - pruebas
- `.github/workflows/` - CI

## Reglas de seguridad

- El juego nunca contiene `service_role` ni claves privadas.
- El jugador solo lee su progreso, su monedero y su historial; las escrituras criticas las hace el servidor.
- Toda tabla nueva en `public` debe activar RLS (lo comprueba `Scripts/validar_estructura.sh`).
- Los secretos viven en Cloudflare (Workers Secrets) y GitHub Actions Secrets, nunca en el repo.

## Probar en local

```bash
npm test
bash Scripts/validar_estructura.sh
```
