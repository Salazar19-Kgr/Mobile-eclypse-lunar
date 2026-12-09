extends RefCounted
## Datos y reglas de los dialogos de Lumi. Los textos viven en res://data/lumi/dialogos_<idioma>.json,
## asi se pueden traducir sin tocar el codigo.

const CHARS_PER_SECOND := 38.0

var locale := "es"
var nombre := "Lumi"
var _lineas: Dictionary = {}

func load_locale(code: String, base: String = "res://data/lumi/") -> bool:
	var path := "%sdialogos_%s.json" % [base, code]
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY or not data.has("lineas"):
		return false
	locale = code
	nombre = str(data.get("nombre", "Lumi"))
	_lineas = data["lineas"]
	return true

func has_line(id: String) -> bool:
	return _lineas.has(id)

func get_line(id: String) -> Dictionary:
	return _lineas.get(id, {})

func ids() -> Array:
	return _lineas.keys()

## Id de la siguiente linea. Si hay opciones y se eligio una, sigue esa; si no, usa "siguiente".
func next_id(id: String, choice_index: int = -1) -> String:
	var linea := get_line(id)
	if choice_index >= 0 and linea.has("opciones"):
		var opciones: Array = linea["opciones"]
		if choice_index < opciones.size():
			return str(opciones[choice_index].get("ir_a", ""))
		return ""
	return str(linea.get("siguiente", ""))

## Ids de los consejos que el jugador puede pedir con el boton "Consejo".
func advice_ids() -> Array:
	var out: Array = []
	for id in _lineas:
		if _lineas[id].get("consejo", false):
			out.append(id)
	return out

static func visible_chars(text: String, elapsed: float) -> int:
	return mini(text.length(), int(maxf(elapsed, 0.0) * CHARS_PER_SECOND))

static func is_finished(text: String, elapsed: float) -> bool:
	return visible_chars(text, elapsed) >= text.length()
