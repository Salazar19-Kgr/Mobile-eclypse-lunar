# Arte y animación

## Qué hay hoy
`Game/scripts/combat/character_model.gd` construye cada personaje por código (cuerpo, cabeza, pelo, ojos brillantes, brazos, piernas y arma: espada, lanza, arco o catalizador) con colores del elemento, y lo anima: reposo, correr, 3 ataques, habilidad, gran poder y golpe recibido. Es un modelo provisional, de formas simples.

## Qué falta para el nivel "casi anime"
- Modelos 3D reales de cada personaje y enemigo (VRoid, Blender o un artista), con esqueleto humanoide.
- Animaciones reales (Mixamo como base, o a medida) enlazadas a los mismos nombres: `idle`, `run`, `ataque 0/1/2`, `habilidad`, `gran_poder`, `dano`.
- Cambiar el modelo no toca el resto: se mantiene `play(estado, variante)` y `velocidad`. Los modelos reales se descargan como paquetes (ver RECURSOS.md).
- Efectos finales (shaders de tajos, partículas con textura) para sustituir a los de `vfx.gd`.
- Voces: grabadas o sintetizadas, por personaje y línea; se descargan como paquete.
