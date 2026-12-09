extends RefCounted
## Logica de los paquetes de recursos (.pck) que el juego descarga al entrar: leer la lista, decidir que falta,
## comprobar la integridad y recordar lo instalado. No toca la red; eso lo hace pack_downloader.gd.
##
## Formato de la lista (manifest.json):
## {"version":1,"base_url":"https://.../content/","packs":[{"id":"voces_es","file":"voces_es_v1.pck","version":1,"bytes":123,"sha256":"<64 hex>","required":true}]}

const PACKS_DIR := "user://packs/"
const INSTALLED_PATH := "user://packs/installed.json"

## Devuelve {"ok": bool, "error": String, "base_url": String, "packs": Array}.
static func parse_manifest(text: String) -> Dictionary:
	var data = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		return {"ok": false, "error": "La lista de recursos no es válida.", "base_url": "", "packs": []}
	var base := str(data.get("base_url", ""))
	var packs: Array = []
	for p in data.get("packs", []):
		if typeof(p) != TYPE_DICTIONARY:
			return {"ok": false, "error": "Paquete mal formado.", "base_url": base, "packs": []}
		var sha := str(p.get("sha256", ""))
		var file := str(p.get("file", ""))
		if str(p.get("id", "")) == "" or file == "" or file.contains("/") or file.contains("..") or sha.length() != 64 or int(p.get("bytes", 0)) <= 0:
			return {"ok": false, "error": "Paquete con datos incompletos: %s" % str(p.get("id", "?")), "base_url": base, "packs": []}
		packs.append(p)
	return {"ok": true, "error": "", "base_url": base, "packs": packs}

## Paquetes que faltan o estan desactualizados. `installed` es {id: version}.
static func needed(packs: Array, installed: Dictionary) -> Array:
	var out: Array = []
	for p in packs:
		if int(installed.get(str(p["id"]), 0)) < int(p.get("version", 1)):
			out.append(p)
	return out

static func total_bytes(packs: Array) -> int:
	var t := 0
	for p in packs:
		t += int(p.get("bytes", 0))
	return t

static func format_size(bytes: int) -> String:
	if bytes >= 1048576:
		return "%.1f MB" % (bytes / 1048576.0)
	return "%d KB" % int(ceil(bytes / 1024.0))

static func sha256_of_file(path: String) -> String:
	return FileAccess.get_sha256(path)

static func installed_load(path: String = INSTALLED_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if typeof(d) == TYPE_DICTIONARY else {}

static func installed_save(installed: Dictionary, path: String = INSTALLED_PATH) -> int:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(installed))
	return OK
