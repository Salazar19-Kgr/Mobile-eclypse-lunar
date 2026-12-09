# Lumi, la compañera

Diseño visual: la ilustración de referencia que aportó Pablo (`Game/art/lumi/lumi_ref.jpg`). Paleta de Lumi: negro, blanco, plata, dorado, azul eléctrico y celeste. Sin rosa, fucsia, morado, violeta ni lila.

## Qué hay (estado real)
| Pieza | Archivo | Estado |
|---|---|---|
| Expresiones y acciones | `Game/scripts/lumi/lumi_emotions.gd` | Escrito. Pruebas en CI, sin ejecutar aún |
| Diálogos y traducción | `lumi_dialogue.gd`, `Game/data/lumi/dialogos_es.json` | Datos PROBADOS (Node); lógica GDScript sin ejecutar |
| Historial (50 entradas) | `lumi_history.gd` | Escrito, sin ejecutar |
| Acompañante flotante | `lumi_companion.gd` | Escrito, sin ejecutar y sin escena de jugador donde probarlo |
| Interfaz (botón, diálogo, consejos, historial) | `lumi_ui.gd` | Escrita, sin ejecutar. Se añade al arranque en `main.gd` |
| Retrato | `Game/art/lumi/lumi_portrait.png` | Recortado de la referencia |

## Lo que falta (necesita arte, no código)
- Cuerpo de Lumi en el mundo: hace falta el personaje recortado y por capas (cuerpo, cabeza, cabello delantero y trasero, cintas, aro, botas, ojos abiertos y cerrados, bocas). Con una sola imagen plana no hay parpadeo, cabello ni cintas independientes.
- Una versión de cada una de las 9 expresiones (retratos o ojos y bocas por capas).
- Aro celestial, cintas, espíritus y círculo mágico como capas o efectos propios.
- Sonido de escritura: `Game/audio/lumi_tick.ogg` (el código lo usa si existe).
- Animaciones de cabello, cintas y respiración: se activarán cuando existan las capas.
- Probar todo en Godot: hasta la primera ejecución de CI y una prueba en un teléfono no hay nada verificado en el motor.
