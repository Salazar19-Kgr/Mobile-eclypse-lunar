# Combate

Datos: `Game/data/combate.json` (constantes, elementos, 15 reacciones), `personajes.json` (kit), `enemigos.json`.
Código: `Game/scripts/combat/`.

## Controles
Atacar (combo de 3), Habilidad (enfriamiento), Gran poder (necesita energía llena), Saltar. En PC: J, K, L.

## Fórmula
daño = ataque × multiplicador × (1 − defensa/(defensa+200+10×nivel)) × reacción × crítico (1.5, 10 %), mínimo 1.

## Reacciones
Un elemento deja un aura 8 s; otro distinto la consume y dispara la reacción: amplificar (bruma, fractura), quemadura, semilla, congelar, ralentizar, coraza (escudo) y arrastre (dispersión).
Con un solo personaje elemental solo se ve el aura; las reacciones se verán con equipo de varios elementos (pendiente).

## Estado
- IMPLEMENTADO: todo lo anterior en código y datos.
- PROBADO: datos y fórmulas (Node y tests GDScript escritos). Godot sin ejecutar hasta CI.
- PENDIENTE: animaciones y modelos reales, kits de los demás personajes, cambio de personaje, comportamiento del jefe, equilibrio, sonido y voces.
