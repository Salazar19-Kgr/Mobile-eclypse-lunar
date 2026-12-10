# Regalo de bienvenida e invitado

## Regalo (data/bienvenida.json)
Al empezar (o al abrir una partida vieja sin regalo) el jugador elige:
- 1 personaje de 5 estrellas entre 3: Iskra Dorrel (fuego), Aldara Quinn (viento), Vesna Holt (hielo).
- 3 personajes de 4 estrellas entre 6, uno por elemento: Selenia Vael, Orsolo Marek, Brogan Tull, Mirel Zandra, Taro Quill, Nesta Frey.
- Cada uno llega con su arma propia (data/armas.json, bonus de ataque plano que escala con el nivel).
- 2700 eclypsegemas (60 tiradas), 500 monedas, 20 libros.
El equipo queda de 5: Portador + 1 de 5 estrellas + 3 de 4 estrellas (teclas 1-5). Se reclama una sola vez. Todos los numeros son provisionales y se cambian en el JSON.

## Modo invitado (TEMPORAL, solo pruebas)
Boton "Entrar como invitado (prueba)" en el titulo: sin nombre ni prologo, partida nueva en `user://invitado.json` (no toca la partida real). Se quita cuando exista el inicio de sesion real de Krypton.
