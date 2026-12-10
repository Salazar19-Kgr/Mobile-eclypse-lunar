# Mundo y naciones

Nombre provisional del mundo: **Eclypsia**. Todos los nombres son originales y provisionales. Fuente de verdad: `Game/data/naciones.json` (validado por `Tests/mundo.test.mjs`).

Reglas aplicadas: una nación por elemento, gobernante con aura propia, 4, 5 u 8 misiones de gobernante para pasar a la siguiente, máximo 2 torres de nación (quitan la niebla de una parte), torres pequeñas de teletransporte, 4 materiales de ascensión por nación y enemigos en pares (misma apariencia, distinto color y nombre: uno da monedas, otro libros).

## Orden de progresión (propuesto)

Lunaria → Marévia → Zefirra → Tectara → Pirakar → Hielmark

| Nación | Elemento | Gobernante | Misiones | Torres | T. pequeñas |
|---|---|---|---|---|---|
| Lunaria | Naturaleza | Selenia Vael (catalizador) | 4 | 1 | 5 |
| Marévia | Agua | Orsolo Marek (lanza) | 5 | 2 | 6 |
| Zefirra | Aire | Aldara Quinn (arco) | 5 | 2 | 6 |
| Tectara | Tierra | Brogan Tull (espada) | 8 | 2 | 7 |
| Pirakar | Fuego | Iskra Dorrel (espada) | 8 | 2 | 7 |
| Hielmark | Hielo | Vesna Holt (catalizador) | 5 | 2 | 6 |

## Lunaria (Naturaleza) - nación inicial, provisional
- Bioma: Bosques de luz lunar, claros con flores que brillan de noche y un gran lago espejo.
- Capital: Alba Silente
- Gobernante: Selenia Vael, Regente del Claro; rol sanador
- Materiales de ascensión: Pétalo lunar, Raíz de claro, Savia plateada, Semilla de vigilia
- Enemigos (monedas / libros): Guardián de zarzas: Zarzal Ámbar / Zarzal Violeta; Espíritu de lirio: Lirio Ceniza / Lirio Alba

## Marévia (Agua)
- Bioma: Archipiélago de mareas con ciudades sobre pilotes, arrecifes y cascadas que caen al mar.
- Capital: Puerto Nácar
- Gobernante: Orsolo Marek, Almirante de la Marea; rol apoyo
- Materiales de ascensión: Perla de marea, Coral cantor, Escama de bruma, Brújula de sal
- Enemigos (monedas / libros): Asaltante de arrecife: Asaltante Turquesa / Asaltante Índigo; Constructo de ancla: Ancla Cobre / Ancla Azul

## Zefirra (Aire)
- Bioma: Mesetas altas y torres de piedra unidas por puentes, con corrientes de aire que sirven para planear.
- Capital: Cumbre Alisio
- Gobernante: Aldara Quinn, Voz de los Alisios; rol dano a distancia
- Materiales de ascensión: Pluma de alisio, Veleta antigua, Hilo de nube, Cristal de brisa
- Enemigos (monedas / libros): Espíritu de remolino: Remolino Perla / Remolino Jade; Asaltante planeador: Planeador Gris / Planeador Lila

## Tectara (Tierra)
- Bioma: Cañones rojos, minas profundas y ciudades talladas en la roca, con cristales que reaccionan al sonido.
- Capital: Forja Geoda
- Gobernante: Brogan Tull, Maestro de la Veta; rol escudo y dano
- Materiales de ascensión: Geoda quebrada, Lingote de veta, Polvo de cuarzo, Sello de cantera
- Enemigos (monedas / libros): Constructo de cantera: Cantera Ocre / Cantera Turmalina; Guardián de grava: Grava Marrón / Grava Carmín

## Pirakar (Fuego)
- Bioma: Caldera volcánica con ríos de lava, forjas abiertas y ciudades de obsidiana que se encienden de noche.
- Capital: Brasa Alta
- Gobernante: Iskra Dorrel, Soberana de la Caldera; rol dano principal
- Materiales de ascensión: Ascua viva, Obsidiana fundida, Hollín dorado, Núcleo de caldera
- Enemigos (monedas / libros): Espíritu de ceniza: Ceniza Naranja / Ceniza Rubí; Constructo de forja: Forja Bronce / Forja Escarlata

## Hielmark (Hielo)
- Bioma: Cumbres nevadas, glaciares con cuevas azules y aldeas bajo auroras permanentes.
- Capital: Fiordo Cristal
- Gobernante: Vesna Holt, Guardiana del Glaciar; rol control
- Materiales de ascensión: Esquirla de glaciar, Escarcha eterna, Colmillo de ventisca, Núcleo de aurora
- Enemigos (monedas / libros): Asaltante de ventisca: Ventisca Blanca / Ventisca Zafiro; Espíritu de escarcha: Escarcha Plata / Escarcha Violeta

## Preguntas abiertas
1. ¿Quieres otro orden de progresión o otra nación inicial?
2. ¿Los gobernantes son jugables o solo aliados?
3. ¿Cada nación con su propio tipo de arma de gobernante o libre?

## Relieve y ambiente por nación (prototipo)
- **Lunaria** (naturaleza): praderas con lago espejo, árboles de luz y flores brillantes, luciérnagas.
- **Marévia** (agua): archipiélago de islas y lagunas, corales, columnas de roca, burbujas.
- **Zefirra** (aire): islas flotantes sobre un mar de nubes (si caes, reapareces), pilares en espiral, cristales, polen en el viento.
- **Tectara** (tierra): mesetas escalonadas y cañones con estratos de color, pilares, cristales ámbar, polvo.
- **Pirakar** (fuego): volcán gigante con cráter de lava, ríos de lava, espinas de obsidiana, brasas.
- **Hielmark** (hielo): glaciar con grietas, espiras de hielo, pinos nevados, aurora y nieve.
Todas comparten el eclipse roto en el cielo, con la corona del color de la nación. Todo se define en `Game/data/progresion.json` (tema de cada nación).
