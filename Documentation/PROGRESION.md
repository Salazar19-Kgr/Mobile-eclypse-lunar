# Progresión, enemigos y reaparición

Todo se ajusta en `Game/data/progresion.json`.

- **Niveles:** hasta 100. Las estadísticas crecen un 6.5 % de la base por nivel y un 4 % por rango.
- **Rangos:** el tope de nivel sube cada 8 niveles (8, 16, 24… hasta 100). Para pasar el tope hay que ascender con monedas (botón Ascender). Cambiar `niveles_por_rango` a 5 o 10 es un solo número.
- **Experiencia:** cada enemigo da XP según su nivel, a todo el equipo vivo. Los libros se convierten en XP (botón Usar libros). Las monedas sirven para ascender.
- **Enemigos:** cada nación tiene un rango de niveles (Lunaria 1–16 … Hielmark 80–100). Su nivel sigue al del equipo dentro de ese rango, y sus estadísticas suben con el nivel. El jefe va 3 niveles por encima.
- **Cantidad:** Lunaria 8 enemigos + jefe; sube hasta 16 en Hielmark.
- **Reaparición:** 2 horas para enemigos normales y 24 h para jefes, con el reloj real y guardado en el teléfono (también cuenta con el juego cerrado). Mientras es prueba (`modo_prueba`: true) reaparecen a los 90 s para poder verlo; en la versión final se pone en false.
- **Guardado:** `user://progreso.json` (nombre, niveles, XP, rangos, monedas, libros, enemigos caídos).

Todos los valores son provisionales hasta jugar y equilibrar.

## Naciones y viaje
Cada nación tiene un tema visual en `progresion.json` (colores y semilla del terreno). El botón Viajar permite ir a las que ya tienes abiertas por nivel. Hoy el terreno es el mismo tipo de relieve con otros colores; mapas propios, ciudades y torres están pendientes (ver MUNDO.md).
