extends RefCounted
## Relieve propio de cada nacion. Solo calculos (sin nodos) para poder probarlos.
## Estilos: pradera (Lunaria), archipielago (Marevia), islas_cielo (Zefirra), mesetas (Tectara), volcan (Pirakar), glaciar (Hielmark).

const UMBRAL_ISLA := 0.56

static func ruido(semilla: int, frecuencia: float) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.seed = semilla
	n.frequency = frecuencia
	return n

## Solo para islas del cielo: valores por encima de UMBRAL_ISLA son suelo, el resto es vacio.
static func mascara(x: float, z: float, n1: FastNoiseLite, n2: FastNoiseLite) -> float:
	var d := Vector2(x, z).length()
	return (n1.get_noise_2d(x, z) * 0.5 + 0.5) * 0.5 + (n2.get_noise_2d(x, z) * 0.5 + 0.5) * 0.5 + 0.9 * (1.0 - smoothstep(0.0, 30.0, d))

static func altura(estilo: String, x: float, z: float, n1: FastNoiseLite, n2: FastNoiseLite, n3: FastNoiseLite) -> float:
	var d := Vector2(x, z).length()
	var plaza := smoothstep(10.0, 40.0, d)
	match estilo:
		"archipielago":
			var base := (n1.get_noise_2d(x, z) + n2.get_noise_2d(x, z) * 0.35) * 10.0 - 3.0
			return lerpf(1.0, base, smoothstep(6.0, 24.0, d))
		"islas_cielo":
			var m := mascara(x, z, n1, n2)
			var h := 3.0 + n2.get_noise_2d(x, z) * 2.5 + 5.0 * smoothstep(UMBRAL_ISLA, 0.8, m)
			return lerpf(3.0, h, smoothstep(5.0, 22.0, d))
		"mesetas":
			var raw := clampf(n1.get_noise_2d(x, z) * 0.5 + 0.5 + 0.15 * smoothstep(30.0, 90.0, d), 0.0, 0.999)
			var t := raw * 6.0
			var f := floorf(t)
			var nivel := f + smoothstep(0.82, 1.0, t - f)
			var h2 := 2.0 + nivel * 3.2 + n2.get_noise_2d(x, z) * 0.4
			return lerpf(2.0, h2, smoothstep(8.0, 24.0, d))
		"volcan":
			var r := 1.0 - absf(n1.get_noise_2d(x, z))
			var base2 := (r * r * 10.0 - 4.0) * plaza
			var dc := Vector2(x - 58.0, z + 48.0).length()
			var cono := 26.0 * pow(1.0 - clampf(dc / 48.0, 0.0, 1.0), 1.6)
			cono -= 14.0 * (1.0 - smoothstep(0.0, 9.0, dc))
			return base2 + cono
		"glaciar":
			var h3 := n1.get_noise_2d(x, z) * 10.0 * plaza + n2.get_noise_2d(x, z) * 2.0
			var grieta := 1.0 - smoothstep(0.0, 0.06, absf(n3.get_noise_2d(x, z)))
			return h3 - 7.0 * grieta * plaza
		_:
			var h4 := n1.get_noise_2d(x, z) * 14.0 * plaza
			var dl := Vector2(x + 45.0, z - 30.0).length()
			return h4 - 9.0 * (1.0 - smoothstep(10.0, 22.0, dl))
