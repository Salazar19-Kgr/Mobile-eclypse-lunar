# Misiones, Deseos y Eventos (0.16.0)

## Misiones (`data/misiones.json`)
35 misiones principales en orden, 6 naciones. Objetivos: hablar, viajar, derrotar, nivel, jefe. Una mision activa a la vez; el HUD muestra titulo y objetivo. Recompensas: eclypsegemas, monedas, libros. Codigo: `scripts/progress/quest_manager.gd`; progreso en `save.data["misiones"]`.

## Deseos (`data/banners.json`, `scripts/progress/gacha.gd`)
45 eclypsegemas por tirada (450 x10). 5★ 0.6%, 4★ 5.1%. Garantia dura de 5★ al tiro 60 (suave desde el 45), 4★ cada 10. Sin 50/50: el destacado siempre sale. Banner permanente: a los 180 tiros eliges el 5★. La garantia se comparte entre banners de personaje.

## Eventos (`data/eventos.json`, `scripts/progress/event_manager.gd`)
Nada se pierde: dias recuperables y plazo de gracia tras terminar. Por ahora solo "Camino del Eclipse" (30 dias) se reclama en el menu; los demas aparecen como "Proximamente". Modo prueba: 1 dia = 300 s.

## Menu
Boton "Menu" del HUD: pestañas Misiones / Deseos / Eventos (`scripts/ui/menu_screen.gd`).
