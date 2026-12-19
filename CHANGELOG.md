# Registro de cambios

## 0.16.0
- Misiones principales (35), Deseos (gacha sin 50/50, garantia 60, seleccion a los 180), eventos sin perdidas y menu para verlos.
- Titulo con brillos, estrella fugaz y zoom lento.
- Suelo menos lavado (colores sRGB corregidos en el shader toon); Lumi ya no tapa los botones de accion.
- Documentation/BRIEF_CHATGPT.md y MISIONES.md.

## 0.15.0
- Titulo y bienvenida con el arte clave de Pablo y estilo comun de interfaz.
- HUD rehecho: radar, equipo a la derecha, botones redondos, moneda en pastilla.
- Mundo menos lavado: la niebla ya no tine el cielo, auroras mas suaves, mas color.
- Documentation/INTERFAZ.md con lo aplicado y lo pendiente.

## 0.14.3
- Arreglo del titulo en el APK: las pantallas a pantalla completa ahora toman el tamano real (antes quedaban con tamano 0 y se veian cortadas y sin fondo).

## 0.14.2
- Primer APK de prueba generado por CI. La web enlaza la descarga directa.

## 0.14.1
- Android: activada la compresion de texturas ETC2/ASTC que exige la exportacion del APK.

## 0.14.0
- Regalo de bienvenida: 1 personaje de 5 estrellas (de 3) y 3 de 4 estrellas (de 6), cada uno con su arma, mas eclypsegemas, monedas y libros.
- 3 personajes nuevos de 4 estrellas (Mirel Zandra, Taro Quill, Nesta Frey) con voces; Selenia, Orsolo y Brogan pasan a 4 estrellas.
- Armas propias (armas.json) con bonus de ataque; equipo de 5 (tecla 5); HUD muestra eclypsegemas.
- Diseno de eventos sin perdidas (eventos.json, EVENTOS.md).
- Modo invitado temporal para pruebas (partida aparte).

## 0.13.0
- Cada nacion con relieve propio: archipielago, islas flotantes sobre nubes, mesetas escalonadas, volcan con crater y lava, glaciar con grietas. Adornos, ambiente (luciernagas, burbujas, polen, polvo, brasas, nieve), luz y niebla por nacion.
- Eclipse roto en el cielo con la corona del color de la nacion y auroras. Caida al vacio con reaparicion.
- Entornos para ver el juego: capturas automaticas de las 6 naciones (rama capturas), version web en GitHub Pages, APK de prueba en Releases y seccion Probar en la pagina.

## 0.12.0
- Las 6 naciones son regiones jugables con su propio tema (terreno, cielo, agua, arboles) y sus enemigos. Boton Viajar: cada nacion se abre al llegar a su nivel minimo.
- Jefe Gran Zarza con ataques de zona avisados en el suelo y fase de furia por debajo del 50 % de vida.

## 0.11.0
- Inicio del juego: pantalla de titulo animada, Continuar / Nuevo viaje, nombre del Portador y prologo.
- Progresion: personajes hasta nivel 100, rangos con tope cada 8 niveles (ascender con monedas), XP por enemigo, libros como XP. Enemigos escalan de nivel segun la nacion. Guardado en el telefono.
- Reaparicion de enemigos con reloj real (2 h, jefe 24 h; 90 s mientras sea prueba), cantidad por nacion y jefe de Lunaria como enemigo grande.
- Sonido: efectos y musica provisionales por codigo; voces con lineas por personaje (grabaciones por paquete o voz del sistema).

## 0.10.0
- Equipo de 4 personajes con cambio (naturaleza, agua, fuego, aire), cada uno con vida, carga y enfriamiento propios.
- Nueva regla: la habilidad (fisica) carga el gran poder (la habilidad elemental) y la carga no se pierde. Las reacciones salen al combinar grandes poderes.
- Modelos de personaje por codigo con animaciones (reposo, correr, 3 ataques, habilidad, gran poder, golpe). Ver `ARTE_Y_ANIMACION.md`.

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
