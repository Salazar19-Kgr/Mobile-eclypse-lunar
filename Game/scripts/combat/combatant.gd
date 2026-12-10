extends RefCounted
## Estado de combate de un personaje o enemigo: vida, energia, escudo y el elemento que lleva encima (aura).

const CombatMath := preload("res://scripts/combat/combat_math.gd")
const DURACION_AURA := 10.0

var nombre := ""
var nivel := 1
var elemento := ""
var vida_max := 100.0
var vida := 100.0
var ataque := 10.0
var defensa := 0.0
var energia := 0.0
var energia_max := 80.0
var escudo := 0.0
var escudo_t := 0.0
var aura := ""
var aura_t := 0.0

func vivo() -> bool:
	return vida > 0.0

func recibir_dano(d: float) -> void:
	if escudo > 0.0:
		var absorbido := minf(escudo, d)
		escudo -= absorbido
		d -= absorbido
	vida = maxf(0.0, vida - d)

func curar(c: float) -> void:
	vida = minf(vida_max, vida + c)

func ganar_energia(e: float) -> void:
	energia = clampf(energia + e, 0.0, energia_max)

func energia_llena() -> bool:
	return energia >= energia_max

## Pone o refresca el elemento del golpe. Si ya habia otro y hay reaccion, la consume y la devuelve.
func aplicar_elemento(e: String, tabla: Array) -> Dictionary:
	var r := CombatMath.buscar_reaccion(aura, e, tabla)
	if not r.is_empty():
		aura = ""
		aura_t = 0.0
		return r
	if e != "":
		aura = e
		aura_t = DURACION_AURA
	return {}

func tick(delta: float) -> void:
	if aura != "":
		aura_t -= delta
		if aura_t <= 0.0:
			aura = ""
	if escudo_t > 0.0:
		escudo_t -= delta
		if escudo_t <= 0.0:
			escudo = 0.0
