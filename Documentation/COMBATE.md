# Combate

Datos: `Game/data/combate.json` (constantes, elementos, 15 reacciones), `personajes.json` (kit), `enemigos.json`.
Código: `Game/scripts/combat/`.

## Reglas
- **Habilidad:** física, con enfriamiento, y carga el gran poder del personaje.
- **Gran poder:** es la habilidad elemental, con cinemática. Necesita la carga llena; si no se usa, la carga se mantiene.
- Solo el gran poder aplica elemento: las reacciones salen al combinar los grandes poderes de dos personajes (el aura dura 10 s).
- Equipo de 4 (naturaleza, agua, fuego, aire). Cada uno tiene su vida, carga y enfriamiento. Si uno cae, entra el siguiente.

## Controles
Atacar (combo de 3), Habilidad, Gran poder, Saltar, tocar un personaje para cambiar. En PC: J, K, L y 1 a 4.

## Fórmula
daño = ataque × multiplicador × (1 − defensa/(defensa+200+10×nivel)) × reacción × crítico (1.5, 10 %), mínimo 1.

## Reacciones
Un elemento deja un aura 8 s; otro distinto la consume y dispara la reacción: amplificar (bruma, fractura), quemadura, semilla, congelar, ralentizar, coraza (escudo) y arrastre (dispersión).

## Estado
- IMPLEMENTADO: todo lo anterior en código y datos.
- PROBADO: datos y fórmulas (Node y tests GDScript escritos). Godot sin ejecutar hasta CI.
- PENDIENTE: modelos y animaciones reales (ver ARTE_Y_ANIMACION.md), comportamiento del jefe, equilibrio, sonido y voces.

## Jefe
Gran Zarza del Claro (Lunaria): marca zonas rojas en el suelo que explotan a los 1.3 s (esquívalas). Por debajo del 50 % de vida entra en furia: ataca cada 4 s y con dos zonas más grandes. Solo hay jefe en Lunaria por ahora.
