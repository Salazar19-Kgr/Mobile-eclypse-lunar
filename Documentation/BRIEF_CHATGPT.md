# ENCARGO DE ARTE PARA "MOBILE ECLYPSE LUNAR"

Eres el director de arte y diseñador de un videojuego móvil original: **MOBILE ECLYPSE LUNAR**, RPG de acción 3D de mundo abierto, estilo anime, para Android. Todo debe ser 100% ORIGINAL: nada de nombres, personajes, diseños ni logos de otros juegos (Genshin Impact incluido). Solo tomamos de referencia el nivel de calidad.

## ESTILO GENERAL
- Anime de alta calidad, líneas limpias, colores brillantes, cel-shading.
- Paleta del juego: negro profundo, blanco, plata, dorado, azul eléctrico y azul cielo. Cada nación suma su color de elemento.
- Mundo: un eclipse lunar es el centro de la historia. Seis naciones, una por elemento.
- Lumi: compañera del jugador, chibi con halo y pelo blanco.

## REGLAS TÉCNICAS (OBLIGATORIAS)
1. PNG con **transparencia real (canal alpha)**. NUNCA un tablero de ajedrez dibujado ni fondo blanco/gris pintado. Si no puedes dar alpha real, entrega fondo verde puro #00FF00 liso para quitarlo después.
2. Nombres de archivo en minúsculas, sin espacios, exactamente como se indica abajo.
3. Un personaje por imagen. Mismo diseño en todas sus vistas (misma ropa, colores, peinado).
4. Tamaños: hojas de personaje 2048x2048; retratos 1024x1024; splash 2048x1152; iconos 256x256; paneles de interfaz según se indica.
5. Entrega un `manifest.json` con la lista de archivos y su descripción. Si no puedes crear un ZIP, entrégalos uno por uno con el nombre indicado, en el orden de la lista.

## 1) PERSONAJES (10 + Lumi)
Para cada uno: 
- `personajes/<id>/hoja_frente.png`, `hoja_lado.png`, `hoja_espalda.png` (cuerpo completo, pose en T suave, fondo alpha)
- `personajes/<id>/retrato.png` (busto)
- `personajes/<id>/splash.png` (arte grande de pose de acción, solo 5★ y 4★)
- `personajes/<id>/arma.png` (su arma sola)

| id | nombre | ★ | elemento | arma | nación |
|---|---|---|---|---|---|
| portador | Portador del Eclipse (protagonista; hazlo andrógino, personalizable) | 5 | naturaleza | espada | Lunaria |
| iskra_dorrel | Iskra Dorrel | 5 | fuego | espada | Pirakar |
| aldara_quinn | Aldara Quinn | 5 | viento | arco | Zefirra |
| vesna_holt | Vesna Holt | 5 | hielo | catalizador | Hielmark |
| selenia_vael | Selenia Vael | 4 | naturaleza | catalizador | Lunaria |
| orsolo_marek | Orsolo Marek | 4 | agua | lanza | Marévia |
| brogan_tull | Brogan Tull | 4 | tierra | espada | Tectara |
| mirel_zandra | Mirel Zandra | 4 | fuego | catalizador | Pirakar |
| taro_quill | Taro Quill | 4 | viento | lanza | Zefirra |
| nesta_frey | Nesta Frey | 4 | hielo | arco | Hielmark |
| lumi | Lumi (compañera chibi, halo, pelo blanco) | - | - | - | - |

Inventa para cada uno personalidad, ropa y silueta ÚNICAS, coherentes con su nación y elemento. Entrega primero un documento `personajes/descripciones.md` con tu diseño de cada uno (edad aparente, pelo, ojos, ropa, colores, accesorio, arma) y espera mi OK antes de dibujarlos si hay dudas.

## 2) NACIONES (6)
Para lunaria, marevia, zefirra, tectara, pirakar, hielmark:
- `naciones/<id>/panorama.png` (2048x1152, paisaje característico)
- `naciones/<id>/capas_fondo.png`, `capas_medio.png`, `capas_frente.png` (3 capas con alpha para parallax)
- `naciones/<id>/enemigo_a.png`, `enemigo_b.png`, `jefe.png` (criaturas originales del elemento)
- `naciones/<id>/emblema.png` (256x256)

## 3) INTERFAZ (UI KIT)
En `ui/`:
- `titulo_logo.png` (logo "MOBILE ECLYPSE LUNAR", 2048x768, alpha)
- `marco_panel.png`, `marco_boton.png`, `boton_redondo_ataque.png`, `boton_redondo_habilidad.png`, `boton_redondo_gran_poder.png`, `boton_redondo_salto.png` (9-slice cuando aplique)
- `iconos/elemento_<fuego|agua|viento|tierra|hielo|naturaleza>.png`
- `iconos/arma_<espada|arco|lanza|catalizador>.png`
- `iconos/eclypsegema.png`, `iconos/moneda.png`, `iconos/libro.png`, `iconos/tirada.png`
- `menu_fondo.png` (2048x1152 sin texto), `deseos_fondo.png`, `eventos_fondo.png`

## 4) EFECTOS
`efectos/` hojas de sprites (8x8) con alpha: ataque de cada elemento (6), luz del eclipse, polvo de luz.

## 5) CRITERIO DE CALIDAD
Antes de entregar, revisa cada imagen: ¿alpha real? ¿mismo diseño en todas las vistas? ¿nada copiado de otros juegos? Si algo no puedes cumplir, dímelo claramente en vez de inventarlo.

Empieza por: (a) `personajes/descripciones.md`, (b) Lumi y el Portador, (c) la interfaz, (d) el resto.
