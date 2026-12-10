extends RefCounted
## Partida guardada en el telefono: nombre, nivel/XP/rango de cada personaje, monedas, libros y cuando cayo cada enemigo
## (para que reaparezca con el reloj real, aunque el juego este cerrado).

const RUTA := "user://progreso.json"

var data := {}

static func existe(ruta: String = RUTA) -> bool:
	return FileAccess.file_exists(ruta)

func nuevo(nombre: String) -> void:
	data = {"version": 1, "nombre": nombre, "miembros": {}, "monedas": 0, "libros": 0, "derrotados": {}}

func cargar(ruta: String = RUTA) -> bool:
	if not FileAccess.file_exists(ruta):
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	if typeof(d) != TYPE_DICTIONARY:
		return false
	data = d
	for k in ["miembros", "derrotados"]:
		if typeof(data.get(k)) != TYPE_DICTIONARY:
			data[k] = {}
	return true

func guardar(ruta: String = RUTA) -> int:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(data))
	return OK

func nombre() -> String:
	return str(data.get("nombre", "Portador"))

## Datos de un personaje (se crean al primer uso). Es una referencia: lo que se cambie queda en la partida.
func miembro(id: String) -> Dictionary:
	if not data.has("miembros"):
		nuevo("Portador")
	if not data["miembros"].has(id):
		data["miembros"][id] = {"nivel": 1, "xp": 0, "rango": 0}
	return data["miembros"][id]

func derrotado(id: String) -> float:
	return float(data.get("derrotados", {}).get(id, 0.0))

func marcar_derrotado(id: String, t: float) -> void:
	data["derrotados"][id] = t

func limpiar_derrotado(id: String) -> void:
	data["derrotados"].erase(id)
