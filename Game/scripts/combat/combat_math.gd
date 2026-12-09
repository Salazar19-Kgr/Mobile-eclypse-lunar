extends RefCounted
## Formulas del combate. Solo calculos, sin nada del motor, para poder probarlas.

const DEFENSA_BASE := 200.0
const DEFENSA_POR_NIVEL := 10.0

## Cuanto del dano se reduce por la defensa (0 a 0.9).
static func reduccion_defensa(defensa: float, nivel: int) -> float:
	return clampf(defensa / (defensa + DEFENSA_BASE + DEFENSA_POR_NIVEL * nivel), 0.0, 0.9)

## Busca la reaccion entre el elemento que ya tiene el enemigo (aura) y el nuevo. Devuelve {} si no hay.
static func buscar_reaccion(aura: String, elemento: String, tabla: Array) -> Dictionary:
	if aura == "" or elemento == "" or aura == elemento:
		return {}
	for r in tabla:
		var e: Array = r["elementos"]
		if (e[0] == aura and e[1] == elemento) or (e[0] == elemento and e[1] == aura):
			return r
	return {}

## Multiplicador de dano de una reaccion segun el elemento que golpea (1.0 si no amplifica).
static func mult_reaccion(reaccion: Dictionary, elemento: String) -> float:
	if reaccion.is_empty() or str(reaccion.get("tipo", "")) != "amplificar":
		return 1.0
	return float(reaccion.get("multiplicador", {}).get(elemento, 1.0))

static func calcular_dano(ataque: float, mult_habilidad: float, bonus: float, defensa_objetivo: float, nivel_objetivo: int,
		mult_reaccion_: float, critico: bool, dano_critico: float = 1.5) -> float:
	var d := ataque * mult_habilidad * (1.0 + bonus)
	d *= 1.0 - reduccion_defensa(defensa_objetivo, nivel_objetivo)
	d *= mult_reaccion_
	if critico:
		d *= dano_critico
	return maxf(1.0, floorf(d))
