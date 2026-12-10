# Sonido, música y voces

- **Efectos y música provisionales:** `sound_synth.gd` los genera por código (golpe, tajo, habilidad, gran poder, reacción, subir nivel, daño, cambio, muerte y una música suave de Lunaria). Sirven para que el juego suene desde ya.
- **Voces:** las líneas están en `Game/data/audio/voces_es.json` (8 situaciones por personaje: ataque, habilidad, gran poder, daño, caída, victoria, cambio, subir nivel).
  - Con un archivo `res://voces/<personaje>/<linea>_<n>.ogg` (n = posición de la línea, desde 0) suena esa grabación.
  - Sin archivo, solo gran poder, caída, victoria y nivel se dicen con la voz del sistema en español (tono distinto por personaje).
- **Plan de voces reales:** generar o grabar cada línea, empaquetarlas como un paquete descargable (ver RECURSOS.md) y ya suenan sin tocar código. Son unas 100 líneas para el equipo actual; más en cada personaje nuevo.
- **Pendiente:** música y efectos finales, ajustes de volumen en pantalla, voces de la historia y de Lumi grabadas.
