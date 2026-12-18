# Interfaz y arte (guia)

## De donde sale el diseno
Pablo hizo con IA unas maquetas de menu, HUD y personajes. Se usan **como guia de composicion** (que va donde), no se copian tal cual.
- Menu principal: logo arriba a la izquierda, arte de fondo, botones a la derecha, navegacion a la izquierda, monedas arriba a la derecha.
- HUD de juego: radar redondo arriba a la izquierda, equipo a la derecha con vida y tecla, botones de accion redondos abajo a la derecha.
- En el juego solo van elementos originales. Las maquetas de menu y HUD no se guardan en el repositorio porque incluyen nombres y personajes de otro juego.

## Ya aplicado (0.15.0)
- Arte clave de Pablo como fondo del titulo y la bienvenida (`Game/art/menu/arte_clave.jpg`).
- Estilo comun `ui_estilo.gd`: paneles azul noche con borde dorado, botones redondos.
- HUD nuevo: radar con enemigos, equipo a la derecha, botones redondos, moneda en pastilla.
- Mundo: la niebla ya no tine el cielo, menos brillo, mas color.

## Pendiente para llegar al nivel de las maquetas
1. Personajes 3D reales: el arte 2D no se convierte en modelo. Camino: modelo en VRoid Studio o Blender, exportar a glTF/GLB, importar a Godot con huesos y animaciones.
2. Retratos y cuerpos 2D con transparencia real (PNG con canal alfa). Los PNG del generador traen el ajedrez dibujado, no transparencia.
3. Iconos propios de elementos, armas y menu; fuente propia.
4. Pantallas: Personajes, Inventario, Misiones, Mapa, Eventos, Tienda, Deseos.
