# Diagnostico tecnico - Etapa 1 (2026-12-07)

Convencion: IMPLEMENTADO, PROBADO, PENDIENTE, BLOQUEADO.

## Servicios

| Servicio | Hallazgo | Estado |
|---|---|---|
| GitHub | Cuenta `Salazar19-Kgr`. El repo `Mobile-eclypse-lunar` existia vacio. El conector de Claude lee pero recibe 403 al escribir (permiso Contents: Read and write no concedido). | Escritura por conector: BLOQUEADO. Subida por Termux con `instalar.sh`: PENDIENTE de ejecutar |
| Supabase | Organizacion "Mobile eclypse lunar", proyecto `umgekvzwenkwhkykyewt` (us-west-2, Postgres 17). Migraciones 0001 y 0002 aplicadas. Pruebas de RLS ejecutadas con rollback: el jugador solo ve lo suyo, no puede escribir progreso, monedero ni historial, `anon` queda bloqueado. Asesor de seguridad de Supabase sin alertas. | IMPLEMENTADO y PROBADO |
| Cloudflare | Worker `mobile-eclypse-lunar` creado el 2026-12-07 y conectado al repo. `wrangler.jsonc` y el Worker `/health` estan listos. | Codigo PROBADO en local; despliegue PENDIENTE (depende del push) |
| Motor grafico | Unity 6 propuesto. Pendiente comprobar version LTS exacta, licencia Personal en CI (hay reportes de que Unity retiro la activacion manual de licencias Personal), runner con compilacion Android y compatibilidad de plugins. No se instala Unity en Termux. | PENDIENTE (Etapa 3) |
| Compilacion Android | Se hara por GitHub Actions. Hasta que exista una APK real no se declara ninguna. | PENDIENTE |

## Entorno de trabajo

- Desarrollo desde Android con Termux. Un solo error recurrente: Termux tenia guardada otra cuenta de GitHub (`alejandrorojasd2007-sudo`); `instalar.sh` usa un token propio solo para ese push y no lo guarda.
- Las migraciones SQL las aplica Claude con el conector de Supabase. Los archivos quedan en `Database/migrations/`.

## Decisiones tomadas

1. Una sola pila: Unity con C# y shaders en HLSL. No se mezcla Unreal (C++): son dos motores distintos y duplicaria el trabajo.
2. Backend en Cloudflare Workers + Supabase. Go o C# solo si luego se necesita un servidor de tiempo real.
3. El juego 3D es una APK; la web oficial (landing, cuenta, tienda, descargas) puede ser PWA.

## Decisiones abiertas

Ver la seccion "Preguntas abiertas" de `DISENO_JUEGO.md`.
