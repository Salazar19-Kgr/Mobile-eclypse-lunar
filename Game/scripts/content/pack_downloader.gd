extends Node
## Descarga la lista de recursos y los paquetes que faltan, comprueba su integridad y los carga.
## Uso: crear, anadir al arbol, conectar senales y llamar a start().

const PackManager := preload("res://scripts/content/pack_manager.gd")
const MANIFEST_URL := "https://mobile-eclypse-lunar.prds33735435.workers.dev/content/manifest.json"

signal progreso(descargado: int, total: int, nombre: String)
signal terminado(ok: bool, mensaje: String)
signal hay_descarga(total_bytes: int)   ## Para avisar del tamano antes de descargar (datos moviles).

var _installed := {}
var _pending: Array = []
var _base_url := ""
var _total := 0
var _done_bytes := 0
var _http: HTTPRequest

func start() -> void:
	_installed = PackManager.installed_load()
	_cargar_instalados()
	_http = HTTPRequest.new()
	_http.timeout = 20.0
	add_child(_http)
	_http.request_completed.connect(_on_manifest)
	if _http.request(MANIFEST_URL) != OK:
		_sin_red()

func _sin_red() -> void:
	# Sin conexion: se puede jugar si ya hay recursos instalados.
	terminado.emit(true, "Sin conexión: se usan los recursos ya instalados.")

func _on_manifest(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	_http.request_completed.disconnect(_on_manifest)
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_sin_red()
		return
	var m := PackManager.parse_manifest(body.get_string_from_utf8())
	if not m["ok"]:
		terminado.emit(false, str(m["error"]))
		return
	_base_url = str(m["base_url"])
	_pending = PackManager.needed(m["packs"], _installed)
	_total = PackManager.total_bytes(_pending)
	if _pending.is_empty():
		terminado.emit(true, "Recursos al día.")
		return
	hay_descarga.emit(_total)
	_siguiente()

func _siguiente() -> void:
	if _pending.is_empty():
		terminado.emit(true, "Recursos descargados.")
		return
	var p: Dictionary = _pending[0]
	DirAccess.make_dir_recursive_absolute(PackManager.PACKS_DIR)
	var destino: String = PackManager.PACKS_DIR + str(p["file"])
	_http.download_file = destino + ".part"
	_http.request_completed.connect(_on_pack.bind(p, destino), CONNECT_ONE_SHOT)
	if _http.request(_base_url + str(p["file"])) != OK:
		terminado.emit(false, "No se pudo iniciar la descarga de %s." % p["id"])

func _process(_delta: float) -> void:
	if _http != null and _http.get_http_client_status() == HTTPClient.STATUS_BODY and not _pending.is_empty():
		progreso.emit(_done_bytes + _http.get_downloaded_bytes(), _total, str(_pending[0]["id"]))

func _on_pack(result: int, code: int, _h: PackedStringArray, _b: PackedByteArray, p: Dictionary, destino: String) -> void:
	var parcial := destino + ".part"
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		DirAccess.remove_absolute(parcial)
		terminado.emit(false, "Falló la descarga de %s. Revisa tu conexión." % p["id"])
		return
	if PackManager.sha256_of_file(parcial) != str(p["sha256"]).to_lower():
		DirAccess.remove_absolute(parcial)
		terminado.emit(false, "El paquete %s llegó dañado. Inténtalo de nuevo." % p["id"])
		return
	DirAccess.rename_absolute(parcial, destino)
	if not ProjectSettings.load_resource_pack(destino):
		terminado.emit(false, "No se pudo cargar el paquete %s." % p["id"])
		return
	_installed[str(p["id"])] = int(p.get("version", 1))
	PackManager.installed_save(_installed)
	_done_bytes += int(p.get("bytes", 0))
	_pending.pop_front()
	_siguiente()

## Carga los paquetes ya descargados en sesiones anteriores.
func _cargar_instalados() -> void:
	var dir := DirAccess.open(PackManager.PACKS_DIR)
	if dir == null:
		return
	for f in dir.get_files():
		if f.ends_with(".pck"):
			ProjectSettings.load_resource_pack(PackManager.PACKS_DIR + f)
