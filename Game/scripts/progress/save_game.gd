extends RefCounted
## Partida guardada en el telefono: nombre, nivel/XP/rango de cada personaje, monedas, libros y cuando cayo cada enemigo
## (para que reaparezca con el reloj real, aunque el juego este cerrado).

const RUTA := "user://progreso.json"
## Partida temporal del modo invitado (solo para pruebas). No toca la partida real.
const RUTA_INVITADO := "user://invitado.json"

var data := {}
var ruta := RUTA

static func existe(ruta: String = RUTA) -> bool:
	return FileAccess.file_exists(ruta)

func nuevo(nombre: String) -> void:
	data = {"version": 1, "nombre": nombre, "miembros": {}, "monedas": 0, "libros": 0, "eclypsegemas": 0, "equipo": [], "coleccion": [], "bienvenida_hecha": false, "derrotados": {}, "misiones": {"completadas": [], "progreso": {}}, "deseos": {}, "eventos": {}, "tiradas": 0, "armas_inv": {}, "copias": {}}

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

func guardar(destino: String = "") -> int:
	var f := FileAccess.open(destino if destino != "" else ruta, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(data))
	return OK

## Modo invitado temporal: partida nueva en un archivo aparte, se reinicia en cada entrada.
func nuevo_invitado() -> void:
	ruta = RUTA_INVITADO
	nuevo("Invitado")
	data["invitado"] = true

func es_invitado() -> bool:
	return bool(data.get("invitado", false))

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
