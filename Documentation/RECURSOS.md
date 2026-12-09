# Recursos que se descargan al entrar

## Idea
El APK es pequeño (código, interfaz y lo mínimo). Lo pesado va en paquetes `.pck` que el juego baja la primera vez: voces, animaciones, modelos y mapas de cada nación. Así las actualizaciones no obligan a reinstalar y se puede publicar una nación nueva sin tocar el APK.

## Cómo funciona (código escrito, SIN ejecutar en Godot)
1. Al abrir, `boot_screen.gd` muestra "Preparando recursos".
2. `pack_downloader.gd` descarga `https://mobile-eclypse-lunar.prds33735435.workers.dev/content/manifest.json`.
3. `pack_manager.gd` compara con lo instalado y decide qué falta (por versión).
4. Descarga cada paquete a `user://packs/`, comprueba su SHA-256, lo carga con `load_resource_pack` y recuerda la versión.
5. Sin conexión, el juego entra con lo ya instalado. Si un paquete llega dañado, avisa y deja reintentar.

## Estado
- La lista `Web/content/manifest.json` está **vacía**: todavía no hay paquetes reales.
- Falta crear el almacenamiento de los paquetes grandes (Cloudflare R2). No se ha creado nada en tu cuenta.
- Falta el proceso para generar los `.pck` (exportar con un preset de paquete en Godot) y calcular su SHA-256.

## Qué va a ir en los paquetes (pendiente, necesita arte y audio)
- Modelos 3D y texturas de personajes y mapas por nación.
- Animaciones: idle, correr, saltar, ataques, habilidades, gran poder, expresiones faciales.
- Voces en español de los personajes: por voz sintética (se genera con Speko) o por actores.
- Música, efectos y vídeos de historia.
