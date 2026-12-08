# Diseno del juego (recogido de tus notas del 2026-12-07)

Las capturas de Genshin Impact son solo referencia de experiencia. Nombres, personajes, arte, mapas y musica seran originales.

## 1. Elementos

Agua, hielo, fuego, aire, tierra (piedra) y naturaleza (verde: curacion, combinacion y dano). Reacciones entre elementos por definir segun el personaje.

## 2. Personajes y armas

- Rarezas de personaje: 4 y 5 estrellas.
- Roles: DPS, Sub-DPS, Mago, Arquero, apoyo y sanador. Equipos de 4.
- Armas: espada, lanza, arco y libro. Rarezas de 2, 4 y 5 estrellas, cada tipo con atributos propios, mejorables con artefactos. Se obtienen segun el nivel de cuenta.
- Cada nacion esta gobernada por un personaje poderoso de un elemento, con aura de anime.

## 3. Mundo

- Mapa dividido en naciones. Misiones de gobernante por nacion (4, 5 u 8) para pasar a la siguiente.
- Torre de nacion: hasta 2 por nacion; al activarla se retira la niebla de una parte de la nacion.
- Torre pequena: varias por nacion, se activa sin requisitos y sirve de teletransporte. Animacion cinematografica no cancelable de 5 a 8 segundos segun la distancia.
- Dominios: recompensas, artefactos, materiales de subida de nivel y armas.

## 4. Progresion

- Libros de experiencia en 3 tamanos: catalogo (pequeno), mediano y grande.
- Cada 10 niveles: mas libros y monedas, y una ascension que pide artefactos/materiales de la nacion del personaje (4 tipos) y monedas.
- Enemigos por nacion en pares de variantes iguales de aspecto con distinto color y nombre: una da monedas, otra libros. No tienen que ser monstruos; ideas: asaltantes, espiritus guardianes, constructos antiguos.
- Misiones: dan experiencia y recompensas mejores que los cofres.

## 5. Gacha

| Banner | Contenido | Garantia |
|---|---|---|
| Eventos de personaje (3 de 5 estrellas + 3 de 4 estrellas) | Rotan; duran maximo 51 dias | 5 estrellas al tiro 60 |
| Evento de arma (el jugador elige el arma) | Rotativo | Al tiro 60 |
| Permanente | 5 personajes de 5 estrellas, 4 de 4 estrellas, armas de 2/4 estrellas y una arma gloriosa de 5 estrellas por tipo | Obtencion asegurada a los 180 tiros |
| Inicial | Regalo de personajes para armar un primer equipo | Por definir |

Costes: 10 tiros = 450 eclypsegemas; 1 tiro = 45. Las tiradas tambien se pagan con gemas (precio por definir; mientras tanto se usa el mismo 450 / 45). Cada 10 tiros, al menos un objeto de 4 estrellas. Los tiros de 10 incluyen armas de 2 estrellas para no repetir personajes con tanta frecuencia.

## 6. Tienda

| Producto | Precio | Contenido | Costo por gema |
|---|---|---|---|
| Bendicion Celestial (30 dias) | 4,99 USD | 120 gemas al comprar + 80 eclypsegemas diarias durante 30 dias (2.400 en total) | no comparable (mezcla dos monedas) |
| 450 gemas | 6 USD | 450 | 1,33 centavos |
| 900 gemas | 13 USD | 900 | 1,44 centavos |
| 1800 gemas | 25 USD | 1800 | 1,39 centavos |
| 4000 gemas | 38 USD | 4000 | 0,95 centavos |

## 7. Cuenta e interfaz

- Cuenta propia con KRYTON Platform o inicio con Google.
- Ajustes: calidad Baja/Media/Alta, iluminacion de imagen, FPS. Primer arranque en Baja y 30 FPS. Al subir la calidad, pedir reinicio.
- Web de entrada con la descripcion del juego (futura pagina oficial); los recursos se descargan dentro del juego.

## 8. Preguntas abiertas

1. **PWA o APK:** un mundo abierto 3D de alta calidad no corre bien dentro de un navegador movil. Propuesta: la PWA es la web oficial (cuenta, tienda, descarga) y el juego es una APK que baja sus recursos al primer arranque.
2. **Motor:** Godot (GDScript, y C# opcional) con shaders propios. Unreal (C++) seria otro motor, no una capa mas.
3. **Dos monedas (decidido):** las eclypsegemas se ganan jugando (farmeo y recompensas) y las gemas se compran. No se convierten entre si. Falta definir cuanto cuesta una tirada pagada con gemas.
4. **Garantia de personaje destacado:** al tiro 60 sale un 5 estrellas; falta decidir si es siempre el destacado o hay una probabilidad de perder el destacado.
5. **Precios:** 900 gemas por 13 USD sale mas caro por gema que 450 por 6 USD. Revisar.
6. **Bendicion Celestial:** por 4,99 USD da 120 gemas y 2.400 eclypsegemas en 30 dias. Si ambas monedas pagan tiradas al mismo precio, es mucho mas barata que cualquier paquete de gemas y los paquetes se venderian poco. Decidir si es la intencion o si las gemas tienen alguna ventaja (tirada mas barata, articulos de tienda exclusivos).
7. **Cobro real:** en Google Play hay que usar su sistema de pago y publicar las probabilidades de los tiros; fuera de Play hace falta una pasarela de pago. Algunos paises y edades limitan las cajas de botin. Verificar antes de cobrar.
8. **Artefactos:** tus notas hablan de 4 tipos (flores, normales, magicos, monedas) que parecen materiales de ascension. Definir si ademas hay piezas equipables y cuantas ranuras.
9. **Login KRYTON:** decidir si la cuenta vive en el Supabase de Krypton o en el del juego.
10. **Multijugador:** alcance inicial (cooperativo para pocos jugadores) y cuando entra.
