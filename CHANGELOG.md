# Registro de cambios

## 0.9.0
- Combate: ataque basico en combo de 3 golpes, habilidad elemental con enfriamiento y gran poder con cinematica de pelicula (camara lenta, barras de cine, tinte, zoom, titulo, destello). Efectos visuales por codigo, parada de impacto y sacudida de camara.
- 15 reacciones elementales (todas las parejas), formula de dano con defensa y criticos, energia para el gran poder.
- 25 enemigos de datos (2 variantes por pareja: monedas o libros) y el jefe Gran Zarza del Claro (solo datos). 6 enemigos de prueba en el claro de Lunaria, con aviso antes de golpear.
- Interfaz de combate tactil. El boton Saltar pasa a la interfaz de combate. Tests de datos y de formulas. Godot sin ejecutar hasta CI.

## 0.7.0
- Mundo jugable de prueba de Lunaria construido por codigo: terreno, cielo, agua, arboles, jugador, camara en tercera persona y controles tactiles. Shader toon propio. Calidad grafica por perfiles.
- Voz de Lumi en espanol con la voz del sistema (TTS), activable.
- Personajes (`personajes.json`), historia "El Eclipse Roto" (`historia.json`, 35 misiones) y documento `HISTORIA.md`.
- Preset de exportacion Android y flujo manual `android.yml` que genera un APK de prueba. Sin verificar hasta que corra.

## 0.6.0
- Compañera Lumi: expresiones y acciones, dialogos traducibles (es), historial, acompañante flotante e interfaz (`Game/scripts/lumi/`), retrato y referencia de arte. Falta el arte por capas y probar en Godot; ver `Documentation/LUMI.md`.

## 0.5.0
- Web de presentacion en `Web/` (vidrio liquido, animaciones y la guia Luma). Cloudflare la sirve en `/`; `/health` sigue en el Worker.

## 0.4.0
- Mundo con 6 naciones, una por elemento: datos en `Game/data/naciones.json`, documento `MUNDO.md` y pruebas `Tests/mundo.test.mjs`.

## 0.3.0
- Motor cambiado a Godot 4.7.2 (sin licencia). Se eliminan las carpetas vacias de Unity.
- Nuevo proyecto `Game/` con escena de arranque y ajustes graficos (calidad baja y 30 FPS por defecto; subir calidad exige reinicio).
- Pruebas de GDScript (`Game/tests/run_tests.gd`) y flujo `godot.yml` en el contenedor godot-ci 4.7.2. Sin ejecutar aun.

## 0.2.0 - 2026-12-07
- Migracion 0003: eclypsegemas (se ganan) y gemas (se compran) son monedas separadas; las tiradas registran con que moneda se pagaron.
- Documentacion: estado real de GitHub y Cloudflare, decision de motor en `MOTOR.md`.

## 0.1.0 - 2026-12-07
- Estructura inicial del repositorio y documentacion (diagnostico, arquitectura, diseno del juego).
- Base de datos del jugador con RLS (migracion 0001).
- Economia, gacha y tienda con RLS (migracion 0002).
- Worker de Cloudflare con endpoint /health y pruebas.
- Workflow de validacion (estructura, RLS, secretos, pruebas).
