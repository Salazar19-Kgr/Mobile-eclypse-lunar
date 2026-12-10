extends RefCounted
## Niveles, rangos, experiencia y escalado de enemigos. Solo calculos; los numeros salen de data/progresion.json.
## El tope de nivel sube cada "niveles_por_rango" niveles y hay que ascender (gasta monedas) para seguir.

static func _c(c: Dictionary, k: String, d: float) -> float:
	return float(c.get(k, d))

static func crecimiento(nivel: int, c: Dictionary = {}) -> float:
	return 1.0 + _c(c, "crecimiento_nivel", 0.065) * float(maxi(nivel, 1) - 1)

## Estadisticas de un personaje: base de nivel 1 por nivel y rango.
static func stats(base: Dictionary, nivel: int, rango: int, c: Dictionary = {}, arma_ataque: float = 0.0) -> Dictionary:
	var m := crecimiento(nivel, c) * (1.0 + _c(c, "bono_rango", 0.04) * float(rango))
	return {"vida": roundf(float(base["vida"]) * m), "ataque": roundf((float(base["ataque"]) + arma_ataque) * m), "defensa": roundf(float(base["defensa"]) * m)}

## Estadisticas de un enemigo: la base esta dada a su nivel de referencia y se escala al nivel real.
static func enemy_stats(base: Dictionary, nivel_ref: int, nivel: int, c: Dictionary = {}) -> Dictionary:
	var m := crecimiento(nivel, c) / crecimiento(nivel_ref, c)
	return {"vida": roundf(float(base["vida"]) * m), "ataque": roundf(float(base["ataque"]) * m), "defensa": roundf(float(base["defensa"]) * m)}

static func xp_siguiente(nivel: int, c: Dictionary = {}) -> int:
	return int(round(_c(c, "xp_base", 40.0) * pow(float(maxi(nivel, 1)), _c(c, "xp_exponente", 1.35))))

static func tope(rango: int, c: Dictionary = {}) -> int:
	return mini(int(_c(c, "nivel_maximo", 100.0)), int(_c(c, "niveles_por_rango", 8.0)) * (rango + 1))

static func rango_max(c: Dictionary = {}) -> int:
	return ceili(_c(c, "nivel_maximo", 100.0) / _c(c, "niveles_por_rango", 8.0)) - 1

static func costo_ascension(rango: int, c: Dictionary = {}) -> int:
	return int(_c(c, "costo_rango", 6.0)) * (rango + 1) * (rango + 1)

static func nivel_enemigo(promedio: float, minimo: int, maximo: int) -> int:
	return clampi(int(round(promedio)), minimo, maximo)

static func xp_recompensa(nivel: int, c: Dictionary = {}) -> int:
	return int(_c(c, "xp_kill_base", 10.0) + _c(c, "xp_kill_por_nivel", 4.0) * float(nivel))

static func monedas_drop(nivel: int, c: Dictionary = {}) -> int:
	return int(_c(c, "monedas_base", 2.0)) + int(floor(float(nivel) * 0.5))

static func libros_drop(nivel: int) -> int:
	return 1 + int(floor(float(nivel) / 20.0))
